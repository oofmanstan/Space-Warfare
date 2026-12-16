
data:extend(
    {
        {
            name = "low-orbit-scanning",
            type = "technology",
            icon = "__aai-signal-transmission__/graphics/icons/signal-receiver.png",
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "low-orbit-scanner"
                }
            },
            prerequisites = {
                "space-platform-thruster",
            },
            unit = {
                count = 250,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                },
                time = 60
            }
        },
        {
            name = "ship-killer-tech",
            type = "technology",
            icon = "__Space-Warfare__/graphics/icons/tech/SKI_tech.png",
            icon_size = 256,
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "ship-killer-impactor"
                }
            },
            prerequisites = {
                "low-orbit-scanning",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                },
                time = 60
            }
        },
        {
            name = "bio-space-mine-tech",
            type = "technology",
            icon = "__Space-Warfare__/graphics/icons/tech/egg_mine.png",
            icon_size = 256,
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "bio-space-mine"
                },
                {
                    type  = "unlock-recipe",
                    recipe = "spore-spreading"
                }
            },
            prerequisites = {
                "bioflux",
                "agricultural-science-pack",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                    { "agricultural-science-pack",1},
                },
                time = 60
            }
        },
        {
            name = "tungsten-reinforced-wall",
            type = "technology",
            icon = "__Space-Warfare__/graphics/entity/wall/stone-wall.png",
            icon_size = 256,
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "tungsten-reinforced-wall"
                }
            },
            prerequisites = {
                "metallurgic-science-pack",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                    { "metallurgic-science-pack",1 },
                },
                time = 60
            }
        },
        {
            name = "energy-discharge-capsule-launcher",
            type = "technology",
            icon = "__Space-Warfare__/graphics/icons/tech/turret_tech.png",
            icon_size = 256,
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "energy-discharge-capsule-launcher"
                },
                {
                    type  = "unlock-recipe",
                    recipe = "energy-discharge-capsule"
                }
            },
            prerequisites = {
                "electromagnetic-science-pack",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                    { "electromagnetic-science-pack",1 },
                },
                time = 60
            }
        },
        {
            name = "active-cooled-thruster",
            type = "technology",
            icons = {

                {
                    icon = "__space-age__/graphics/technology/cryogenic-plant.png",
                    shift = {0, 50},
                    icon_size = 256,
                },
                {
                    icon = "__space-age__/graphics/technology/space-platform-thruster.png",
                    icon_size = 256,
                }
            },
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "active-cooled-thruster"
                },
                {
                    type  = "unlock-recipe",
                    recipe = "supercooled-thruster-fuel"
                },
                {
                    type  = "unlock-recipe",
                    recipe = "supercooled-thruster-oxidizer"
                }
            },
            prerequisites = {
                "quantum-processor",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                    { "cryogenic-science-pack",  1 },
                },
                time = 60
            }
        },
        {
            name = "sensing-radar",
            type = "technology",
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/entity/sensing_radar/radar-tech-icon.png",
                    icon_size = 405,
                }
            },
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "sensing-radar"
                }
            },
            prerequisites = {
                "quantum-processor",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack",   1 },
                    { "military-science-pack",   1 },
                    { "chemical-science-pack",   1 },
                    { "space-science-pack",      1 },
                    { "cryogenic-science-pack",  1 },
                },
                time = 60
            }
        },
        {
            name = "fire-control-system",
            type = "technology",
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/entity/fire_control_system/radio-station-preview-static.png",
                    icon_size = 700,
                }
            },
            effects =
            {
                {
                    type  = "unlock-recipe",
                    recipe = "fire-control-system"
                }
            },
            prerequisites = {
                "space-science-pack",
            },
            unit = {
                count = 750,
                ingredients =
                {
                    { "military-science-pack",   1 },
                    { "space-science-pack",      1 },
                },
                time = 60
            }
        },
    }
)

local hidden = true
if settings.startup["Space-Warfare-PVE"].value == true then hidden = false end
data:extend(
    {
        {
            name = "promethium-quality-enhancement",
            type = "technology",
            enabled = false,
            hidden = hidden,
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/icons/promethium-quality-reprocessing.png",
                    icon_size = 256,
                }
            },
            effects = {
                {
                    type = "unlock-recipe",
                    recipe = "metallic-promethium-quality-enhancement"
                },
                {
                    type = "unlock-recipe",
                    recipe = "carbonic-promethium-quality-enhancement"
                },
                {
                    type = "unlock-recipe",
                    recipe = "oxide-promethium-quality-enhancement"
                }
            },
            prerequisites = {"promethium-science-pack"},
            research_trigger = {
                type = "scripted",
                icon = "__space-age__/graphics/icons/starmap-shattered-planet.png",
                trigger_description = {"", { "trigger-description.promethium-quality-enhancement" }, "[space-location=shattered-planet]"  },
            },
        }
    }
)