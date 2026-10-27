
local detector_radar = table.deepcopy(data.raw["radar"]["radar"])
detector_radar.name = "low-orbit-scanner"
detector_radar.max_distance_of_sector_revealed = 0
detector_radar.max_distance_of_nearby_sector_revealed = 0
detector_radar.rotation_speed = 0.001
detector_radar.icon = "__aai-signal-transmission__/graphics/icons/signal-receiver.png"
detector_radar.collision_box = {{-4.3, -4.3}, {4.3, 4.3}}
detector_radar.selection_box = {{-4.5, -4.5}, {4.5, 4.5}}
detector_radar.energy_usage = "2MW"
detector_radar.corpse = "big-remnants"
detector_radar.minable = {mining_time = 5, result = "low-orbit-scanner"}
detector_radar.energy_per_sector = "50MJ"
detector_radar.pictures =
{
  layers =
  {
    {
      filename = "__aai-signal-transmission__/graphics/entity/signal-receiver/signal-receiver.png",
      priority = "high",
      width = 4688/8,
      height = 5440/8,
      frame_count = 64,
      line_length = 8,
      shift = util.by_pixel(1, -26),
      animation_speed = 0.15,
      scale = 0.5,
      direction_count = 64,
    },
    {
      draw_as_shadow = true,
      filename = "__aai-signal-transmission__/graphics/entity/signal-receiver/signal-receiver-shadow.png",
      priority = "high",
      width = 5440/8,
      height = 4800/8,
      frame_count = 64,
      line_length = 8,
      shift = util.by_pixel(25, 19),
      scale = 0.5,
      direction_count = 64,
    }
  }
}

local detector_radar_item = table.deepcopy(data.raw["item"]["radar"])
detector_radar_item.name = "low-orbit-scanner"
detector_radar_item.stack_size = 1
detector_radar_item.place_result = "low-orbit-scanner"
detector_radar_item.subgroup = "space-related"
detector_radar_item.icon = "__aai-signal-transmission__/graphics/icons/signal-receiver.png"

local detector_radar_recipe = {
  type = "recipe",
  name = "low-orbit-scanner",
  energy_required = 20,
  enabled = true, -- Available right at the start for testing
  ingredients = {
    {type = "item", name = "steel-plate", amount = 250},
    {type = "item", name = "iron-gear-wheel", amount = 50},
    {type = "item", name = "advanced-circuit", amount = 50}
  },
  results = {{type = "item", name = "low-orbit-scanner", amount = 1}}
}

data:extend{detector_radar}
data:extend{detector_radar_item}
data:extend{detector_radar_recipe}