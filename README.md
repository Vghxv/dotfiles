# dotfiles

My dotfiles for Arch Linux and Hyprland 0.57 or newer, managed with [chezmoi](https://www.chezmoi.io/). Hyprland reads `~/.config/hypr/hyprland.lua`.

The bar, notifications, lock screen, wallpaper and light/dark switch are a separate project, [voyager](https://github.com/Vghxv/voyager).

This repo is chezmoi's source directory. `dot_config/` becomes `~/.config/`, and `chezmoi apply` writes the files there. Paths below are relative to `~/.config`.

## Setting up a new machine

### 1. Install packages

From the Arch repositories:

```bash
sudo pacman -S --needed git chezmoi openssh jq lua \
  hyprland uwsm hyprlock hypridle hyprpolkitagent hyprshot \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt5-wayland qt6-wayland \
  kitty rofi rofimoji neovim eza \
  fcitx5 fcitx5-gtk fcitx5-qt fcitx5-chewing fcitx5-chinese-addons \
  pipewire-pulse wireplumber libpulse playerctl brightnessctl \
  tesseract tesseract-data-eng imagemagick wl-clipboard libnotify \
  adw-gtk-theme ttf-firacode-nerd ttf-jetbrains-mono-nerd papirus-icon-theme \
  noto-fonts-cjk noto-fonts-emoji
```

For other ways to install Neovim, see [neovim.io](https://neovim.io/).

From the AUR, with [yay](https://github.com/Jguer/yay), which has to be installed first:

```bash
yay -S --needed rose-pine-cursor rose-pine-hyprcursor
```

This list is only what the config here needs to work. Apps that a key merely opens (the browser on Super+B, the file manager on Super+E, the editor on Super+D, airpods-tui on Super+I) are yours to choose and install, and so are the programs behind the other shell aliases (`yazi`, `reflector`, `libinput-tools`).

What the less obvious ones are for:

| Package | Used by |
|---|---|
| `jq` | the Claude Code hook |
| `lua` | `luac`, which the Claude Code hook uses to check `hyprland.lua` |
| `libpulse` | `pactl`, in the microphone keys |
| `tesseract`, `imagemagick`, `wl-clipboard`, `hyprshot` | `scripts/ocr` (Super+W) |
| `libnotify` | `notify-send`, in `scripts/ocr` |
| `rose-pine-cursor`, `rose-pine-hyprcursor` | the cursor themes set in `uwsm/` and `hyprland.lua` |
| `adw-gtk-theme` | the `adw-gtk3` GTK theme |
| `papirus-icon-theme`, the Nerd Fonts | rofi and kitty |
| `noto-fonts-cjk` | Chinese typed with fcitx5 |
| `noto-fonts-emoji` | rofimoji (Super+F) |
| `openssh` | `ssh-agent.socket`, which `SSH_AUTH_SOCK` in `uwsm/env` points to |
| `xdg-desktop-portal-gtk` | the file chooser, which the Hyprland portal doesn't have |
| `qt5-wayland`, `qt6-wayland` | Qt apps running natively on Wayland |
| `eza` | `ls` in `~/.bashrc` |

### 2. Install the dotfiles with chezmoi

chezmoi replaces `~/.bashrc` too, and `chezmoi diff` shows what that drops.

```bash
chezmoi init Vghxv   # clones github.com/Vghxv/dotfiles into ~/.local/share/chezmoi, asks for the machine name
chezmoi diff         # what apply would change: check it for files you want to keep
chezmoi apply
```

The machine name picks the machine's folder in `.chezmoitemplates/machines/`. A new machine works without one; see [Settings for one machine only](#settings-for-one-machine-only). To push over SSH later: `chezmoi cd`, then `git remote set-url origin git@github.com:Vghxv/dotfiles.git`.

### 3. Start Hyprland through uwsm

See the [UWSM page](https://wiki.hypr.land/useful-utilities/uwsm/) on the Hyprland wiki for what uwsm does.

```bash
uwsm start hyprland.desktop
```

Don't start plain `Hyprland`. `uwsm/env` sets the input method and cursor variables, and without `XCURSOR_SIZE` the startup block in `hyprland.lua` stops partway: no bar, no fcitx5.

Then enable the user services, which this repo does not track:

```bash
systemctl --user enable --now hypridle hyprpolkitagent ssh-agent.socket
```

### 4. Install voyager

Follow [its README](https://github.com/Vghxv/voyager#readme). Without it there is no bar, and the keys for the bar, the power menu and light/dark (Super+G, H and T) do nothing.

### 5. System files outside `~/.config`

**Webcam and touchpad keys.** These depend on the machine, so they are left out of the shared config. To turn them on, see [scripts/README.md](dot_config/scripts/README.md). The webcam one needs a sudoers rule.

**Lock screen.** `/etc/pam.d/hyprlock` comes with the `hyprlock` package. Check that it exists before you lock the screen for the first time, because hyprlock checks your password through it.

## Changing things

Edit the files in this repo, not in `~/.config`, then run `chezmoi apply`. `chezmoi edit ~/.config/kitty/kitty.conf` opens the repo's copy of a file, and `chezmoi cd` opens a shell in the repo for git.

Some apps rewrite their own files: nvim's `lazy-lock.json`, fcitx5 and VS Code. Then `chezmoi diff` shows their changes as differences, and `chezmoi re-add` copies them back into the repo.

`hyprland.lua`, `~/.bashrc`, `git/config` and `uwsm/env` are templates, which `re-add` skips. For those, always edit the repo copy: a change made to the file in `~/.config` is lost at the next `chezmoi apply`.

## Settings for one machine only

Each machine can have a folder `.chezmoitemplates/machines/<name>/`, named after the machine name given to `chezmoi init`. Every file in it is optional:

| File | Is added to |
|---|---|
| `hyprland.lua` | the end of `hypr/hyprland.lua`: monitors and scale, the webcam and touchpad keys |
| `bashrc` | the end of `~/.bashrc`, including the lines installers add |
| `gitconfig` | the end of `git/config` |

The repo is public, so private settings, such as disk names, mount paths, accounts and `safe.directory` paths, stay out of it. Put them in these two files, which chezmoi doesn't manage. Each is read only if it exists:

| File | Read by |
|---|---|
| `~/.bashrc.local` | `~/.bashrc`, just before the machine's part |
| `~/.config/git/config.local` | `git/config`, last |

Values that shared files read are in `.chezmoidata/machines.toml`. So far that is only `cursor_size`, the `XCURSOR_SIZE` in `uwsm/env`, which defaults to 24.

Installers such as nvm, pyenv and SDKMAN append to `~/.bashrc`. When one does, `chezmoi diff` shows the new lines; move them into the machine's `bashrc`, since `chezmoi re-add` doesn't update templates. SDKMAN wants its line last, and the machine's part comes last.
