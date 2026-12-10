-- Minimal synthetic fixture matching integration-relevant upstream lines.
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"
hl.config({ general = { gaps_in = 5 } })
local mainMod = "SUPER"
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("hyprshutdown"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
