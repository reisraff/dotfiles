#!/usr/bin/env bash
# Link the dotfiles into $HOME with GNU stow. Safe to run again at any time:
# it re-links every package, so new, renamed and removed files are picked up.
#
#   ./install.sh                  all packages for this platform
#   ./install.sh bash git         only these packages
#   ./install.sh --dry-run        show what would change, change nothing
#
# - Only git-tracked files are linked (untracked files inside a package are ignored).
# - A real file in the way is moved to ~/.dotfiles-backup/<timestamp>/ first.
# - Dangling links into this repo (e.g. from a renamed package) are removed.
# - On WSL, Windows GUI apps (alacritty, sublime-text) are skipped unless named.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
WSL_SKIP=(alacritty sublime-text)

DRY=
PKGS=()
for arg in "$@"; do
    case "$arg" in
        -n|--dry-run) DRY=1 ;;
        -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        -*) echo "unknown option: $arg" >&2; exit 2 ;;
        *) PKGS+=("${arg%/}") ;;
    esac
done

say()  { printf '%s\n' "$*"; }
run()  { if [ -n "$DRY" ]; then say "  [dry-run] $*"; else "$@"; fi; }

if ! command -v stow >/dev/null 2>&1; then
    say "stow is not installed. Install it first, e.g.: sudo apt install stow" >&2
    exit 1
fi

if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
    IS_WSL=1
else
    IS_WSL=
fi

# Default package list: every top-level directory, minus Windows GUI apps on WSL.
if [ ${#PKGS[@]} -eq 0 ]; then
    for d in "$DOTFILES"/*/; do
        p="$(basename "$d")"
        if [ -n "$IS_WSL" ] && [[ " ${WSL_SKIP[*]} " == *" $p "* ]]; then
            say "skip  $p (Windows app on WSL; run ./install.sh $p to force)"
            continue
        fi
        PKGS+=("$p")
    done
fi

# Remove dangling symlinks in $HOME that point into this repo.
prune_dangling() {
    local link dest
    while IFS= read -r -d '' link; do
        dest="$(readlink -m "$link")"
        case "$dest" in
            "$DOTFILES"/*)
                say "prune ${link#"$TARGET"/} (points to missing ${dest#"$DOTFILES"/})"
                run rm "$link" ;;
        esac
    done < <(
        find "$TARGET" -maxdepth 1 -xtype l -print0
        [ -d "$TARGET/.config" ] && find "$TARGET/.config" -maxdepth 5 -xtype l -print0
    )
}

stow_pkg() {
    local pkg="$1" rel target src ignore=() moved=
    if [ ! -d "$DOTFILES/$pkg" ]; then
        say "error $pkg: no such package" >&2
        return 1
    fi

    # Ignore untracked files in the package (stow --ignore takes a regex per path).
    while IFS= read -r rel; do
        ignore+=(--ignore="^/${rel#"$pkg"/}$")
    done < <(git -C "$DOTFILES" ls-files --others -- "$pkg")

    # Move real files that would block a link out of the way.
    while IFS= read -r rel; do
        rel="${rel#"$pkg"/}"
        target="$TARGET/$rel"
        src="$DOTFILES/$pkg/$rel"
        if [ -L "$target" ]; then
            [ "$(readlink -f "$target")" = "$(readlink -f "$src")" ] && continue
            # A link to somewhere else: stow refuses it unless it's one of ours.
            case "$(readlink -m "$target")" in "$DOTFILES"/*) continue ;; esac
        elif [ ! -e "$target" ]; then
            continue
        fi
        say "backup ~/$rel -> ${BACKUP/#$HOME/\~}/$rel"
        run mkdir -p "$(dirname "$BACKUP/$rel")"
        run mv "$target" "$BACKUP/$rel"
        moved=1
    done < <(git -C "$DOTFILES" ls-files -- "$pkg")

    say "stow  $pkg"
    if [ -n "$DRY" ] && [ -n "$moved" ]; then
        # stow can't simulate past files that haven't really been moved yet.
        git -C "$DOTFILES" ls-files -- "$pkg" | sed "s|^$pkg/|  [dry-run] link ~/|"
    elif [ -n "$DRY" ]; then
        stow --no-folding -n -v -d "$DOTFILES" -t "$TARGET" "${ignore[@]}" -R "$pkg" 2>&1 | sed 's/^/  /'
    else
        stow --no-folding -d "$DOTFILES" -t "$TARGET" "${ignore[@]}" -R "$pkg"
    fi
}

say "dotfiles: $DOTFILES -> $TARGET${IS_WSL:+ (WSL)}${DRY:+ [dry-run]}"
prune_dangling
for pkg in "${PKGS[@]}"; do
    stow_pkg "$pkg"
done
say "done${DRY:+ (nothing changed)}"
