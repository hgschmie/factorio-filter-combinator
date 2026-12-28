This, Framework = require('lib.init')()

local const = require('lib.constants')

------------------------------------------------------------------------
-- if the circuit network was already researched when the mod was
-- installed, then activate the recipe right away.
------------------------------------------------------------------------

for _, force in pairs(game.forces) do
    local recipe = force.recipes[const.filter_combinator_name]
    ---@cast recipe -?
    if force.technologies['circuit-network'] and force.technologies['circuit-network'].researched then
        recipe.enabled = true
    end
end
