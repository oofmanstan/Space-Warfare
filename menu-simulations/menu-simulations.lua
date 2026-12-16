local space_warfare_menu_simulations = {}

--special variables:
-- sim_planet = current sim surface
-- on_tick = override to do stuff on given tick when timeline_tools are included
local make_simulation = function(duration, planet, filename, script)
  return
  {
    checkboard = false,
    save = "__Space-Warfare__/menu-simulations/" .. filename,
    mods = {"Space-Warfare"},
    length = duration,
    init =
    [[
      local sim_planet = game.surfaces["]] .. planet .. [["]
      --local logo = sim_planet.find_entities_filtered{name = "factorio-logo-11tiles", limit = 1}[1]
      --logo.destructible = false
      --local center = {logo.position.x, logo.position.y+9.75}
      local center = {0,0}
      game.simulation.camera_surface_index = sim_planet.index
      game.simulation.camera_position = center
      game.simulation.camera_zoom = 1
      game.tick_paused = false
    ]]
    ..
    script
  }
end

local timeline_tools =
  [[
    local tick = 0
    local on_tick = function() end
    script.on_nth_tick(1,
      function()
        tick = tick + 1
        on_tick()
      end)
  ]]

space_warfare_menu_simulations.space_warfare_light_combat = make_simulation(60 * 28, "platform-2", "menu-simulation-space-warfare-light-combat.zip", [[]])
space_warfare_menu_simulations.space_warfare_electrocution = make_simulation(60 * 7.5, "platform-2", "menu-simulation-space-warfare-electrocution.zip",  [[]])
space_warfare_menu_simulations.space_warfare_minefield = make_simulation(60 * 16, "platform-2", "menu-simulation-space-warfare-minefield.zip", [[]])
space_warfare_menu_simulations.space_warfare_SKI = make_simulation(60 * 23, "platform-2", "menu-simulation-space-warfare-SKI.zip", [[]])

return space_warfare_menu_simulations