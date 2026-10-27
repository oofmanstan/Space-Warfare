
local gun_turret = table.deepcopy(data.raw["ammo-turret"]["gun-turret"])
gun_turret.name = "pvp-gun-turret"
gun_turret.attack_parameters.range = 1000
gun_turret.create_ghost_on_death = true
gun_turret.placeable_by = {item = "gun-turret", count = 1}
data:extend({gun_turret})