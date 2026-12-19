# scripts

Small scripts that keys in `hypr/hyprland.lua` run. `ocr` is on for every machine. `toggle-webcam` and `touchpad` depend on the hardware, so a machine turns them on in its own `local.lua`: `.chezmoitemplates/machines/<name>/local.lua` in the repo, which chezmoi installs as `hypr/local.lua`. `hyprland.lua` loads that file last.

## ocr

Select an area of the screen and its text is copied to the clipboard. Bound to Super+W in `hyprland.lua`.

It takes a screenshot with `hyprshot`, enlarges it with ImageMagick, reads the text with `tesseract` (English) and copies it with `wl-copy`. The packages are in the main [README](../README.md).

## toggle-webcam

```
toggle-webcam [on|off]    # no argument toggles
```

Turns the webcam on or off by unbinding its USB device. It finds the camera on its own: the first USB device with a video interface, or with "cam" in its product name. It exits 1 and changes nothing if there is none.

Unbinding needs root, so allow only that, with `sudo visudo -f /etc/sudoers.d/webcam`, replacing `<you>`:

```
<you> ALL=(ALL) NOPASSWD: /usr/bin/tee /sys/bus/usb/drivers/usb/unbind, /usr/bin/tee /sys/bus/usb/drivers/usb/bind
```

Then add this to the machine's `local.lua`. It turns the camera off at every login and makes the webcam key toggle it:

```lua
local scripts = os.getenv("HOME") .. "/.config/scripts"
hl.on("hyprland.start", function()
    hl.exec_cmd(scripts .. "/toggle-webcam off")
end)
hl.bind("XF86WebCam", hl.dsp.exec_cmd(scripts .. "/toggle-webcam"), { locked = true, repeating = true })
```

To check it: run `scripts/toggle-webcam on`, then `off`, then `on` again. After `off`, the camera is found again only by its name, so one without "cam" in its USB product name can't be turned back on by the script. To check what the key sends, run `wev` (`pacman -S wev`) and look for `XF86WebCam`.

## touchpad

```
touchpad [device name]
```

Turns the touchpad on or off, with a notification. Without a name, it uses the one device in `hyprctl devices` with "touchpad" in its name. It exits 1 and changes nothing if there is none, or more than one. It needs `jq` and `libnotify`.

To turn it on, add this to the machine's `local.lua`:

```lua
local scripts = os.getenv("HOME") .. "/.config/scripts"
hl.bind("XF86TouchpadToggle", hl.dsp.exec_cmd(scripts .. "/touchpad"))
```

`hyprctl devices -j | jq -r '.mice[].name'` lists the device names. If more than one has "touchpad" in it, pass the one you want: `scripts .. "/touchpad elan1200:00-04f3:309f-touchpad"`. To check what the key sends, run `wev` and look for `XF86TouchpadToggle`.

If both are in the same `local.lua`, `local scripts = ...` only needs to be there once.
