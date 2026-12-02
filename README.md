# My personal dotfiles

## How to use
Use the [stow](https://www.gnu.org/software/stow/) program to create the symbolic links, like this:

```bash
$ stow -t $HOME git # will create a symbolic link of you git dotfiles config
```

Packages: `bash`, `git`, `tmux`, `alacritty`, `sublime-text`.

## bash

`bash/` holds `.bashrc` and `.profile`, shared by WSL and native Linux. `.bashrc` detects WSL
(`$IS_WSL`) and only runs platform-specific bits (Windows `subl.exe`, `powershell.exe`, GNOME
`gsettings`, `v4lctl`) where they apply. Every tool (cargo, nvm, yarn, gcloud, krew, Android SDK)
is loaded only if it's installed, so a fresh machine starts without errors.

Each new terminal session prints a short welcome with tips for the current platform (on WSL,
for example, `wifi-forwarding`). Nested shells and tmux panes stay quiet. `touch ~/.hushlogin` turns it off.

A distro's default `~/.bashrc` / `~/.profile` are real files, so stow refuses to overwrite them.
Move them aside first:

```bash
$ mv ~/.bashrc ~/.bashrc.orig; mv ~/.profile ~/.profile.orig
$ stow -t $HOME bash
```
