-- AstraZen hook: auto-tune, and the installer on the live USB.
hl.on("hyprland.start", function()
  hl.exec_cmd("$HOME/.config/hypr/astrazen-auto-tune.sh")
  hl.exec_cmd("/usr/local/bin/astrazen-session")
end)
hl.on("config.reloaded", function()
  hl.exec_cmd("$HOME/.config/hypr/astrazen-auto-tune.sh")
end)
