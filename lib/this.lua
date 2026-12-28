----------------------------------------------------------------------------------------------------
--- Initialize this mod's globals
----------------------------------------------------------------------------------------------------

local const = require('lib.constants')

---@class FilterCombinatorMod
---@field other_mods table<string, string>
---@field remote_apis table<string, string>
---@field fico FilterCombinator
---@field gui FilterCombinatorGui
---@field desc_gui FilterCombinatorDescGui?
local This = {
    other_mods = {
        compaktcircuit = 'compaktcircuit',
        ['compaktcircuit-factorio21'] = 'compaktcircuit',
        ['compakt-circuits-redux'] = 'compaktcircuit',
    },
    remote_apis = {
        compaktcircuit = 'compaktcircuit',
        PickerDollies = 'picker-dollies',
    },
}

function This.boot()
    This.fico = require('scripts.filter-combinator')
    This.gui = require('scripts.gui') --[[@as FilterCombinatorGui ]]
    This.desc_gui = require('scripts.desc-gui') --[[@as FilterCombinatorDescGui ]]

    ---@cast Framework.ExportedApis +?
    if Framework.ExportedApis then
        -- use get_config(entity_id) to retrieve configuration
        Framework.ExportedApis.get_config = This.fico.getConfig
        -- use set_config(entity_id, config) to set config
        Framework.ExportedApis.set_config = This.fico.setConfig
    end
end

--------------------------------------------------------------------------------
-- Framework intializer
--------------------------------------------------------------------------------

---@return FrameworkConfig config
function This.framework_init()
    return {
        -- prefix is the internal mod prefix
        prefix = const.prefix,
        -- prefix for log messages
        log_prefix = const.log_prefix,
        -- name is a human readable name
        name = const.name,
        -- The filesystem root.
        root = const.root,
        -- Exported remote interface name
        exported_api_name = const.filter_combinator_name,
    }
end

function This:init()
    storage.fc_data = storage.fc_data or {
        fc = {},
        count = 0,
    }
end

---@return fico.Storage
function This.storage()
    return assert(storage.fc_data)
end

return This
