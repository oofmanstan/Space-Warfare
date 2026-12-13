
data:extend({
    {
        type = "bool-setting",
        name = "Space-Warfare-Tournament-Mode",
        setting_type = "startup",
        default_value = true
    },
    {
        type = "bool-setting",
        name = "Space-Warfare-PVE",
        setting_type = "startup",
        default_value = false
    },
    {
        type = "double-setting",
        name = "Space-Warfare-PVE-Spawn-Multiplier",
        setting_type = "runtime-global",
        default_value = 1,
        minimum_value = .5
    },
    {
        type = "double-setting",
        name = "Space-Warfare-PVE-Cooldown-Multiplier",
        setting_type = "runtime-global",
        default_value = 1,
        minimum_value = .1
    }
})