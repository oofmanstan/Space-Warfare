local sounds = require("__base__.prototypes.entity.sounds")

data:extend(
    {
    {
        type = "projectile",
        name = "fake_bullet",
        flags = {"not-on-map"},
        hidden = true,
        collision_box = {{-0.1, -0.25}, {0.1, 0.25}},
        collision_mask = {layers={}, not_colliding_with_itself=true},
        hit_collision_mask = {
        layers = {
            object = true,
            player = true,
            trigger_target = true,
            train = true
        }},
        acceleration = 0,
        hit_at_collision_position = true,
        force_condition = "not-same",
        action = 
        {
          type = "direct",
          action_delivery =
          {
              type = "instant",
              target_effects =
              {
              {
                  type = "activate-impact",
                  deliver_category = "bullet"
              },
              {
                  type = "damage",
                  damage = {amount = 0, type = "physical"}
              },
              {
                  type = "create-entity",
                  entity_name = "small-explosion-hit"
              },
              {
                  type = "create-sticker",
                  sticker = "shotgun-impact-sticker"
              }
              }
          }
        },
        animation =
        {
          filename = "__base__/graphics/entity/bullet/bullet.png",
          draw_as_glow = true,
          width = 3,
          height = 50,
          priority = "high"
        }
    },
    }
)

data:extend({
    {
        type = "projectile",
        name = "real_bullet",
        flags = {"not-on-map"},
        direction_only = true,
        hidden = true,
        collision_box = {{-0.1, -0.25}, {0.1, 0.25}},
        collision_mask = {layers={object=true,}, not_colliding_with_itself=true},
        protected_from_tile_building = false,
        acceleration = 0,
        hit_at_collision_position = true,
        action =
        {
            type = "direct",
            action_delivery =
            {
                type = "instant",
                target_effects =
                {
                    {
                        type = "activate-impact",
                        deliver_category = "bullet"
                    },
                    {
                        type = "damage",
                        damage = {amount = 0, type = "physical"}
                    },
                    {
                        type = "create-entity",
                        entity_name = "small-explosion-hit"
                    },
                    {
                        type = "create-sticker",
                        sticker = "shotgun-impact-sticker"
                    }
                }
            }
        },
        animation =
        {
            filename = "__base__/graphics/entity/bullet/bullet.png",
            draw_as_glow = true,
            width = 3,
            height = 50,
            priority = "high"
        }
    },
})

--SHOCKWAVES FOR SKI
local new_atomic_bomb_ground_zero_projectile = table.deepcopy(data.raw["projectile"]["atomic-bomb-ground-zero-projectile"])
new_atomic_bomb_ground_zero_projectile.action[1].action_delivery.target_effects.damage = {amount = 10, type = "impact"}
new_atomic_bomb_ground_zero_projectile.name = "new-atomic-bomb-ground-zero-projectile"
data:extend{new_atomic_bomb_ground_zero_projectile}
local new_atomic_bomb_wave = table.deepcopy(data.raw["projectile"]["atomic-bomb-wave"])
new_atomic_bomb_wave.action[1].action_delivery.target_effects.damage = {amount = 65, type = "impact"}
new_atomic_bomb_wave.name = "new-atomic-bomb-wave"
data:extend{new_atomic_bomb_wave}

local ship_killer = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
ship_killer.name = "ship_killer"
ship_killer.animation = {
    filename = "__base__/graphics/entity/cargo-pod/pod-static-detached.png",
    width = 78,
    height = 172,
    priority = "high"
}
--[[
table.insert(ship_killer.action[1].action_delivery.target_effects,{
    type = "script",
    effect_id = "planet_flash"
})]]

