---@meta
----------------------------------------------------------------------------------------------------
-- class definitions
----------------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------
-- this.lua
----------------------------------------------------------------------------------------------------

---@class factorio.Storage
---@field fc_data fico.Storage?
storage = {}

---@class fico.Storage
---@field fc FilterCombinatorData[]
---@field count integer

---@class fico.State
---@field wires string[]
---@field dc string?
---@field filters LogisticFilter[]

----------------------------------------------------------------------------------------------------
-- filter-combinator.lua
----------------------------------------------------------------------------------------------------

---@class FilterCombinatorData
---@field main LuaEntity
---@field config FilterCombinatorConfig
---@field state fico.State
---@field comb_visible boolean
---@field entities LuaEntity[]
---@field ref table<string, LuaEntity>

----------------------------------------------------------------------------------------------------
-- Remote APIs
----------------------------------------------------------------------------------------------------

---@class (partial) LuaRemote.InterfaceMap
---@field compaktcircuit CompaktCircuitRemoteInterface

---@class CompaktCircuitAddCombinatorParams
---@field name string
---@field packed_names string[]
---@field interface_name string

---@class CompaktCircuitRemoteInterface
---@field add_combinator fun(params: CompaktCircuitAddCombinatorParams)

---@class (partial) LuaRemote.InterfaceMap
---@field PickerDollies epd.RemoteInterface

---@class epd.RemoteInterface
---@field dolly_moved_entity_id fun(): defines.events
---@field add_oblong_name       fun(name: string, distance: number?): boolean
---@field remove_oblong_name    fun(name: string): boolean
---@field get_oblong_names      fun(): table<string, number>
---@field add_blacklist_name    fun(name: string): boolean
---@field remove_blacklist_name fun(name: string): boolean
---@field get_blacklist_names   fun(): table<string, boolean>

---@class epd.Event: EventData
---@field player_index uint Player index
---@field moved_entity LuaEntity The entity that was moved. See 'transporter mode' note below
---@field start_pos MapPosition The start position from which the entity was moved
---@field start_direction defines.direction The start direction of the entity (since 2.5.0)
---@field start_unit_number integer? The original unit number of the entity (since 2.5.0)

