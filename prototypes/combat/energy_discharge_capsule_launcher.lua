--ENERGY DISCHARGE CAPSULE LAUNCHER
local energy_discharge_capsule_launcher = table.deepcopy(data.raw["electric-turret"]["tesla-turret"])
energy_discharge_capsule_launcher.name = "energy-discharge-capsule-launcher"
energy_discharge_capsule_launcher.type = "ammo-turret"
energy_discharge_capsule_launcher.subgroup = "turret"
--GRAPHICS STUFF

function turret_extension(inputs)
return
{
    filename = "__Space-Warfare__/graphics/entity/energy_discharge_capsule_launcher/raising_png_sheet_smol.png",
    priority = "medium",
    width = 273,
    height = 273,
    direction_count = 4,
    frame_count = inputs.frame_count or 15,
    line_length = inputs.line_length or 0,
    run_mode = inputs.run_mode or "forward",
    shift = {0, -1},
    scale = 0.622710623,
}
end

function turret_extension_mask(inputs)
return
{
    filename = "__Space-Warfare__/graphics/entity/energy_discharge_capsule_launcher/raising_mask_sheet_smol.png",
    priority = "medium",
    width = 273,
    height = 273,
    direction_count = 4,
    frame_count = inputs.frame_count or 15,
    line_length = inputs.line_length or 0,
    run_mode = inputs.run_mode or "forward",
    shift = {0, -1},
    apply_runtime_tint = true,
    scale = 0.622710623,
}
end
--[[
function turret_extension_shadow(inputs)
return
{
    filename = "__Space-Warfare__/graphics/entity/energy_discharge_capsule_launcher/raising_shadow_sheet_smol.png",
    width = 250,
    height = 124,
    direction_count = 4,
    frame_count = inputs.frame_count or 5,
    line_length = inputs.line_length or 0,
    run_mode = inputs.run_mode or "forward",
    shift = util.by_pixel(19, 2.5),
    draw_as_shadow = true,
    scale = 0.5
}
end
]]

function turret_attack(inputs)
return
{
    layers =
    {
        {
            width = 132,
            height = 130,
            frame_count = inputs.frame_count or 2,
            direction_count = 64,
            shift = util.by_pixel(0, -27.5),
            stripes =
            {
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-1.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-2.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-3.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-4.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                }
            },
            scale = 0.5
        },
        {
            flags = {"mask"},
            line_length = inputs.frame_count or 2,
            width = 58,
            height = 54,
            frame_count = inputs.frame_count or 2,
            direction_count = 64,
            shift = util.by_pixel(0, -32.5),
            apply_runtime_tint = true,
            stripes =
            {
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-mask-1.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-mask-2.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-mask-3.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-mask-4.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                }
            },
            scale = 0.5
        },
        {
            width = 250,
            height = 124,
            frame_count = inputs.frame_count or 2,
            direction_count = 64,
            shift = util.by_pixel(22, 2.5),
            draw_as_shadow = true,
            stripes =
            {
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-shadow-1.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-shadow-2.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-shadow-3.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                },
                {
                    filename = "__base__/graphics/entity/gun-turret/gun-turret-shooting-shadow-4.png",
                    width_in_frames = inputs.frame_count or 2,
                    height_in_frames = 16
                }
            },
            scale = 0.5
        }
    }
    }
end

energy_discharge_capsule_launcher.graphics_set = {
    base_visualisation = {
        animation = {
            north = {
                filename = "__Space-Warfare__/graphics/entity/energy_discharge_capsule_launcher/placeholder.png",
                width = 1,
                height = 1,
                frame_count = 1,
                direction_count = 1,
                scale = 1,
            }
        }
    }
}
energy_discharge_capsule_launcher.folded_animation =
{
    layers =
    {
        turret_extension{frame_count=1, line_length = 1},
        turret_extension_mask{frame_count=1, line_length = 1},
        --turret_extension_shadow{frame_count=1, line_length = 1}
    }
}
energy_discharge_capsule_launcher.preparing_animation =
{
    layers =
    {
        turret_extension{},
        turret_extension_mask{},
        --turret_extension_shadow{}
    }
}
energy_discharge_capsule_launcher.folding_animation =
{
    layers =
    {
        turret_extension{run_mode = "backward"},
        turret_extension_mask{run_mode = "backward"},
        --turret_extension_shadow{run_mode = "backward"}
    }
}
energy_discharge_capsule_launcher.prepared_animation = nil
energy_discharge_capsule_launcher.prepared_alternative_animation = nil
energy_discharge_capsule_launcher.starting_attack_animation = nil
energy_discharge_capsule_launcher.attacking_animation = turret_attack{}
energy_discharge_capsule_launcher.energy_glow_animation = nil
energy_discharge_capsule_launcher.resource_indicator_animation = nil
energy_discharge_capsule_launcher.ending_attack_animation = nil
energy_discharge_capsule_launcher.folding_animation = nil
energy_discharge_capsule_launcher.integration = nil
energy_discharge_capsule_launcher.special_effect = nil

