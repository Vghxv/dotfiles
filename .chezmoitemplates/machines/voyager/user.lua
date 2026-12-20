-- Webcam: off at login, XF86WebCam toggles it. Needs the sudoers rule in dot_config/scripts/README.md.
hl.on("hyprland.start", function()
    hl.exec_cmd(scripts .. "/toggle-webcam off")
end)
hl.bind("XF86WebCam", hl.dsp.exec_cmd(scripts .. "/toggle-webcam"), { locked = true, repeating = true })

-- Touchpad: XF86TouchpadToggle turns it on and off. See dot_config/scripts/README.md.
hl.bind("XF86TouchpadToggle", hl.dsp.exec_cmd(scripts .. "/touchpad"))
