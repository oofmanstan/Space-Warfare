
local planet_lib = require("__PlanetsLib__.lib.planet")
local orbits = {}
local approachnum = 3
local OrbitsList = 
{
    {
        name = "-high-orbit-1",
        orientation = .33,
        scale = .25,
        distance = 1.5
    },
    {
        name = "-high-orbit-2",
        orientation = .66,
        scale = .25,
        distance = 1.5
    }
    
}
local Approach =
{
    name = "-approach-",
    orientation = .2,
    scale = .35,
    distance = 3
}

--HELPER FUNCTION FOR REMOVING BIG ASTEROIDS
local function remove_big_asteroids(asteroids)
    if settings.startup["Space-Warfare-Tournament-Mode"].value == true then
        for _, asteroid in pairs(asteroids) do
            if (asteroid.type == nil or asteroid.type == "entity") and asteroid.asteroid then
                asteroid.asteroid = asteroid.asteroid:gsub("^big", "medium"):gsub("^huge", "medium")
            end
        end
    end
end

remove_big_asteroids(data.raw["space-connection"]["gleba-aquilo"].asteroid_spawn_definitions)
remove_big_asteroids(data.raw["space-connection"]["fulgora-aquilo"].asteroid_spawn_definitions)

--ORBITAL LOCATIONS
local iterations = 0
for key, planet in pairs(data.raw["planet"]) do

    if mods["Redrawn-Space-Connections"] then
        for name, connection in pairs(data.raw["space-connection"]) do
            if connection.from == planet.name or connection.to == planet.name then
                if planet.hidden ~= true and planet.platform_surface_render_parameters then
                    data.raw["space-connection"][name] = nil
                end
            end
        end
    end
    if planet.hidden ~= true and planet.platform_surface_render_parameters ~= nil then
        if iterations == 5 then iterations = 0
        else iterations = iterations + 1 end
        planet_radius = planet.platform_surface_render_parameters.platform_backdrop.radius
        planet_position = planet.platform_surface_render_parameters.platform_backdrop.position
        if planet.icon_size then
            planet_icon_scale = planet.icon_size / 64
        else 
            planet_icon_scale = 1
        end

        --GET PLANET ICON IF IT IS AS AN ICON OR ICONS[1]
        local planet_icon_small
        if planet.icon then
            planet_icon_small = {
                icon = planet.icon,
                icon_size = 64 * planet_icon_scale,
                scale = .5,
            }
        else
            planet_icon_small = {
                icon = planet.icons[1].icon,
                icon_size = 64 * planet_icon_scale,
                scale = .5,
                tint = planet.icons[1].tint,
            }
        end
        local planet_icon_high_orbit
        if planet.icon then
            planet_icon_high_orbit = {
                icon = planet.icon,
                icon_size = 64 * planet_icon_scale,
                scale = 2,
                shift = {0,8},
            }
        else
            planet_icon_high_orbit = {
                icon = planet.icons[1].icon,
                icon_size = 64 * planet_icon_scale,
                scale = 2,
                shift = {0,8},
                tint = planet.icons[1].tint,
            }
        end
        local planet_icon_approach
        if planet.icon then
            planet_icon_approach = {
                icon = planet.icon,
                icon_size = 64 * planet_icon_scale,
                scale = 1,
            }
        else
            planet_icon_approach = {
                icon = planet.icons[1].icon,
                icon_size = 64 * planet_icon_scale,
                scale = 1,
                tint = planet.icons[1].tint,
            }
        end

        local asteroids = planet.asteroid_spawn_definitions
        for num, orbit in pairs(OrbitsList) do
            local name = planet.name .. orbit.name
            local letter = string.upper(planet.name:sub(1, 1))
            local orientation = orbit.orientation + iterations / 5 + 0.33
            if orientation > 1 then
                orientation = orientation - 1
            end
            remove_big_asteroids(asteroids)
            orbits[planet.name .. orbit.name] = 
            {
                type = "space-location",
                name = name,
                localised_name = {"", letter, "-O-", tostring(num)},
                starmap_icon = "__Space-Warfare__/graphics/icons/starmap/high-orbit.png",
                --icon = "__space-age__/graphics/icons/solar-system-edge.png",
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_O.png",
                        shift = {-18,-16},
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_" .. tostring(num) .. ".png",
                        shift = {18,-16},
                    },
                    planet_icon_small,
                },
                starmap_icon_size = 512,
                auto_save_on_first_trip = false,
                --subgroup = "satellites",
                solar_power_in_space = planet.solar_power_in_space,
                hidden_in_factoriopedia = true,
                magnitude = .25,
                gravity_pull = 10,
                asteroid_spawn_influence = 0.8,
                asteroid_spawn_definitions = asteroids,
                platform_surface_render_parameters = planet.platform_surface_render_parameters,
                redrawn_connections_exclude = true,
                enabled = false,
                orbit = 
                {
                orientation = orientation,
                distance = orbit.distance,
                parent = {
                    type = "planet",
                    name = planet.name,
                    },
                    sprite = {
                    type = "sprite",
                    filename = "__Space-Warfare__/graphics/orbits/high-orbit.png",
                    size = 412,
                    scale = orbit.scale,
                    }
                }
            }
            orbits[planet.name .. orbit.name].platform_surface_render_parameters.platform_backdrop.radius = planet_radius / 2
            PlanetsLib:extend({orbits[name]})
        end
        for num = 1, approachnum do
            local name = planet.name .. "-approach-" .. num
            local letter = string.upper(planet.name:sub(1, 1))
            local orientation = (1 / approachnum * num) + iterations / 5
            if orientation > 1 then
                orientation = orientation - 1
            end
            orbits[planet.name .. "-approach-" .. num] = 
            {
                type = "space-location",
                name = name,
                localised_name = {"", letter, "-A-", tostring(num)},
                starmap_icon = "__Space-Warfare__/graphics/icons/starmap/approach.png",
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_A.png",
                        shift = {-18,-16},
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_" .. tostring(num) .. ".png",
                        shift = {18,-16},
                    },
                    planet_icon_small,
                },
                starmap_icon_size = 512,
                auto_save_on_first_trip = false,
                --subgroup = "satellites",
                solar_power_in_space = planet.solar_power_in_space,
                hidden_in_factoriopedia = true,
                redrawn_connections_exclude = false,
                magnitude = .25,
                gravity_pull = 10,
                asteroid_spawn_influence = 0.8,
                asteroid_spawn_definitions = asteroids,
                platform_surface_render_parameters = planet.platform_surface_render_parameters,
                enabled = false,
                draw_orbit = false,
                orbit = 
                {
                orientation = orientation,
                distance = Approach.distance,
                parent = {
                    type = "planet",
                    name = planet.name,
                    },
                }
            }
            orbits[planet.name .. "-approach-" .. num].platform_surface_render_parameters.platform_backdrop.radius = planet_radius / 4
            orbits[planet.name .. "-approach-" .. num].platform_surface_render_parameters.platform_backdrop.position = { 0 , -200}
            PlanetsLib:extend({orbits[name]})
        end
        planet.platform_surface_render_parameters.platform_backdrop.radius = planet_radius
        planet.platform_surface_render_parameters.platform_backdrop.position = planet_position
        
        --ORBITAL LOCATION TECHS
        local planet_icon_paths
        if planet.icon then
            planet_icon_paths = {
                icon = planet.icon,
                icon_size = 64,
                icon_mipmaps = 4,
            }
        else
            planet_icon_paths = {
                icon = planet.icons[1].icon,
                icon_size = 64,
                icon_mipmaps = 4,
                tint = planet.icons[1].tint,
            }
        end

        data:extend(
            {{
                name = planet.name .. "-high-orbit-travel",
                type = "technology",
                icons = {
                    planet_icon_high_orbit,
                    {
                        icon = "__space-age__/graphics/icons/thruster.png",
                        icon_size = 64,
                        scale = .75 * planet_icon_scale,
                        shift = {-64 * planet_icon_scale,64 * planet_icon_scale},
                    }
                },
                essential = is_essential,
                effects =
                {
                    {
                        type = "unlock-space-location",
                        space_location = planet.name .. "-high-orbit-1",
                        use_icon_overlay_constant = true
                    },
                    {
                        type = "unlock-space-location",
                        space_location = planet.name .. "-high-orbit-2",
                        use_icon_overlay_constant = true
                    }
                },
                prerequisites = {
                    "space-platform-thruster",
                },
                unit = {
                    count = 100,
                    ingredients =
                    {
                        { "space-science-pack",      1 },
                    },
                    time = 30
                }
            },
            {
                name = planet.name .. "-approach-travel",
                type = "technology",
                icons = {
                    planet_icon_approach,
                    {
                        icon = "__space-age__/graphics/icons/thruster.png",
                        icon_size = 64,
                        scale = .5 * planet_icon_scale,
                        shift = {-64 * planet_icon_scale,64 * planet_icon_scale},
                    }
                },

                essential = is_essential,

                effects ={
                    {
                        type = "unlock-space-location",
                        space_location = planet.name .. "-approach-" .. 1,
                        use_icon_overlay_constant = true
                    },
                    {
                        type = "unlock-space-location",
                        space_location = planet.name .. "-approach-" .. 2,
                        use_icon_overlay_constant = true
                    },
                    {
                        type = "unlock-space-location",
                        space_location = planet.name .. "-approach-" .. 3,
                        use_icon_overlay_constant = true
                    }
                },
                prerequisites = {
                    "space-platform-thruster",
                },
                unit = {
                    count = 200,
                    ingredients =
                    {
                        { "space-science-pack",      1 },
                    },
                    time = 30
                }
            }}
        )
        --ORBITAL MOVEMENT PATHS
        data:extend(
        {
            {--generic
                type = "space-connection",
                name = planet.name .. "-to-high-orbit-1",
                from = planet.name,
                to = planet.name .. "-high-orbit-1",
                length = 1000,
                redrawn_connections_keep = true,
                icons = {
                    planet_icon_paths,
                    {
                        icon = "__base__/graphics/icons/signal/signal_1.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-to-high-orbit-2",
                from = planet.name,
                to = planet.name .. "-high-orbit-2",
                length = 1000,
                redrawn_connections_keep = true,
                icons = {
                    planet_icon_paths,
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-approach-1" .. "to" .. planet.name .. "-approach-2",
                from = planet.name .. "-approach-1",
                to = planet.name .. "-approach-2",
                length = 5000,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_1.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-approach-2" .. "to" .. planet.name .. "-approach-3",
                from = planet.name .. "-approach-2",
                to = planet.name .. "-approach-3",
                length = 5000,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_3.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-approach-3" .. "to" .. planet.name .. "-approach-1",
                from = planet.name .. "-approach-3",
                to = planet.name .. "-approach-1",
                length = 5000,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_3.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_1.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-high-orbit-1-to" .. planet.name .. "-approach-2",
                from = planet.name .. "-high-orbit-1",
                to = planet.name .. "-approach-2",
                length = 3000,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_1.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-high-orbit-2-to" .. planet.name .. "-approach-3",
                from = planet.name .. "-high-orbit-2",
                to = planet.name .. "-approach-3",
                length = 3000,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_3.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },
            {
                type = "space-connection",
                name = planet.name .. "-high-orbit-1-to" .. planet.name .. "-high-orbit-2",
                from = planet.name .. "-high-orbit-1",
                to = planet.name .. "-high-orbit-2",
                length = 1500,
                redrawn_connections_keep = true,
                icons = {
                    {
                        icon = "__base__/graphics/icons/signal/signal_1.png",
                        icon_size = 64,
                        icon_mipmaps = 4
                    },
                    {
                        icon = "__base__/graphics/icons/signal/signal_2.png",
                        icon_size = 64,
                        icon_mipmaps = 4,
                        shift = {8, -8},
                        scale = 0.25
                    },
                }
            },

        })
        
        if iterations == 3 then
            planet.label_orientation = 0.1
        elseif iterations == 4 then
            planet.label_orientation = 0.33
        else
            planet.label_orientation = 0.25
        end
    end
    planet.redrawn_connections_exclude = true
    data:extend{planet}
end

if not mods["Redrawn-Space-Connections"] then
    if data.raw["space-connection"]["nauvis-vulcanus"] then
        data.raw["space-connection"]["nauvis-vulcanus"].from = "nauvis-approach-2"
        data.raw["space-connection"]["nauvis-vulcanus"].to = "vulcanus-approach-3"
    end

    if data.raw["space-connection"]["nauvis-gleba"] then
        data.raw["space-connection"]["nauvis-gleba"].from = "nauvis-approach-3"
        data.raw["space-connection"]["nauvis-gleba"].to = "gleba-approach-3"
    end

    if data.raw["space-connection"]["nauvis-fulgora"] then
        data.raw["space-connection"]["nauvis-fulgora"].from = "nauvis-approach-1"
        data.raw["space-connection"]["nauvis-fulgora"].to = "fulgora-approach-3"
    end

    if data.raw["space-connection"]["gleba-fulgora"] then
        data.raw["space-connection"]["gleba-fulgora"].from = "fulgora-approach-1"
        data.raw["space-connection"]["gleba-fulgora"].to = "gleba-approach-2"
    end

    if data.raw["space-connection"]["vulcanus-gleba"] then
        data.raw["space-connection"]["vulcanus-gleba"].from = "gleba-approach-1"
        data.raw["space-connection"]["vulcanus-gleba"].to = "vulcanus-approach-2"
    end

    if data.raw["space-connection"]["gleba-aquilo"] then
        data.raw["space-connection"]["gleba-aquilo"].from = "gleba-approach-2"
        data.raw["space-connection"]["gleba-aquilo"].to = "aquilo-approach-3"
    end

    if data.raw["space-connection"]["fulgora-aquilo"] then
        data.raw["space-connection"]["fulgora-aquilo"].from = "fulgora-approach-1"
        data.raw["space-connection"]["fulgora-aquilo"].to = "aquilo-approach-2"
    end

    if data.raw["space-connection"]["aquilo-solar-system-edge"] then
        data.raw["space-connection"]["aquilo-solar-system-edge"].from = "aquilo-approach-1"
        data.raw["space-connection"]["aquilo-solar-system-edge"].to = "solar-system-edge"
    end
end