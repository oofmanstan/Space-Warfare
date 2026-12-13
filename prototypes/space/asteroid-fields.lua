require("prototypes.combat.projectile")

local field1 = "calamity-asteroid-field"
local field2 = "catastrophe-asteroid-field"

if settings.startup["Space-Warfare-Tournament-Mode"].value == false then
    data:extend(
        {
            {
                type = "space-location",
                name = field1,
                subgroup = "planets",
                gravity_pull = 10,
                distance = 14,
                orientation = .2,
                draw_orbit = false,
                magnitude = 3.0,
                label_orientation = 0.15,
                solar_power_in_space = 400,
                starmap_icon = "__Space-Warfare__/graphics/icons/starmap/" .. field1 .. ".png",
                starmap_icon_size = 512,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
                asteroid_spawn_influence = 1,
                redrawn_connections_length_multiplier = 5,
                asteroid_spawn_definitions = {
                    {
                        type = "asteroid-chunk",
                        asteroid = "metallic-asteroid-chunk",
                        probability = .005,
                        speed = .01,
                    },
                    {
                        type = "asteroid-chunk",
                        asteroid = "carbonic-asteroid-chunk",
                        probability = .0035,
                        speed = .01,
                    },
                    {
                        type = "asteroid-chunk",
                        asteroid = "oxide-asteroid-chunk",
                        probability = .002,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-metallic-asteroid",
                        probability = .0025,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-metallic-asteroid",
                        probability = .005,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-carbonic-asteroid",
                        probability = .0015,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-carbonic-asteroid",
                        probability = .0025,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-oxide-asteroid",
                        probability = .008,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-oxide-asteroid",
                        probability = .00005,
                        speed = .01,
                    }
                }
            },
            {
                type = "space-location",
                name = field2,
                subgroup = "planets",
                gravity_pull = 10,
                distance = 22,
                orientation = .26,
                draw_orbit = false,
                magnitude = 3.0,
                label_orientation = 0.15,
                solar_power_in_space = 150,
                starmap_icon = "__Space-Warfare__/graphics/icons/starmap/" .. field2 .. ".png",
                starmap_icon_size = 512,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
                asteroid_spawn_influence = 1,
                redrawn_connections_length_multiplier = 5,
                asteroid_spawn_definitions = {
                    {
                        type = "asteroid-chunk",
                        asteroid = "metallic-asteroid-chunk",
                        probability = .02,
                        speed = .01,
                    },
                    {
                        type = "asteroid-chunk",
                        asteroid = "carbonic-asteroid-chunk",
                        probability = .0025,
                        speed = .01,
                    },
                    {
                        type = "asteroid-chunk",
                        asteroid = "oxide-asteroid-chunk",
                        probability = .004,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-metallic-asteroid",
                        probability = .0005,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-metallic-asteroid",
                        probability = .0005,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-carbonic-asteroid",
                        probability = .0025,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-carbonic-asteroid",
                        probability = .0025,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "medium-oxide-asteroid",
                        probability = .0048,
                        speed = .01,
                    },
                    {
                        type = "entity",
                        asteroid = "big-oxide-asteroid",
                        probability = .002,
                        speed = .01,
                    },
                }
            },
            {
                type = "space-connection",
                name = "nauvis-" .. field1,
                subgroup = "planet-connections",
                from = "nauvis-approach-2",
                to = field1,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",--CHANGE THIS TO A CUSTOM ICON LATER
            },
            {
                type = "space-connection",
                name = "vulcanus-" .. field1,
                subgroup = "planet-connections",
                from = "vulcanus-approach-3",
                to = field1,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
            },
            {
                type = "space-connection",
                name = "gleba-" .. field1,
                subgroup = "planet-connections",
                from = "gleba-approach-3",
                to = field1,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
            },
            {
                type = "space-connection",
                name = "nauvis-" .. field2,
                subgroup = "planet-connections",
                from = "nauvis-approach-3",
                to = field2,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
            },
            {
                type = "space-connection",
                name = "fulgora-" .. field2,
                subgroup = "planet-connections",
                from = "fulgora-approach-3",
                to = field2,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
            },
            {
                type = "space-connection",
                name = "gleba-" .. field2,
                subgroup = "planet-connections",
                from = "gleba-approach-2",
                to = field2,
                length = 50000,
                icon = "__space-age__/graphics/icons/solar-system-edge.png",
            },
            {
                name = field1 .. "-travel",
                type = "technology",
                icons = {
                    {
                        icon = "__Space-Warfare__/graphics/icons/starmap/" .. field1 .. ".png",
                        icon_size = 512,
                        scale = .25,
                    }
                },
                effects =
                {
                    {
                        type = "unlock-space-location",
                        space_location = field1,
                        use_icon_overlay_constant = true
                    }
                },
                prerequisites = {
                    "space-platform-thruster",
                },
                unit = {
                    count = 1000,
                    ingredients =
                    {
                        { "space-science-pack",      1 },
                    },
                    time = 60
                }
            },
            {
                name = field2 .. "-travel",
                type = "technology",
                icons = {
                    {
                        icon = "__Space-Warfare__/graphics/icons/starmap/" .. field2 .. ".png",
                        icon_size = 512,
                        scale = .25,
                    }
                },
                effects =
                {
                    {
                        type = "unlock-space-location",
                        space_location = field2,
                        use_icon_overlay_constant = true
                    }
                },
                prerequisites = {
                    "space-platform-thruster",
                },
                unit = {
                    count = 1000,
                    ingredients =
                    {
                        { "space-science-pack",      1 },
                    },
                    time = 60
                }
            },
        }
    )
end