ship_killer.action =
    {
      type = "direct",
      action_delivery =
      {
        type = "instant",
        target_effects =
        {
            {
            type = "script",
            effect_id = "planet_flash"
            },
          { -- Destroy cliffs before changing tiles (so the cliff achievement works)
            type = "destroy-cliffs",
            radius = 9,
            explosion_at_trigger = "explosion"
          },
          -- Explosion entities for other surface-specific effects are added here
          {
            type = "create-entity",
            check_buildability = true,
            -- This entity can have surface conditions
            entity_name = "nuke-effects-nauvis"
          },
          {
            type = "create-entity",
            entity_name = "nuke-explosion"
          },
          {
            type = "camera-effect",
            duration = 60,
            ease_in_duration = 5,
            ease_out_duration = 60,
            delay = 0,
            strength = 6,
            full_strength_max_distance = 200,
            max_distance = 800
          },
          {
            type = "play-sound",
            sound = sounds.nuclear_explosion(0.9),
            play_on_target_position = false,
            max_distance = 1000,
          },
          {
            type = "play-sound",
            sound = sounds.nuclear_explosion_aftershock(0.4),
            play_on_target_position = false,
            max_distance = 1000,
          },
          --[[
          {
            type = "damage",
            damage = {amount = 6500, type = "impact"}
          },
          ]]
          {
            type = "invoke-tile-trigger",
            repeat_count = 1
          },
          {
            type = "destroy-decoratives",
            include_soft_decoratives = true, -- soft decoratives are decoratives with grows_through_rail_path = true
            include_decals = true,
            invoke_decorative_trigger = true,
            decoratives_with_trigger_only = false, -- if true, destroys only decoratives that have trigger_effect set
            radius = 14 -- large radius for demostrative purposes
          },
          {
            type = "create-decorative",
            decorative = "nuclear-ground-patch",
            spawn_min_radius = 11.5,
            spawn_max_radius = 12.5,
            spawn_min = 30,
            spawn_max = 40,
            apply_projection = true,
            spread_evenly = true
          },
          --THE DAMAGE ONE
          {
            type = "nested-result",
            action =
            {
              type = "area",
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 1000,
              radius = 7,
              action_delivery =
              {
                type = "projectile",
                projectile = "new-atomic-bomb-ground-zero-projectile",
                starting_speed = 0.6 * 0.8,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          --THE DAMAGE ONE
          {
            type = "nested-result",
            action =
            {
              type = "area",
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 1000,
              radius = 35,
              action_delivery =
              {
                type = "projectile",
                projectile = "new-atomic-bomb-wave",
                starting_speed = 0.5 * 0.7,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          {
            type = "nested-result",
            action =
            {
              type = "area",
              show_in_tooltip = false,
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 1000,
              radius = 26,
              action_delivery =
              {
                type = "projectile",
                projectile = "atomic-bomb-wave-spawns-cluster-nuke-explosion",
                starting_speed = 0.5 * 0.7,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          {
            type = "nested-result",
            action =
            {
              type = "area",
              show_in_tooltip = false,
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 700,
              radius = 4,
              action_delivery =
              {
                type = "projectile",
                projectile = "atomic-bomb-wave-spawns-fire-smoke-explosion",
                starting_speed = 0.5 * 0.65,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          {
            type = "nested-result",
            action =
            {
              type = "area",
              show_in_tooltip = false,
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 1000,
              radius = 8,
              action_delivery =
              {
                type = "projectile",
                projectile = "atomic-bomb-wave-spawns-nuke-shockwave-explosion",
                starting_speed = 0.5 * 0.65,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          {
            type = "nested-result",
            action =
            {
              type = "area",
              show_in_tooltip = false,
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 300,
              radius = 26,
              action_delivery =
              {
                type = "projectile",
                projectile = "atomic-bomb-wave-spawns-nuclear-smoke",
                starting_speed = 0.5 * 0.65,
                starting_speed_deviation = nuke_shockwave_starting_speed_deviation
              }
            }
          },
          {
            type = "nested-result",
            action =
            {
              type = "area",
              show_in_tooltip = false,
              target_entities = false,
              trigger_from_target = true,
              repeat_count = 10,
              radius = 8,
              action_delivery =
              {
                type = "instant",
                target_effects =
                {
                  {
                    type = "create-entity",
                    entity_name = "nuclear-smouldering-smoke-source",
                    tile_collision_mask = {layers={water_tile=true}}
                  }
                }
              }
            }
          }
        }
      }
    },

data:extend{ship_killer}

data:extend{{
  type = "projectile",
  action =
    {
      type = "direct",
      action_delivery =
      {
        type = "instant",
        target_effects =
        {
          {
            type = "camera-effect",
            duration = 60,
            ease_in_duration = 5,
            ease_out_duration = 60,
            delay = 0,
            strength = 6,
            full_strength_max_distance = 200,
            max_distance = 800
          },
        }
      }
    },
  name = "atomic-flash",
  flags = {"not-on-map"},
  hidden = true,
  acceleration = 10
}}

--BEAM THAT DEALS 175 DAMAGE
local electric_beam_discharge = table.deepcopy(data.raw["beam"]["electric-beam-no-sound"])
electric_beam_discharge.name = "electric-beam-discharge"
electric_beam_discharge.action.action_delivery.target_effects[1].damage.amount = 175
data:extend{electric_beam_discharge}

--DISCHARGE CAPSULE AND AMMO CATEGORY
data:extend({
  {
    type = "ammo-category",
    name = "discharge-capsule",
    icon = "__base__/graphics/icons/ammo-category/rocket.png",
    subgroup = "ammo-category",
  },
  {
    type = "collision-layer",
    name = "space_enemy"
  },
  {
    type = "projectile",
    name = "discharge-capsule",
    acceleration = 0.01,

    direction_only = true,
    hit_at_collision_position = true,

    flags = {"not-on-map"},
    hidden = true,
    collision_box = {{-0.1, -0.25}, {0.1, 0.25}},
    collision_mask = {
      layers = {
        object = true
      },
      not_colliding_with_itself=true
    },
    hit_collision_mask = {
    layers = {
        object = true,
        player = true,
        trigger_target = true,
        train = true,
        space_enemy = true
    }},
    hit_at_collision_position = true,
    force_condition = "not-same",
    action =
    {
      {
        type = "area",
        radius = 8,
        trigger_from_target = true,
        action_delivery =
        {
          {
            type = "instant",
            target_effects =
            {
              {
                type = "create-sticker",
                sticker = "stun-sticker"
              },
              {
                type = "push-back",
                distance = 4
              }
            }
          },
          {
            type = "beam",
            beam = "electric-beam-discharge",
            max_length = 16,
            duration = 15,
            source_offset = {0, 0},
            destroy_with_source_or_target = false,
            add_to_shooter = false,
          }
        }
      }
    },
    animation =
    {
      filename = "__Space-Warfare__/graphics/entity/discharge_capsule.png",
      draw_as_glow = false,
      size = 32,
      priority = "high"
    },
    shadow = nil,
    smoke = nil,
  },
  {
    type = "projectile",
    name = "attack-discharge-capsule",
    acceleration = 0.01,
    direction_only = true,
    flags = {"not-on-map"},
    hidden = true,
    collision_box = {{-0.1, -0.25}, {0.1, 0.25}},
    collision_mask = {layers={object=true}, not_colliding_with_itself=true},
    hit_collision_mask = {
    layers = {
        object = true,
        player = true,
        trigger_target = true,
        train = true
    }},
    force_condition = "not-same",
    hit_at_collision_position = true,
    action =
    {
      {
        type = "area",
        radius = 8,
        trigger_from_target = true,
        action_delivery =
        {
          {
            type = "instant",
            target_effects =
            {
              {
                type = "create-sticker",
                sticker = "stun-sticker"
              },
              {
                type = "push-back",
                distance = 4
              }
            }
          },
          {
            type = "beam",
            beam = "electric-beam-discharge",
            max_length = 16,
            duration = 15,
            source_offset = {0, 0},
            destroy_with_source_or_target = false,
            add_to_shooter = false,
          }
        }
      }
    },
    animation =
    {
      filename = "__Space-Warfare__/graphics/entity/discharge_capsule.png",
      draw_as_glow = false,
      size = 32,
      priority = "high"
    },
    shadow = nil,
    smoke = nil,
  }
})