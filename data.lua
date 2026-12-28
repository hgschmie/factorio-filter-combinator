------------------------------------------------------------------------
-- data phase 1
------------------------------------------------------------------------

This, Framework = require('lib.init')()

local util = require('util')

local const = require('lib.constants')

------------------------------------------------------------------------

require('prototypes.internal-combinators')
require('prototypes.filter-combinator')
require('prototypes.custom-input')

------------------------------------------------------------------------

local item = assert(util.copy(data.raw.item['arithmetic-combinator']))
item.name = const.filter_combinator_name
item.place_result = const.filter_combinator_name
item.icon = const:png('filter-combinator-improved')
item.order = const.order

local recipe = assert(util.copy(data.raw.recipe['arithmetic-combinator']))
recipe.name = const.filter_combinator_name
assert(recipe.results and recipe.results[1])
recipe.results[1].name = const.filter_combinator_name
recipe.order = item.order

data:extend { item, recipe }

assert(data.raw['technology']['circuit-network'])
assert(data.raw['technology']['circuit-network'].effects)

table.insert(data.raw['technology']['circuit-network'].effects, { type = 'unlock-recipe', recipe = const.filter_combinator_name })

Framework.post_data_stage()
