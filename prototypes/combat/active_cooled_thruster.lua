
local active_cooled_thruster = table.deepcopy(data.raw["thruster"]["thruster"])
active_cooled_thruster.name = "active-cooled-thruster"
active_cooled_thruster.icons = {
    {
        icon = "__space-age__/graphics/icons/thruster.png"
    },
    {
        icon = "__space-age__/graphics/icons/fluid/fluoroketone-cooling.png",
        shift = {20, 20},
    }
}
active_cooled_thruster.fuel_fluid_box.filter = "supercooled-thruster-fuel"
active_cooled_thruster.oxidizer_fluid_box.filter = "supercooled-thruster-oxidizer"
active_cooled_thruster.min_performance = {fluid_volume = 0.1, fluid_usage = 0.1, effectivity = 3}
active_cooled_thruster.max_performance = {fluid_volume = 0.8, fluid_usage = 2, effectivity = 1.53}
active_cooled_thruster.minable = {mining_time = 0.1, result = "active-cooled-thruster"}
active_cooled_thruster.graphics_set.animation = util.sprite_load("__Space-Warfare__/graphics/entity/thruster/active-cooled-thruster",
{
    animation_speed = 0.5,
    frame_count = 64,
    scale = 0.5,
    shift = {0,3}
})
active_cooled_thruster.graphics_set.working_visualisations =
{
    {
        always_draw = true,
        name = "pipe-1",
        enabled_by_name = true,
        animation =
        {
            filename = "__Space-Warfare__/graphics/entity/thruster/active-cooled-thruster-pipe-connection-1.png",
            width = 384,
            height = 832,
            shift = util.by_pixel(0, 95),
            scale = 0.5
        }
    },
    {
        always_draw = true,
        name = "pipe-2",
        enabled_by_name = true,
        animation =
        {
            filename = "__Space-Warfare__/graphics/entity/thruster/active-cooled-thruster-pipe-connection-2.png",
            width = 384,
            height = 832,
            shift = util.by_pixel(0, 96),
            scale = 0.5
        }
    },
    {
        always_draw = true,
        name = "pipe-3",
        enabled_by_name = true,
        animation =
        {
            filename = "__Space-Warfare__/graphics/entity/thruster/active-cooled-thruster-pipe-connection-3.png",
            width = 384,
            height = 832,
            shift = util.by_pixel(0, 96),
            scale = 0.5
        }
    },
    {
        always_draw = true,
        name = "pipe-4",
        enabled_by_name = true,
        animation =
        {
            filename = "__Space-Warfare__/graphics/entity/thruster/active-cooled-thruster-pipe-connection-4.png",
            width = 384,
            height = 832,
            shift = util.by_pixel(0, 95),
            scale = 0.5
        }
    },
    {
        fadeout = true,
        animation = util.sprite_load("__space-age__/graphics/entity/thruster/thruster-light",
        {
            animation_speed = 0.5,
            frame_count = 64,
            blend_mode = "additive",
            draw_as_glow = true,
            scale = 0.5,
            shift = {0,3}
        }),
    },
}
active_cooled_thruster.graphics_set.corpse = "active-cooled-thruster-remnants"

local thruster_item = table.deepcopy(data.raw["item"]["thruster"])
local prop = 120
local ketone = 5

