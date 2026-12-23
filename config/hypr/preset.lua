local function cfg(t) local ok, e = pcall(hl.config, t) if not ok then print("preset.lua: " .. tostring(e)) end end
cfg({ general = { border_size = 1,
    col = { active_border = "rgba(f2f2f2cc)", inactive_border = "rgba(ffffff10)" } } })
cfg({ decoration = { rounding_power = 2.4,
    shadow = { enabled = true, range = 34, render_power = 3, color = 0xaa000000 } } })
local home = os.getenv("HOME")
local off = io.open(home .. "/.config/quickshell/presets/capsule/state/curve-off", "r")
if off then off:close() else cfg({ decoration = { screen_shader = home .. "/.config/hypr/shaders/capsule-curve.frag" } }) end
