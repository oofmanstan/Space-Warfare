local ship_killer_item = {
    type = "item",
    name = "ship-killer-impactor",
    weight = 1000000,
    stack_size = 1,
    subgroup = "space-related",
    icon = "__Space-Warfare__/graphics/icons/SKI_icon.png",
    send_to_orbit_mode = "manual"
}

local ship_killer_recipe = {
    type = "recipe",
    name = "ship-killer-impactor",
    energy_required = 20,
    enabled = false,
    ingredients = {
        {type = "item", name = "steel-plate", amount = 50},
        {type = "item", name = "advanced-circuit", amount = 5},
        {type = "item", name = "rocket-fuel", amount = 10},
        {type = "item", name = "radar", amount = 1}
    },
    results = {{type = "item", name = "ship-killer-impactor", amount = 1}}
}


data:extend{ship_killer_item}
data:extend{ship_killer_recipe}

--INCREASE CARGO BAY IMPACT RESISTANCE TO MAKE LOOTING MORE CONSISTIENT
data.raw["cargo-bay"]["cargo-bay"].resistances = {
    {
        type = "impact",
        decrease = 30,
    },
}