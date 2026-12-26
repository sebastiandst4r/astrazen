-- Placeholder config. Drop your own hyprland.lua into airootfs/etc/skel/.config/hypr/
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.config({
  general = { gaps_in = 4, gaps_out = 8, border_size = 2 },
  decoration = { rounding = 10, blur = { enabled = true, size = 6, passes = 3 } },
})
hl.on("hyprland.start", function()
  hl.exec_cmd("waybar")
  hl.exec_cmd("mako")
  hl.exec_cmd("nm-applet")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)
-- Windows 11 keybinds
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("kitty btop"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("fuzzel"))
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
