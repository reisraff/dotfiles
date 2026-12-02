# My personal dotfiles

## How to use

Run the installer. It uses [GNU stow](https://www.gnu.org/software/stow/) (`sudo apt install stow`)
and is safe to run again after every `git pull`:

```bash
$ ./install.sh              # all packages for this platform
$ ./install.sh bash git     # only some packages
$ ./install.sh --dry-run    # show what would change
```

- It re-links every package (`stow --restow --no-folding`), so new, renamed and removed files are picked up.
- A real file in the way (e.g. a distro's default `~/.bashrc`) is moved to `~/.dotfiles-backup/<timestamp>/`.
- Only git-tracked files are linked. Dangling links into this repo are removed.
- On WSL, `alacritty` and `sublime-text` are skipped (they're Windows apps there) unless you name them.

Packages: `bash`, `git`, `tmux`, `alacritty`, `sublime-text`.

## bash

`bash/` holds `.bashrc` and `.profile`, shared by WSL and native Linux. `.bashrc` detects WSL
(`$IS_WSL`) and only runs platform-specific bits (Windows `subl.exe`, `powershell.exe`, GNOME
`gsettings`, `v4lctl`) where they apply. Every tool (cargo, nvm, yarn, gcloud, krew, Android SDK)
is loaded only if it's installed, so a fresh machine starts without errors.

Each new terminal session prints a short welcome with tips for the current platform (on WSL,
for example, `wifi-forwarding`). Nested shells and tmux panes stay quiet. `touch ~/.hushlogin` turns it off.
