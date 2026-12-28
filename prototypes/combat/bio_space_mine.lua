local make_asteroid_simulation = function(name, wait)
  return
  [[
    require("__core__/lualib/story")
    game.simulation.camera_position = {0, 0}

    for x = -8, 8, 1 do
      for y = -3, 3 do
        game.surfaces[1].set_tiles{{position = {x, y}, name = "empty-space"}}
      end
    end

    for x = -1, 0, 1 do
      for y = -1, 0 do
        game.surfaces[1].set_chunk_generated_status({x, y}, defines.chunk_generated_status.entities)
      end
    end

    local story_table =
    {
      {
        {
          name = "start",
          action = function() game.surfaces[1].create_entity{name="]]..name..[[", position = {0, 0}, velocity = {0, 0.011}} end
        },
        {
          condition = story_elapsed_check(]]..wait..[[),
          action = function() story_jump_to(storage.story, "start") end
        }
      }
    }
    tip_story_init(story_table)
  ]]
end

-- BIO SPACE MINE ENTITY
local bio_space_mine = table.deepcopy(data.raw["asteroid"]["small-carbonic-asteroid"])
bio_space_mine.name = "bio-space-mine"
bio_space_mine.icon = "__Space-Warfare__/graphics/icons/bio-space-mine.png"
bio_space_mine.factoriopedia_simulation = { hide_factoriopedia_gradient = true, init = make_asteroid_simulation("bio-space-mine", "7") }
bio_space_mine.icon_size = 64
bio_space_mine.resistances = {}
--bio_space_mine.max_health = 1000
--bio_space_mine.damage_per_hp = 0.01
for i = 2, 10 do bio_space_mine.graphics_set.variations[i] = nil end
bio_space_mine.graphics_set.normal_strength = 1
bio_space_mine.graphics_set.light_width = 0
bio_space_mine.graphics_set.brightness = 1
bio_space_mine.graphics_set.specular_strength = 5
bio_space_mine.graphics_set.specular_power = 6
bio_space_mine.graphics_set.specular_purity = 0
bio_space_mine.graphics_set.sss_contrast = 1
bio_space_mine.graphics_set.sss_amount = .3 --actual brightness value
bio_space_mine.graphics_set.ambient_light = {0.5, 0.5, 0.5, 1}
bio_space_mine.graphics_set.variations[1].color_texture = {filename = "__Space-Warfare__/graphics/icons/bio-space-mine.png", size = 64}
bio_space_mine.graphics_set.variations[1].normal_map = {filename = "__Space-Warfare__/graphics/entity/bio_space_mine/NormalMap.png", size = 64}
bio_space_mine.graphics_set.variations[1].roughness_map = {filename = "__Space-Warfare__/graphics/entity/bio_space_mine/RoughnessMap4.png", size = 64}
--bio_space_mine.graphics_set.variations[1].shadow_shift = {0, 0}

bio_space_mine.graphics_set.rotation_speed = 0.0015
--bio_space_mine.graphics_set.sprite = {filename = "__Space-Warfare__/graphics/icons/bio-space-mine.png", size = 64}

bio_space_mine.dying_trigger_effect = {{
    type = "create-entity",
    entity_name =  "gmo-wriggler",
    find_non_colliding_position = false,
    offsets =
    {
        util.rotate_position({0,1}, 0.1),
        util.rotate_position({0,1}, 0.3),
        util.rotate_position({0,1}, 0.5),
        util.rotate_position({0,1}, 0.7),
        util.rotate_position({0,1}, 0.9),
        util.rotate_position({0,2}, 0.0),
        --[[
        util.rotate_position({0,2}, 0.05),
        util.rotate_position({0,2}, 0.1),
        util.rotate_position({0,2}, 0.15),
        util.rotate_position({0,2}, 0.2),
        util.rotate_position({0,2}, 0.25),
        util.rotate_position({0,2}, 0.3),
        util.rotate_position({0,2}, 0.35),
        util.rotate_position({0,2}, 0.4),
        util.rotate_position({0,2}, 0.45),
        util.rotate_position({0,2}, 0.5),
        util.rotate_position({0,2}, 0.55),
        util.rotate_position({0,2}, 0.6),
        util.rotate_position({0,2}, 0.65),
        util.rotate_position({0,2}, 0.7),
        util.rotate_position({0,2}, 0.75),
        util.rotate_position({0,2}, 0.8),
        util.rotate_position({0,2}, 0.85),
        util.rotate_position({0,2}, 0.9),
        util.rotate_position({0,2}, 0.95),
        ]]
    }
}}

local gmo_wriggler = table.deepcopy(data.raw.unit["big-wriggler-pentapod-premature"])
gmo_wriggler.name = "gmo-wriggler"
gmo_wriggler.resistances = {
    {
    percent = 50,
    type = "laser"
    },
    {
    decrease = 5,
    type = "physical"
    },
}
gmo_wriggler.collision_mask = {layers={space_enemy = true}, not_colliding_with_itself=true}
gmo_wriggler.max_pursue_distance = 100


data:extend{gmo_wriggler}
data:extend{bio_space_mine}

-- SPORE SPREADING RECIPE

data:extend({{
    type = "recipe",
    name = "spore-spreading",
    categories = {"chemistry"},
    subgroup = "fluid-recipes",
    enabled = false,
    energy_required = 30,
    auto_recycle = false,
    icons = {
        {
            icon = "__space-age__/graphics/icons/bioflux.png",
            shift = {0,16},
        },
        {
            icon = "__base__/graphics/icons/tooltips/tooltip-category-steam.png",
            icon_size = 40,
            shift = {0,-16},
        }
      },
    icon_size = 64,
    ingredients = {{type = "item", name = "bioflux", amount = 1}},
    results = {},
    raise_on_crafted = true,
    crafting_machine_tint = {primary = {255,0,0,255},secondary = {0,100,0,255},tertiary = {255,0,0,255}, quaternary = {255,0,0,255}},
    surface_conditions = {{property = "gravity", max = 0}}
}})


-- BIO SPACE MINE ITEM AND RECIPE
data:extend({
{
    type = "item",
    name = "bio-space-mine",
    icon = "__Space-Warfare__/graphics/icons/bio-space-mine.png",
    subgroup = "defensive-structure",
    default_import_location = "gleba",
    stack_size = 50,
    weight = 10000,
},
{
    type = "recipe",
    name = "bio-space-mine",
    enabled = false,
    energy_required = 10,
    icon = "__Space-Warfare__/graphics/icons/bio-space-mine.png",
    icon_size = 64,
    categories = {"organic", "crafting"},
    allow_productivity = true,
    ingredients = {
        {type = "item", name = "pentapod-egg", amount = 5},
        {type = "item", name = "nutrients", amount = 5},
        {type = "item", name = "iron-plate", amount = 5},
        {type = "item", name = "electronic-circuit", amount = 2},
    },
    results = {{type="item", name="bio-space-mine", amount = 1}},
    crafting_machine_tint = {primary = {0,255,0,255},secondary = {0,255,0,255},tertiary = {0,255,0,255}, quaternary = {0,255,0,255}}
}
})