data:extend({
    {
        type = "item",
        name = "active-cooled-thruster",
        icons = {
            {
                icon = "__space-age__/graphics/icons/thruster.png"
            },
            {
                icon = "__space-age__/graphics/icons/fluid/fluoroketone-cooling.png",
                shift = {20, 20},
            }
        },
        subgroup = "space-platform",
        default_import_location = "aquilo",
        order = "f[thruster]",
        inventory_move_sound = thruster_item.inventory_move_sound,
        pick_sound = thruster_item.pick_sound,
        drop_sound = thruster_item.drop_sound,
        place_result = "active-cooled-thruster",
        stack_size = 10,
        weight = 200*kg
    },
    {
        type = "fluid",
        name = "supercooled-thruster-fuel",
        icon = "__Space-Warfare__/graphics/icons/supercooled-thruster-fuel.png",
        subgroup = "fluid",
        order = "b[new-fluid]-a[space]-a[thruster-fuel]",
        default_temperature = 25,
        fuel_value = "50kJ",
        base_color = {0.53, 0.1, 0},
        flow_color = {0.93, 0.68, 0.2},
        auto_barrel = false
    },
    {
        type = "fluid",
        name = "supercooled-thruster-oxidizer",
        icon = "__Space-Warfare__/graphics/icons/supercooled-thruster-oxidizer.png",
        subgroup = "fluid",
        order = "b[new-fluid]-a[space]-b[thruster-oxidizer]",
        default_temperature = 25,
        fuel_value = "50kJ",
        base_color = {0.0, 0.1, 0.53},
        flow_color = {0.2, 0.68, 0.93},
        auto_barrel = false
    },
    {
        type = "recipe",
        name = "active-cooled-thruster",
        enabled = false,
        ingredients =
        {
            {type = "item", name = "steel-plate", amount = 10},
            {type = "item", name = "quantum-processor", amount = 10},
            {type = "item", name = "engine-unit", amount = 10},
            {type = "item", name = "pipe", amount = 20}
        },
        energy_required = 20,
        results = {{type="item", name="active-cooled-thruster", amount=1}}
    },
    {
        type = "recipe",
        name = "supercooled-thruster-fuel",
        icons = {
            {
                icon = "__space-age__/graphics/icons/fluid/thruster-fuel.png"
            },
            {
                icon = "__space-age__/graphics/icons/fluid/fluoroketone-cooling.png",
                shift = {20, 20},
            }
        },
        categories = {"cryogenics"},
        subgroup="space-processing",
        order = "a[thruster-fuel]",
        auto_recycle = false,
        enabled = false,
        ingredients =
        {
            {type = "fluid", name = "thruster-fuel", amount = prop},
            {type = "fluid", name = "fluoroketone-cold", amount = ketone, temperature = -150, ignored_by_stats = ketone},
        },
        surface_conditions =
        {
            {
                property = "gravity",
                min = 0,
                max = 0
            }
        },
            energy_required = 5,
            results = {
                {type = "fluid", name = "supercooled-thruster-fuel", amount = prop/2},
                {type = "fluid", name = "fluoroketone-hot", amount = ketone, ignored_by_stats = ketone},
            },
            allow_productivity = false,
            crafting_machine_tint =
        {
            primary = {r = 0.881, g = 0.100, b = 0.000, a = 0.502},
            secondary = {r = 0.930, g = 0.767, b = 0.605, a = 0.502},
            tertiary = {r = 0.873, g = 0.649, b = 0.542, a = 0.502},
            quaternary = {r = 0.629, g = 0.174, b = 0.000, a = 0.502},
        }
    },
    {
        type = "recipe",
        name = "supercooled-thruster-oxidizer",
        icons = {
            {
                icon = "__space-age__/graphics/icons/fluid/thruster-oxidizer.png"
            },
            {
                icon = "__space-age__/graphics/icons/fluid/fluoroketone-cooling.png",
                shift = {20, 20},
            }
        },
        categories = {"cryogenics"},
        subgroup="space-processing",
        order = "c[thruster-oxidizer]",
        auto_recycle = false,
        enabled = false,
        ingredients =
        {
            {type = "fluid", name = "thruster-oxidizer", amount = prop},
            {type = "fluid", name = "fluoroketone-cold", amount = ketone, temperature = -150, ignored_by_stats = ketone},
        },
        surface_conditions =
        {
            {
                property = "gravity",
                min = 0,
                max = 0
            }
        },
            energy_required = 5,
            results = {
                {type = "fluid", name = "supercooled-thruster-oxidizer", amount = prop/2},
                {type = "fluid", name = "fluoroketone-hot", amount = ketone, ignored_by_stats = ketone}
            },
            allow_productivity = false,
            crafting_machine_tint =
        {
            primary = {r = 0.082, g = 0.396, b = 0.792, a = 0.502},
            secondary = {r = 0.161, g = 0.553, b = 0.796, a = 0.502},
            tertiary = {r = 0.059, g = 0.376, b = 0.545, a = 0.502},
            quaternary = {r = 0.683, g = 0.915, b = 1.000, a = 0.502},
        }
    },
})

data:extend({active_cooled_thruster})