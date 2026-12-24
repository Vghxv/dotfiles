# dotfiles

My personal dotfiles for Arch Linux and Hyprland 0.57 or newer, managed with [chezmoi](https://www.chezmoi.io/).

The desktop itself comes from [voyager](https://github.com/Vghxv/voyager), which is installed first: Hyprland's `hyprland.lua`, the bar, notifications, the lock and idle settings, the wallpaper and the light/dark switch. These dotfiles add the personal layer on top. voyager's `hyprland.lua` loads `hypr/user.lua` last, if it exists, and this repo manages that file.

Paths below are relative to `~/.config` (`dot_config/` in this repo).

## Setting up a new machine

### 1. Install voyager

Follow [its README](https://github.com/Vghxv/voyager#readme). It installs Hyprland and the packages the desktop needs, and explains how to start it.

### 2. Install packages

From the Arch repositories:

```bash
sudo pacman -S --needed git chezmoi openssh jq \
  kitty rofi rofimoji neovim eza \
  fcitx5 fcitx5-gtk fcitx5-qt fcitx5-chewing fcitx5-chinese-addons \
  hyprshot tesseract-data-eng imagemagick wl-clipboard libnotify \
  ttf-firacode-nerd ttf-jetbrains-mono-nerd papirus-icon-theme \
  noto-fonts-cjk noto-fonts-emoji
```

For other ways to install Neovim, see [neovim.io](https://neovim.io/).

This list is only what the config here needs on top of voyager. Apps that a key merely opens (the browser on Super+B, the file manager on Super+E, the editor on Super+D, airpods-tui on Super+I) are yours to choose and install, and so are the programs behind the other shell aliases (`yazi`, `reflector`, `libinput-tools`).

What the less obvious ones are for:

| Package | Used by |
|---|---|
| `jq` | `scripts/touchpad` |
| `tesseract` (comes with `tesseract-data-eng`), `imagemagick`, `wl-clipboard`, `hyprshot` | `scripts/ocr` (Super+W) |
| `libnotify` | `notify-send`, in `scripts/ocr` and `scripts/touchpad` |
| `papirus-icon-theme`, the Nerd Fonts | rofi and kitty |
| `noto-fonts-cjk` | Chinese typed with fcitx5 |
| `noto-fonts-emoji` | rofimoji (Super+F) |
| `openssh` | `ssh-agent.socket`, which `SSH_AUTH_SOCK` in `uwsm/env` points to |
| `eza` | `ls` in `~/.bashrc` |

### 3. Install the dotfiles

This replaces `~/.bashrc` too, so check `chezmoi diff` before applying.

```bash
chezmoi init Vghxv   # asks for the machine name
chezmoi diff
chezmoi apply
```

The machine name picks the folder in `.chezmoitemplates/machines/`. A new machine works without one; see [Settings for one machine only](#settings-for-one-machine-only). SSH remote: `git@github.com:Vghxv/dotfiles.git`.

### 4. User services and uwsm

`uwsm/env` and `uwsm/env-hyprland` set the input method, cursor size, `PATH` and `SSH_AUTH_SOCK` variables. The cursor theme comes from voyager; the size here overrides its default. uwsm reads them when Hyprland is started through it, as voyager's README describes.

Enable the SSH agent, which this repo does not track:

```bash
systemctl --user enable --now ssh-agent.socket
```

### 5. System files outside `~/.config`

**Webcam and touchpad keys.** These depend on the machine, so they are left out of the shared `user.lua`. To turn them on, see [scripts/README.md](dot_config/scripts/README.md). The webcam one needs a sudoers rule.

**Autologin.** Only do this with full-disk encryption: the LUKS passphrase at boot is then the only password.

```bash
sudo mkdir -p /etc/sddm.conf.d
printf '[Autologin]\nUser=%s\nSession=hyprland-uwsm\n' "$USER" | sudo tee /etc/sddm.conf.d/autologin.conf
```

Logging out still shows the SDDM login screen. No keyring is set up; Brave uses `--password-store=basic` instead.

## Changing things

- Templates, so always edit the repo copy: `hypr/user.lua`, `~/.bashrc`, `git/config`, `uwsm/env`.
- `hypr/user.lua` runs after voyager's config, so its settings win. Binding a key twice runs both binds, so to change a key voyager binds, call `hl.unbind` with voyager's exact key string (`"SUPER + Q"`) before `hl.bind`.
- Rewritten by their apps, so pick up changes with `chezmoi re-add`: nvim's `lazy-lock.json` and fcitx5.

## Settings for one machine only

`.chezmoitemplates/machines/<name>/`, every file optional:

| File | Appended to |
|---|---|
| `user.lua` | `hypr/user.lua`: monitors and scale, the webcam and touchpad keys |
| `bashrc` | `~/.bashrc`, including the lines installers add |
| `gitconfig` | `git/config` |

The repo is public, so private settings (disk names, mount paths, accounts, `safe.directory` paths) go in these unmanaged files, read only if they exist:

| File | Read by |
|---|---|
| `~/.bashrc.local` | `~/.bashrc`, just before the machine's part |
| `~/.config/git/config.local` | `git/config`, last |

`.chezmoidata/machines.toml` holds per-machine values for shared files. So far only `cursor_size`: `XCURSOR_SIZE` in `uwsm/env`, default 36.

Lines that installers (nvm, pyenv, SDKMAN) append to `~/.bashrc` go in the machine's `bashrc`. SDKMAN wants its line last, and the machine's part comes last.