energy_discharge_capsule_launcher.energy_source = {
    type = "electric",
    buffer_capacity = "1MJ",
    input_flow_limit = "1.2MW",
    drain = "50kW",
    usage_priority = "secondary-input"
}
energy_discharge_capsule_launcher.energy_per_shot =  "1MJ"
energy_discharge_capsule_launcher.inventory_size = 1
energy_discharge_capsule_launcher.automated_ammo_count = 20
energy_discharge_capsule_launcher.prepare_with_no_ammo = true
energy_discharge_capsule_launcher.surface_conditions = {{property = "gravity", max = 0}}
energy_discharge_capsule_launcher.attack_parameters = {
    type = "projectile",
    ammo_category = "discharge-capsule",
    cooldown = 120,
    projectile_creation_distance = 1.39375,
    projectile_center = {0, 0},
    range = 50,
    lead_target_for_projectile_delay = 1,
    lead_target_for_projectile_speed = 1,
    sound = {
        {
            filename = "__base__/sound/fight/electric-beam.ogg",
            volume = 0.7
        }
    }
}
data:extend{energy_discharge_capsule_launcher}

--PVP ENERGY DISCHARGE CAPSULE LAUNCHER
local pvp_energy_discharge_capsule_launcher = table.deepcopy(energy_discharge_capsule_launcher)
pvp_energy_discharge_capsule_launcher.name = "pvp-energy-discharge-capsule-launcher"
pvp_energy_discharge_capsule_launcher.placeable_by = {item = "energy-discharge-capsule-launcher", count = 1}
pvp_energy_discharge_capsule_launcher.attack_parameters = {
    type = "projectile",
    ammo_category = "discharge-capsule",
    cooldown = 120,
    projectile_creation_distance = 1.39375,
    projectile_center = {0, 0},
    range = 50,
    lead_target_for_projectile_delay = 1,
    lead_target_for_projectile_speed = 1,
    sound = {
        {
            filename = "__base__/sound/fight/electric-beam.ogg",
            volume = 0.7
        }
    }
}

data:extend{pvp_energy_discharge_capsule_launcher}

data:extend({
    {
        type = "ammo",
        name = "energy-discharge-capsule",
        icons = {
            {
                icon = "__space-age__/graphics/icons/supercapacitor.png",
                icon_size = 64
            },
            {
                icon = "__base__/graphics/icons/discharge-defense-equipment.png",
                shift = {0, -20},
                icon_size = 64
            }
        },
        ammo_category = "discharge-capsule",
        subgroup = "ammo",
        stack_size = 100,
        weight = 20000,
        ammo_type = {
            action = {
                {
                    type = "direct",
                    trigger_target_mask = { "pvp-target-dummy" },
                    action_delivery = {
                        type = "instant",
                        source_effects = nil,
                        target_effects = {
                            {
                                type = "activate-impact",
                                deliver_category = "bullet"
                            },
                            {
                                type = "damage",
                                damage = { amount = 1, type = "physical" }
                            }
                        }
                    }
                },
                {
                    type = "direct",
                    action_delivery = {
                        type = "projectile",
                        projectile = "discharge-capsule",
                        starting_speed = 2,
                        inherit_speed = true,
                        source_effects = {
                            type = "create-entity",
                            entity_name = "explosion-hit",
                            only_when_visible = true
                        }
                    }
                }
            }
        },

        --[[
        ammo_type =
        {
            action =
            {
                type = "direct",
                action_delivery =
                {
                type = "projectile",
                projectile = "discharge-capsule",
                starting_speed = 2,
                inherit_speed = true,
                source_effects =
                {
                    type = "create-entity",
                    entity_name = "explosion-hit",
                    only_when_visible = true
                }
                }
            }
        },]]
    },
    {
        type = "item",
        name = "energy-discharge-capsule-launcher",
        icon = "__space-age__/graphics/icons/tesla-turret.png",
        icon_size = 64,
        stack_size = 20,
        weight = 200000,
        subgroup = "turret",
        place_result = "energy-discharge-capsule-launcher",
    }
})

--RECIPE FOR ENERGY DISCHARGE CAPSULE AND ENERGY DISCHARGE CAPSULE LAUNCHER
data:extend({
    {
        type = "recipe",
        name = "energy-discharge-capsule",
        enabled = false,
        energy_required = 10,
        icons = {
            {
                icon = "__space-age__/graphics/icons/supercapacitor.png",
                icon_size = 64
            },
            {
                icon = "__base__/graphics/icons/discharge-defense-equipment.png",
                shift = {0, -20},
                icon_size = 64
            }
        },
        categories = {"electromagnetics", "crafting"},
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "discharge-defense-equipment", amount = 1},
            {type = "item", name = "supercapacitor", amount = 2},
        },
        results = {{type="item", name="energy-discharge-capsule", amount = 1}},
    },
    {
        type = "recipe",
        name = "energy-discharge-capsule-launcher",
        enabled = false,
        energy_required = 10,
        icon = "__space-age__/graphics/icons/tesla-turret.png",
        icon_size = 64,
        categories = {"electromagnetics", "crafting-with-fluid"},
        allow_productivity = true,
        subgroup = "turret",
        ingredients = {
            {type = "fluid",name = "electrolyte", amount = 500},
            {type = "item", name = "processing-unit", amount = 15},
            {type = "item", name = "supercapacitor", amount = 20},
            {type = "item", name = "superconductor", amount = 25},
            {type = "item", name = "accumulator", amount = 4},
        },
        results = {{type="item", name="energy-discharge-capsule-launcher", amount = 1}},
    }
})