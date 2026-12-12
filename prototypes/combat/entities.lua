-- TARGET DUMMY FOR GUN TURRETS
data:extend(
    {
        {
            type = "trigger-target-type",
            name = "pvp-target-dummy",
        },
        {
            name = "pvp-target-dummy",
            type = "simple-entity-with-force",
            flags = {"not-on-map"},
            health = 100000,
            collision_box = nil,
            collision_mask = {layers = {}},
            selection_box = nil,
            hidden = true,
            trigger_target_mask = { "pvp-target-dummy" },
            picture = {
            filename = "__base__/graphics/entity/iron-chest/iron-chest.png",
            size = 1,
            scale = 0.5,
            },
            resistances = {
            { type = "physical", percent = 100 },
            { type = "fire", percent = 100 },
            { type = "impact", percent = 100 },
            { type = "laser", percent = 100 },
            { type = "explosion", percent = 100 },
            { type = "acid", percent = 100 },
            { type = "electric", percent = 100 },
            { type = "poison", percent = 100 }
            },
        }
    }
)