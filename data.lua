--data.lua

require("prototypes.combat.projectile")
require("prototypes.combat.entities")
require("prototypes.combat.ship_killer")
require("prototypes.buildings.radar")
require("prototypes.space.asteroid-quality-enhancement")
require("prototypes.technology.tech")
require("prototypes.combat.bio_space_mine")
require("prototypes.combat.tungsten_reinforced_wall")
require("prototypes.combat.energy_discharge_capsule_launcher")
require("prototypes.combat.active_cooled_thruster")
require("prototypes.combat.sensing-radar")
require("prototypes.combat.fire_control_system")

local styles = data.raw["gui-style"].default

styles["my_camera_style"] = {
    type = "camera_style",
    horizontally_stretchable = "on",
    vertically_stretchable = "on",
}
styles["my_minimap_style"] = {
    type = "minimap_style",
    horizontally_stretchable = "on",
    vertically_stretchable = "on",
    minimal_width = 1,
    minimal_height = 1,
}

data:extend{
   {
      type="sprite",
      name="targeting-reticle",
      filename = "__Space-Warfare__/graphics/icons/gui/reticle.png",
      priority = "extra-high",
      content_size = {16, 16},
      width = 32,
      height = 32,
   },
   {
        type = "sound",
        name = "orbital-incursion",
        filename = "__base__/sound/silo-alarm.ogg"
   },
   {
        type = "sound",
        name = "blockade-incursion",
        filename = "__Space-Warfare__/sounds/blockade-warning.ogg"
   },
   {
      type="sprite",
      name="impactor-icon",
      filename = "__base__/graphics/icons/cargo-pod.png",
      priority = "high",
      content_size = {64, 64},
      width = 64,
      height = 64,
   },
}

local red_button = table.deepcopy(data.raw["gui-style"]["default"]["red_button"])
local attack_button = table.deepcopy(data.raw["gui-style"]["default"]["compact_slot_sized_button"])

attack_button.default_graphical_set = red_button.default_graphical_set
attack_button.hovered_graphical_set = red_button.hovered_graphical_set
attack_button.clicked_graphical_set = red_button.clicked_graphical_set

data.raw["gui-style"]["default"]["attack_button"] = attack_button


data.raw["gui-style"]["default"]["footer_filler"] = {
    type = "frame_style",
    height = 32,
    graphical_set = data.raw["gui-style"]["default"]["draggable_space"].graphical_set,
    use_header_filler = false,
    horizontally_stretchable = "on",
    left_margin = data.raw["gui-style"]["default"]["draggable_space"].left_margin,
    right_margin = data.raw["gui-style"]["default"]["draggable_space"].right_margin,
}

data:extend{{
    type = "trigger-target-type",
    name = "pvp-target-dummy",
}}

--SIMULATIONS
local space_warfare_menu_simulations = require("__Space-Warfare__/menu-simulations/menu-simulations")


--data.raw["utility-constants"]["default"].main_menu_simulations = {}
local main_menu_simulations = data.raw["utility-constants"]["default"].main_menu_simulations



main_menu_simulations.space_warfare_light_combat = space_warfare_menu_simulations.space_warfare_light_combat
main_menu_simulations.space_warfare_electrocution = space_warfare_menu_simulations.space_warfare_electrocution
main_menu_simulations.space_warfare_minefield = space_warfare_menu_simulations.space_warfare_minefield
main_menu_simulations.space_warfare_SKI = space_warfare_menu_simulations.space_warfare_SKI

--data.raw["utility-constants"]["default"].main_menu_simulations = {}
--local main_menu_simulations = data.raw["utility-constants"]["default"].main_menu_simulations
--main_menu_simulations.current_simulation_to_test = space_warfare_menu_simulations.space_warfare_SKI