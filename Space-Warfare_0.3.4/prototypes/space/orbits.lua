
local planet_lib = require("__PlanetsLib__.lib.planet")
local orbits = {}
local PlanetsList = 
{
    {
        name = "nauvis",
        approachnum = 3
    },
    {
        name = "vulcanus",
        approachnum = 3
    },
    {
        name = "gleba",
        approachnum = 3
    },
    {
        name = "fulgora",
        approachnum = 3
    },
    {
        name = "aquilo",
        approachnum = 3
    },
}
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
--ORBITAL LOCATIONS 
for _, planet in pairs(PlanetsList) do
    local parent_planet = data.raw["planet"][planet.name]
    planet_radius = parent_planet.platform_surface_render_parameters.platform_backdrop.radius
    planet_position = parent_planet.platform_surface_render_parameters.platform_backdrop.position
    for num, orbit in pairs(OrbitsList) do
        local name = planet.name .. orbit.name
        local orientation = orbit.orientation + _ / 5 + 0.33
        if orientation > 1 then
            orientation = orientation - 1
        end
        orbits[planet.name .. orbit.name] = 
        {
            type = "space-location",
            name = name,
            starmap_icon = "__Space-Warfare__/graphics/icons/starmap/high-orbit.png",
            icon = "__space-age__/graphics/icons/solar-system-edge.png",
            starmap_icon_size = 512,
            auto_save_on_first_trip = false,
            --subgroup = "satellites",
            solar_power_in_space = parent_planet.solar_power_in_space,
            hidden_in_factoriopedia = true,
            redrawn_connections_exclude = false,
            magnitude = .25,
            gravity_pull = 10,
            asteroid_spawn_influence = 0.8,
            asteroid_spawn_definitions = parent_planet.asteroid_spawn_definitions,
            platform_surface_render_parameters = parent_planet.platform_surface_render_parameters,

            orbit = 
            {
            orientation = orientation,
            distance = orbit.distance*parent_planet.magnitude/(parent_planet.magnitude),
            parent = {
                type = "planet",
                name = parent_planet.name,
                },
                sprite = {
                type = "sprite",
                filename = "__Space-Warfare__/graphics/orbits/high-orbit.png",
                size = 412,
                scale = orbit.scale*parent_planet.magnitude/(parent_planet.magnitude),
                }
            }
        }
        orbits[planet.name .. orbit.name].platform_surface_render_parameters.platform_backdrop.radius = planet_radius / 2
        PlanetsLib:extend({orbits[name]})
    end
    for num = 1, planet.approachnum do
        local name = planet.name .. "-approach-" .. num
        local orientation = (1 / planet.approachnum * num) + _ / 5
        if orientation > 1 then
            orientation = orientation - 1
        end
        orbits[planet.name .. "-approach-" .. num] = 
        {
            type = "space-location",
            name = name,
            starmap_icon = "__Space-Warfare__/graphics/icons/starmap/approach.png",
            icon = "__space-age__/graphics/icons/solar-system-edge.png",
            starmap_icon_size = 512,
            auto_save_on_first_trip = false,
            --subgroup = "satellites",
            solar_power_in_space = parent_planet.solar_power_in_space,
            hidden_in_factoriopedia = true,
            redrawn_connections_exclude = false,
            magnitude = .25,
            gravity_pull = 10,
            asteroid_spawn_influence = 0.8,
            asteroid_spawn_definitions = parent_planet.asteroid_spawn_definitions,
            platform_surface_render_parameters = parent_planet.platform_surface_render_parameters,

            draw_orbit = false,
            
            orbit = 
            {
            orientation = orientation,
            distance = Approach.distance*parent_planet.magnitude/(parent_planet.magnitude),
            parent = {
                type = "planet",
                name = parent_planet.name,
                },
            }
        }
        orbits[planet.name .. "-approach-" .. num].platform_surface_render_parameters.platform_backdrop.radius = planet_radius / 4
        orbits[planet.name .. "-approach-" .. num].platform_surface_render_parameters.platform_backdrop.position = { 0 , -200}
        PlanetsLib:extend({orbits[name]})
    end
    parent_planet.platform_surface_render_parameters.platform_backdrop.radius = planet_radius
    parent_planet.platform_surface_render_parameters.platform_backdrop.position = planet_position
    data:extend{parent_planet}
end
--ORBITAL LOCATION TECHS
for _, planet in pairs(PlanetsList) do
    data:extend(
        {{
            name = planet.name .. "-high-orbit-travel",
            type = "technology",
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/icons/" .. planet.name .. ".png",
                    icon_size = 64,
                    scale = 2,
                },
                {
                    icon = "__space-age__/graphics/icons/thruster.png",
                    icon_size = 64,
                    scale = .75,
                    shift = {-64,64},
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
                {
                    icon = "__Space-Warfare__/graphics/icons/" .. planet.name .. ".png",
                    icon_size = 64,
                    scale = 1,
                },
                {
                    icon = "__space-age__/graphics/icons/thruster.png",
                    icon_size = 64,
                    scale = .5,
                    shift = {-64,64},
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
end
--ORBITAL MOVEMENT PATHS
for _, planet in pairs(PlanetsList) do
    data:extend(
    {
        {--generic
            type = "space-connection",
            name = planet.name .. "-to-high-orbit-1",
            from = planet.name,
            to = planet.name .. "-high-orbit-1",
            length = 1000,
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/icons/" .. planet.name .. ".png",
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
            name = planet.name .. "-to-high-orbit-2",
            from = planet.name,
            to = planet.name .. "-high-orbit-2",
            length = 1000,
            icons = {
                {
                    icon = "__Space-Warfare__/graphics/icons/" .. planet.name .. ".png",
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
            name = planet.name .. "-approach-1" .. "to" .. planet.name .. "-approach-2",
            from = planet.name .. "-approach-1",
            to = planet.name .. "-approach-2",
            length = 5000,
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
end


data.raw["space-connection"]["nauvis-vulcanus"].from = "nauvis-approach-2"
data.raw["space-connection"]["nauvis-vulcanus"].to = "vulcanus-approach-3"

data.raw["space-connection"]["nauvis-gleba"].from = "nauvis-approach-3"
data.raw["space-connection"]["nauvis-gleba"].to = "gleba-approach-3"

data.raw["space-connection"]["nauvis-fulgora"].from = "nauvis-approach-1"
data.raw["space-connection"]["nauvis-fulgora"].to = "fulgora-approach-3"

data.raw["space-connection"]["gleba-fulgora"].from = "fulgora-approach-1"
data.raw["space-connection"]["gleba-fulgora"].to = "gleba-approach-2"

data.raw["space-connection"]["vulcanus-gleba"].from = "gleba-approach-1"
data.raw["space-connection"]["vulcanus-gleba"].to = "vulcanus-approach-2"

data.raw["space-connection"]["gleba-aquilo"].from = "gleba-approach-2"
data.raw["space-connection"]["gleba-aquilo"].to = "aquilo-approach-3"

data.raw["space-connection"]["fulgora-aquilo"].from = "fulgora-approach-1"
data.raw["space-connection"]["fulgora-aquilo"].to = "aquilo-approach-2"

data.raw["space-connection"]["aquilo-solar-system-edge"].from = "aquilo-approach-1"
data.raw["space-connection"]["aquilo-solar-system-edge"].to = "solar-system-edge"