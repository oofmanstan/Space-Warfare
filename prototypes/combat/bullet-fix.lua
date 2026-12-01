
for _, magazine in pairs(data.raw["ammo"]) do
    if magazine.ammo_category == "bullet" then
        local damage = 0
        if magazine.name == "firearm-magazine" then
            damage = 5
        elseif magazine.name == "piercing-rounds-magazine" then
            damage = 8
        elseif magazine.name == "uranium-rounds-magazine" then
            damage = 24
        end
        if damage ~= 0 then
            magazine.ammo_type = {
                action =
                {
                    type = "direct",
                    action_delivery =
                    {
                        type = "instant",
                        source_effects =
                        {
                            type = "create-explosion",
                            entity_name = "explosion-gunshot"
                        },
                        target_effects =
                        {
                            --[[
                            {
                                type = "create-entity",
                                entity_name = "explosion-hit",
                                offsets = {{0, 1}},
                                offset_deviation = {{-0.5, -0.5}, {0.5, 0.5}}
                            };]]
                            {
                                type = "activate-impact",
                                deliver_category = "bullet"
                            },
                            {
                                type = "damage",
                                damage = {amount = damage, type = "physical"}
                            },
                        }
                    }
                }
            }
        end
    end
end
--TODO: MAKE THIS WORK WITH ALL MODDED BULLETS
--[[
--local bullet_magazines = {}
for _, magazine in pairs(data.raw["ammo"]) do
    if magazine.ammo_category == "bullet" then
        local actions = magazine.ammo_type.action.type and {magazine.ammo_type.action} or magazine.ammo_type.action
        for _, act in pairs(actions) do
            if act.action_delivery then
                local deliveries = act.action_delivery.type and {act.action_delivery} or act.action_delivery
                act.trigger_target_mask = { "pvp-target-dummy" }
                for _, del in pairs(deliveries) do
                    if del.target_effects then
                        local effects = del.target_effects.type and {del.target_effects} or del.target_effects
                        del.filter_enabled = true
                        for _, eff in pairs(effects) do
                            if eff.type == "create-entity" then
                                eff.filter_enabled = true
                                eff.trigger_target_mask = { "pvp-target-dummy" }
                            end
                        end
                    end
                end
            end
        end
    end
    data.raw["ammo"][magazine.name] = magazine
end
]]
--[[
data.raw["ammo"]["uranium-rounds-magazine"].ammo_type.action = nil
data.raw["ammo"]["uranium-rounds-magazine"].ammo_type.action = nil
data.raw["ammo"]["uranium-rounds-magazine"].ammo_type.action = nil
]]