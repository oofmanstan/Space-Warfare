--ENERGY DISCHARGE CAPSULE LAUNCHER
local energy_discharge_capsule_launcher = table.deepcopy(data.raw["electric-turret"]["tesla-turret"])
energy_discharge_capsule_launcher.name = "energy-discharge-capsule-launcher"
energy_discharge_capsule_launcher.type = "ammo-turret"
energy_discharge_capsule_launcher.subgroup = "turret"
energy_discharge_capsule_launcher.energy_source = {
    type = "electric",
    buffer_capacity = "1MJ",
    input_flow_limit = "1MW",
    drain = "0.5kW",
    usage_priority = "primary-input"
}
energy_discharge_capsule_launcher.energy_per_shot = "0kJ"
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

--PVP ENERGY DISCHARGE CAPSULE LAUNCHER
local pvp_energy_discharge_capsule_launcher = table.deepcopy(data.raw["electric-turret"]["tesla-turret"])
pvp_energy_discharge_capsule_launcher.name = "pvp-energy-discharge-capsule-launcher"
pvp_energy_discharge_capsule_launcher.type = "ammo-turret"
pvp_energy_discharge_capsule_launcher.hidden = true
pvp_energy_discharge_capsule_launcher.subgroup = "turret"
pvp_energy_discharge_capsule_launcher.surface_conditions = {{property = "gravity", max = 0}}
pvp_energy_discharge_capsule_launcher.energy_source = {
    type = "electric",
    buffer_capacity = "1MJ",
    input_flow_limit = "1MW",
    drain = "0.5kW",
    usage_priority = "primary-input"
}
pvp_energy_discharge_capsule_launcher.energy_per_shot = "0kJ"
pvp_energy_discharge_capsule_launcher.inventory_size = 1
pvp_energy_discharge_capsule_launcher.automated_ammo_count = 20
pvp_energy_discharge_capsule_launcher.prepare_with_no_ammo = true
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

data:extend{energy_discharge_capsule_launcher}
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
            {type = "item", name = "processing-unit", amount = 10},
            {type = "item", name = "supercapacitor", amount = 10},
            {type = "item", name = "superconductor", amount = 50},
            {type = "item", name = "teslagun", amount = 1},
        },
        results = {{type="item", name="energy-discharge-capsule-launcher", amount = 1}},
    }
})