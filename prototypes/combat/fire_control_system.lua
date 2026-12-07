
data:extend({
    {
        type = "item",
        name = "fire-control-system",
        icon = "__Space-Warfare__/graphics/entity/fire_control_system/radio-station-icon.png",
        icon_size = 64,
        subgroup = "space-related",
        weight = 1000000,
        order = "a[items]-b[fire-control-system]",
        place_result = "fire-control-system",
        stack_size = 1,
    },
    {
        type = "recipe",
        name = "fire-control-system",
        enabled = false,
        energy_required = 10,
        ingredients =
        {
            {type = "item", name = "steel-plate", amount = 50},
            {type = "item", name = "processing-unit", amount = 5},
            {type = "item", name = "copper-cable", amount = 20}
        },
        results = {
            {type = "item", name = "fire-control-system", amount = 1}
        }
    },
    {
        type = "virtual-signal",
        name = "space-warfare-signal",
        icon = "__Space-Warfare__/graphics/icons/space-warfare-signal.png",
        subgroup = "virtual-signal",
        order = "i[space-warfare-signal]"
    }
})

local fire_control_system = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])
local vanilla_radar = data.raw["radar"]["radar"]
fire_control_system.name = "fire-control-system"
fire_control_system.minable.result = "fire-control-system"
fire_control_system.icon = "__Space-Warfare__/graphics/entity/fire_control_system/radio-station-icon.png"
fire_control_system.icon_size = 64
fire_control_system.collision_box = {{-0.9, -0.9}, {0.9, 0.9}}
fire_control_system.selection_box = {{-1, -1}, {1, 1}}
fire_control_system.subgroup = "space-related"
fire_control_system.flags = { "placeable-player", "player-creation" }
fire_control_system.minable = { mining_time = 0.5, result = "fire-control-system" }
fire_control_system.fast_replaceable_group = "fire-control-system"
fire_control_system.max_health = 1000
fire_control_system.corpse = "medium-remnants"
fire_control_system.surface_conditions = {{property = "gravity", max = 0}}
local layers = {
    layers = {
        {
            filename = "__Space-Warfare__/graphics/entity/fire_control_system/radio-station-animation-1.png",
            priority = "high",
            size = {160, 290},
            scale = 0.45,
            shift = {0, -0.5},
            apply_projection = false,
            line_length = 8,
            direction_count = 20,
            animation_speed = 0.25
        },
        {
            filename = "__Space-Warfare__/graphics/entity/fire_control_system/radio-station-shadow.png",
            priority = "high",
            size = {400, 350},
            scale = 0.45,
            shift = {0, -0.5},
            draw_as_shadow = true,
            apply_projection = false,
            line_length = 8,
            direction_count = 20,
            animation_speed = 0.25
        }
    }
}
fire_control_system.sprites = {north = layers, east  = layers, south = layers, west  = layers}
local wire_connection = {
    wire = {green = {-22/32,-22/32}, red = {-15/32,-22/32}},
    shadow = {green = {-26/32,16/32}, red = {-26/32,17/32}}
}

fire_control_system.circuit_wire_connection_points = {
    wire_connection,
    wire_connection,
    wire_connection,
    wire_connection
}

fire_control_system.activity_led_sprites = util.empty_sprite()
data:extend{fire_control_system}
