This, Framework = require('lib.init')()

local const = require('lib.constants')

------------------------------------------------------------------------
-- if the circuit network was already researched when the mod was
-- installed, then activate the recipe right away.
--
-- fixes installs that ran the 2.0.0 migration but skipped it because
-- of a wrong check.
------------------------------------------------------------------------

for _, force in pairs(game.forces) do
    local recipe = force.recipes[const.filter_combinator_name]
    ---@cast recipe -?
    if force.technologies['circuit-network'] and force.technologies['circuit-network'].researched then
        recipe.enabled = true
    end
end
