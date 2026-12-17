# dotfiles

My `~/.config` for Arch Linux and Hyprland 0.57 or newer. Hyprland reads `hypr/hyprland.lua`; there is no `hyprland.conf`.

The bar, notifications, lock screen, wallpaper and light/dark switch are not here. They come from [voyager](https://github.com/Vghxv/voyager), which installs them into `~/.config`.

`.gitignore` ignores everything and then lists what is tracked, so a new file has to be added there first.

## Setting up a new machine

### 1. Install packages

From the Arch repositories:

```bash
sudo pacman -S --needed git git-lfs jq lua \
  hyprland uwsm hyprlock hypridle hyprpolkitagent hyprshot xdg-desktop-portal-hyprland \
  kitty thunar rofi rofimoji neovim \
  fcitx5 fcitx5-configtool fcitx5-gtk fcitx5-qt fcitx5-chewing fcitx5-chinese-addons \
  pipewire-pulse wireplumber libpulse playerctl brightnessctl \
  tesseract tesseract-data-eng imagemagick wl-clipboard libnotify \
  adw-gtk-theme ttf-firacode-nerd ttf-jetbrains-mono-nerd papirus-icon-theme
```

From the AUR:

```bash
yay -S --needed brave-bin visual-studio-code-bin airpods-tui-bin rose-pine-cursor rose-pine-hyprcursor
```

What the less obvious ones are for:

| Package | Used by |
|---|---|
| `jq` | `scripts/touchpad`, the Claude Code hook, voyager |
| `lua` | `luac`, which the Claude Code hook uses to check `hyprland.lua` |
| `libpulse` | `pactl`, in the microphone keys |
| `tesseract`, `imagemagick`, `wl-clipboard`, `hyprshot` | `scripts/ocr` (Super+W) |
| `libnotify` | `notify-send`, in `scripts/ocr` and `scripts/touchpad` |
| `rose-pine-cursor`, `rose-pine-hyprcursor` | the cursor themes set in `uwsm/` and `hyprland.lua` |
| `adw-gtk-theme` | the `adw-gtk3` GTK theme |
| `papirus-icon-theme`, the Nerd Fonts | rofi and kitty |

### 2. Check out this repo into `~/.config`

`~/.config` already has files in it, so `git clone` refuses. The checkout below **overwrites** any file that this repo also tracks and leaves the rest alone. Back up first if there is something to keep.

```bash
cd ~/.config
git init
git remote add origin https://github.com/Vghxv/dotfiles.git
git fetch
git checkout -f -t origin/main
```

To push over SSH later: `git remote set-url origin git@github.com:Vghxv/dotfiles.git`.

### 3. Start Hyprland through uwsm

```bash
uwsm start hyprland.desktop
```

Don't start plain `Hyprland`. `uwsm/env` sets the input method and cursor variables, and without `XCURSOR_SIZE` the startup block in `hyprland.lua` stops partway: no bar, no fcitx5. Voyager's wallpaper needs the uwsm session too.

Then enable the user services, which this repo does not track:

```bash
systemctl --user enable --now hypridle hyprpolkitagent
```

### 4. Install voyager

Set up Git LFS before cloning, or the images arrive as text stubs.

```bash
git lfs install
git clone https://github.com/Vghxv/voyager.git ~/repo/voyager
cd ~/repo/voyager
./eww/install.sh
./dunst/install.sh
./awww/install.sh        # run inside the uwsm session
./hyprlock/install.sh    # after the wallpaper, whose sky it shows
./doctor.sh              # checks everything
```

- Each installer names the packages it is missing. Together they need `dunst awww rust socat inotify-tools pavucontrol`, plus `networkmanager` or `iw`.
- `eww` has to be on Hyprland's `PATH`. The volume sliders' scroll step needs the `feat/scale-scroll-amount` branch of [Vghxv/eww](https://github.com/Vghxv/eww); the AUR `eww` does not have it.
- The boot splash (`plymouth/`) is optional and has its own [prerequisites](https://github.com/Vghxv/voyager/blob/main/plymouth/plymouth.md).

### 5. System files outside `~/.config`

**Webcam.** `scripts/toggle-webcam` and the bar's button disconnect the camera's USB device, which needs root. Allow only that, with `sudo visudo -f /etc/sudoers.d/webcam`, replacing `<you>`:

```
<you> ALL=(ALL) NOPASSWD: /usr/bin/tee /sys/bus/usb/drivers/usb/unbind, /usr/bin/tee /sys/bus/usb/drivers/usb/bind
```

Hyprland turns the camera off at every login. Press the webcam key or the bar's button to turn it on.

**Lock screen.** `/etc/pam.d/hyprlock` comes with the `hyprlock` package. Check that it exists before you lock the screen for the first time, because hyprlock checks your password through it.

**AirPods.** [airpods-tui](https://github.com/annoyedmilk/airpods-tui) needs this line under `[General]` in `/etc/bluetooth/main.conf`:

```
DeviceID = bluetooth:004C:0000:0000
```

The AUR package adds it. Without it AirPods still play audio, but battery and noise control stay empty. Then:

```bash
sudo systemctl enable --now bluetooth
sudo systemctl restart bluetooth
systemctl --user enable --now airpods-tui
```

AirPods that were paired before the line was there have to be removed and paired again.

## Check after the first login

| What | How to check | Where to change it |
|---|---|---|
| Charger detection | `systemd-ac-power; echo $?` prints 0 plugged in, 1 on battery | `hypr/hypridle.conf`, which picks its idle timeouts by it |
| Screen scale | `hyprctl monitors`; text is a comfortable size | `hypr/local.lua`, see below. The shared config sets 1 for every monitor |
| External monitor | `hyprctl monitors` shows the resolution and refresh rate you want | `hypr/local.lua`. The shared config uses the preferred mode of every monitor |
| Cursor size | it looks right at your scale | `XCURSOR_SIZE` in `uwsm/env` |
| Touchpad | `hyprctl devices -j \| jq -r '.mice[].name'` lists exactly one name with `touchpad` in it | otherwise pass the name to `scripts/touchpad` in `hypr/hyprland.lua` |
| Webcam | `scripts/toggle-webcam on`, then `off`, then `on` again | a camera without "cam" in its USB product name can't be found again once it is off |
| Function keys | `wev` (from `pacman -S wev`) shows `XF86WebCam` and `XF86TouchpadToggle` for the keys you expect | the binds in `hypr/hyprland.lua` |

### Settings for one machine only

`hyprland.lua` loads `hypr/local.lua` last if it exists, so anything in it overrides the shared config. Git ignores the file. For example, to make everything bigger on a high-resolution laptop screen:

```lua
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1.25 })
```
