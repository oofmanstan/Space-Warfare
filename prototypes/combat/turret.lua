local pvp_turrets = {}
for _, turret in pairs(data.raw["ammo-turret"]) do
    if turret.attack_parameters.ammo_category == "bullet" and data.raw["item"][turret.name] then
        local new_turret = table.deepcopy(data.raw["ammo-turret"][turret.name])
        new_turret.name = "pvp-" .. turret.name
        new_turret.localised_name = turret.localised_name
        new_turret.localised_description = turret.localised_description
        new_turret.create_ghost_on_death = true
        new_turret.placeable_by = {item = turret.name, count = 1}
        table.insert(pvp_turrets, new_turret)
    elseif turret.attack_parameters.ammo_category ~= "discharge-capsule" then
        turret.ignore_target_mask = turret.ignore_target_mask or {}
        table.insert(turret.ignore_target_mask, "pvp-target-dummy")
    end
end
for _, turret in pairs(data.raw["electric-turret"]) do
    turret.ignore_target_mask = turret.ignore_target_mask or {}
    table.insert(turret.ignore_target_mask, "pvp-target-dummy")
end
for _, turret in pairs(data.raw["fluid-turret"]) do
    turret.ignore_target_mask = turret.ignore_target_mask or {}
    table.insert(turret.ignore_target_mask, "pvp-target-dummy")
end
data:extend(pvp_turrets)