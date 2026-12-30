# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color|alacritty|screen) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*|alacritty|screen)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi


# ---------------------------------------------------------------------------
# Personal config. Must work on both WSL and native Linux: guard anything that
# depends on a tool, path or platform.
# ---------------------------------------------------------------------------

# Running under WSL? ($WSL_DISTRO_NAME is set by WSL; /proc/version is the fallback.)
if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
    IS_WSL=1
else
    IS_WSL=
fi

# Append a directory to PATH only if it exists and isn't there already.
path_append() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in *":$1:"*) ;; *) PATH="$PATH:$1" ;; esac
}
path_prepend() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac
}

export GPG_TTY=$(tty)

# --- PATH and toolchains ----------------------------------------------------
path_append "$HOME/.local/bin"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
path_prepend "${KREW_ROOT:-$HOME/.krew}/bin"

# Google Cloud SDK
if [ -f /usr/local/src/google-cloud-sdk/path.bash.inc ]; then
    . /usr/local/src/google-cloud-sdk/path.bash.inc
fi
if [ -f /usr/local/src/google-cloud-sdk/completion.bash.inc ]; then
    . /usr/local/src/google-cloud-sdk/completion.bash.inc
fi
[ -x /usr/bin/python3 ] && export CLOUDSDK_PYTHON=/usr/bin/python3

# nvm / yarn
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
if command -v yarn >/dev/null 2>&1; then
    path_prepend "$(yarn global bin 2>/dev/null)"
fi

# Android Studio / SDK (native Linux installs)
if [ -d /opt/android-studio/jre ]; then
    export JAVA_HOME=/opt/android-studio/jre/
    path_append /opt/android-studio/jre/bin
fi
[ -d "$HOME/Android/Sdk" ] && export ANDROID_SDK_ROOT="$HOME/Android/Sdk"

# Alacritty completions
[ -f /opt/alacritty/extra/completions/alacritty.bash ] && . /opt/alacritty/extra/completions/alacritty.bash

# --- Aliases ----------------------------------------------------------------
# Older systems ship the standalone docker-compose; newer ones only the plugin.
command -v docker-compose >/dev/null 2>&1 || alias docker-compose='docker compose'

alias kubectl-usage='kubectl get nodes | grep -v NAME | awk '\''{print $1}'\'' | xargs -I {} sh -c '\''echo   {} ; kubectl describe node {} | grep Allocated -A 5 | grep -ve Event -ve Allocated -ve percent -ve -- ; echo '\'''
alias unlock-gpg='gpgconf --kill gpg-agent && echo test | gpg --clearsign > /dev/null'
alias claude-me='CLAUDE_CONFIG_DIR=$HOME/.claude-personal claude'

# Is the git signing key's passphrase cached in gpg-agent? Never prompts.
# Prints unlocked (exit 0) or locked (exit 1).
gpg-status() {
    local key grip
    key=$(git config user.signingkey)
    grip=$(gpg --list-secret-keys --with-colons --with-keygrip ${key:+"$key"} 2>/dev/null |
        awk -F: '$1=="sec"||$1=="ssb" {sign=($12 ~ /s/)} $1=="grp"&&sign {print $10; exit}')
    if [ -n "$grip" ] && gpg-connect-agent "keyinfo $grip" /bye 2>/dev/null |
        awk '$2=="KEYINFO" && $7=="1" {ok=1} END {exit !ok}'; then
        echo unlocked
    else
        echo locked
        return 1
    fi
}

# --- Platform-specific ------------------------------------------------------
if [ -n "$IS_WSL" ]; then
    # Windows-side Sublime Text (native Linux uses the `subl` binary on PATH).
    if [ -x "/mnt/c/Program Files/Sublime Text/subl.exe" ]; then
        alias subl='"/mnt/c/Program Files/Sublime Text/subl.exe"'
    fi
    # Enable IPv4 forwarding on the Windows Wi-Fi adapter (on demand, it's slow).
    alias wifi-forwarding='powershell.exe -Command netsh int ipv4 set interface "Wi-Fi" forwarding=enable'
else
    # Webcam brightness and GNOME touchpad click areas (desktop only).
    command -v v4lctl >/dev/null 2>&1 && v4lctl bright 90% >/dev/null 2>&1
    if command -v gsettings >/dev/null 2>&1 && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
        gsettings set org.gnome.desktop.peripherals.touchpad click-method areas >/dev/null 2>&1
    fi
fi

unset -f path_append path_prepend
export PATH

# --- Welcome message --------------------------------------------------------
# Shown once per terminal session: the exported flag keeps nested shells and
# tmux panes quiet. Silence it entirely with `touch ~/.hushlogin`.
welcome() {
    local b='' d='' c='' r=''
    if [ -t 1 ]; then b=$'\e[1m'; d=$'\e[2m'; c=$'\e[36m'; r=$'\e[0m'; fi
    tip() { printf '  %s%-22s%s %s\n' "$c" "$1" "$r" "$2"; }

    if [ -n "$IS_WSL" ]; then
        printf '%sWSL%s %s(%s)%s\n' "$b" "$r" "$d" "${WSL_DISTRO_NAME:-unknown distro}" "$r"
        tip wifi-forwarding "enable IPv4 forwarding on the Windows Wi-Fi adapter"
        tip "subl ." "open the current folder in Windows Sublime Text"
        tip "explorer.exe ." "open the current folder in Windows Explorer"
        tip "cmd | clip.exe" "copy output to the Windows clipboard"
    else
        printf '%sLinux%s %s(%s)%s\n' "$b" "$r" "$d" "$(. /etc/os-release 2>/dev/null && echo "$PRETTY_NAME" || uname -sr)" "$r"
        tip "subl ." "open the current folder in Sublime Text"
        tip "xdg-open ." "open the current folder in the file manager"
        tip "cmd | xclip -sel clip" "copy output to the clipboard"
    fi
    tip claude-me "Claude Code with the personal config"
    tip unlock-gpg "restart gpg-agent and prompt for the passphrase"
    tip gpg-status "is the signing key unlocked in gpg-agent?"
    tip kubectl-usage "allocated resources per k8s node"
    printf '%s(hide this: touch ~/.hushlogin)%s\n' "$d" "$r"
    unset -f tip
}
if [ -z "${BASHRC_WELCOMED:-}" ] && [ ! -e "$HOME/.hushlogin" ]; then
    welcome
    export BASHRC_WELCOMED=1
fi
unset -f welcome
