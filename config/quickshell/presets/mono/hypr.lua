local function cfg(t) local ok, e = pcall(hl.config, t) if not ok then print("preset.lua: " .. tostring(e)) end end
cfg({ general = { border_size = 1,
    col = { active_border = "rgba(e6e6e6ff)", inactive_border = "rgba(ffffff1a)" } } })
cfg({ decoration = { rounding = 0, shadow = { enabled = false } } })
