local sensing_radar = 
{
    name = "sensing-radar",
    type = "assembling-machine",
    fixed_recipe = "cooling",
    rotate = true,
    show_recipe_icon = false,
    show_recipe_icon_on_map = false,
    orientation_to_variation = true,
    use_mirroring = true,
    icon = "__base__/graphics/icons/big-electric-pole.png",
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    tall = true,
    match_animation_speed_to_activity = false,
    fluid_boxes =
    {
        {
            production_type = "input",
            pipe_picture = require("__base__.prototypes.entity.assembler-pictures").assembler2pipepictures,
            pipe_covers = pipecoverspictures(),
            volume = 500,
            pipe_connections = {{ flow_direction = "input", direction = defines.direction.south, position = {1, 1} }},
            secondary_draw_orders = { north = -1 },
        },
        {
            production_type = "output",
            pipe_picture = require("__base__.prototypes.entity.assembler-pictures").assembler2pipepictures,
            pipe_covers = pipecoverspictures(),
            volume = 500,
            pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {-1, 1} }},
            secondary_draw_orders = { north = -1 },
        },
    },
    graphics_set = {
        animation_progress = 0.5,
        animation =
        {
            layers =
            {
                {
                    filename = "__Space-Warfare__/graphics/entity/sensing_radar/sensing-radar-base.png",
                    priority = "high",
                    frame_count = 1,
                    width = 196,
                    height = 552,
                    repeat_count = 64,
                    scale = 0.5,
                    shift = util.by_pixel(0, -88),
                },
                {
                    filename = "__base__/graphics/entity/radar/radar.png",
                    priority = "high",
                    width = 196,
                    height = 254,
                    apply_projection = false,
                    direction_count = 64,
                    line_length = 8,
                    shift = util.by_pixel(1.0, -16.0-100),
                    scale = 0.35,
                    frame_count = 64,
                },
            }
        },
        working_visualisations =
        {
            {
                animation = util.sprite_load("__base__/graphics/entity/assembling-machine-3/assembling-machine-3-status-light",
                {
                    priority = "high",
                    repeat_count = 64,
                    draw_as_glow = true,
                    blend_mode = "additive",
                    scale = 0.5,
                }),
            }
        }
    },
    collision_box = {{-1.2, -1.2}, {1.2, 1.2}},
    collision_mask = {layers={is_object = true, is_lower_object = true, transport_belt = true}},
    max_health = 600,
    minable = {mining_time = 0.2, result = "sensing-radar"},
    energy_usage = "540kW",
    crafting_speed = 0.1,
    crafting_categories = {"sensing"},
    energy_source =
    {
        type = "electric",
        usage_priority = "secondary-input",
        emissions_per_minute = { pollution = 1 }
    },
    tile_buildability_rules =
    {
        {area = {{-1.4, -1.4}, {1.4, 1.4}}, required_tiles = {layers = {ground_tile = true}}, colliding_tiles = {layers = {empty_space = true}}, remove_on_collision = true},
    },
    surface_conditions =
    {
        {
            property = "pressure",
            min = 0,
            max = 0
        }
    },
    tile_height = 3,
    tile_width = 3,
    selection_box = {{-1.5, -1.5}, {1.5, 1.5}},
}

data:extend({
    sensing_radar,
    {
        type = "recipe-category",
        name = "sensing"
    },
    {
        type = "item",
        name = "sensing-radar",
        stack_size = 1,
        icon = "__Space-Warfare__/graphics/icons/remote-sensing-telescope-icon.png", --TODO: CHANGE THIS TO A CUSTOM ICON
        subgroup = "space-related",
        weight = 1000000,
        place_result = "sensing-radar"
    },
    {
        type = "recipe",
        name = "sensing-radar",
        icon = "__Space-Warfare__/graphics/icons/remote-sensing-telescope-icon.png", --TODO: CHANGE THIS TO A CUSTOM ICON
        energy_required = 20,
        enabled = false,
        ingredients =
        {
            {type = "item", name = "steel-plate", amount = 50},
            {type = "item", name = "quantum-processor", amount = 10},
            {type = "item", name = "pipe", amount = 20},
            {type = "item", name = "radar", amount = 5}
        },
        results = {{type = "item", name = "sensing-radar", amount = 1}}
    },
    {
        type = "recipe",
        name = "cooling",
        categories = {"sensing"},
        icon = "__Space-Warfare__/graphics/icons/snowflake.png",
        ingredients = {{type = "fluid", name = "fluoroketone-cold", amount = 10, temperature = -150, ignored_by_stats = 10}},
        results = {{type = "fluid", name = "fluoroketone-hot", amount = 10, ignored_by_stats = 10}},
        raise_on_crafted = true,
        hidden = true,
        enabled = true,
    },
})