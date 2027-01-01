------------------------------------------------------------------------
-- Filter combinator GUI
------------------------------------------------------------------------
---@cast script +?
assert(script)

local Event = require('stdlib.event.event')
local Player = require('stdlib.event.player')
local table = require('stdlib.utils.table')

local Matchers = require('framework.matchers')
local tools = require('framework.tools')
local signal_converter = require('framework.signal_converter')

local const = require('lib.constants')

---@class FilterCombinatorGui
local Gui = {
    NAME = 'combinator-gui',
}

----------------------------------------------------------------------------------------------------
-- UI definition
----------------------------------------------------------------------------------------------------

--- Provides all the events used by the GUI and their mappings to functions. This must be outside the
--- GUI definition as it can not be serialized into storage.
---@return framework.gui_manager.event_definition
local function get_gui_event_definition()
    return {
        events = {
            onWindowClosed = Gui.onWindowClosed,
            onEditDescription = Gui.onEditDescription,
            onSwitchEnabled = Gui.onSwitchEnabled,
            onSwitchExclusive = Gui.onSwitchExclusive,
            onSwitchGreenWire = Gui.onSwitchGreenWire,
            onSwitchRedWire = Gui.onSwitchRedWire,
            onToggleWireMode = Gui.onToggleWireMode,
            onSelectSignal = Gui.onSelectSignal,
        },
        callback = Gui.guiUpdater,
        custominput_events = {
            [defines.events.on_gui_closed] = {
                [const.custom_input_confirm_gui] = Gui.onWindowClosed,
                [const.custom_input_toggle_menu] = Gui.onWindowClosed,
                -- Synthetic event used while transferring player.opened to the description GUI.
                [const.custom_input_ignore_close] = function() end,
            },
        },
    }
end

--- Returns the definition of the GUI. All events must be mapped onto constants from the gui_events array.
---@param gui framework.gui
---@return framework.gui.element_definition ui
function Gui.getUi(gui)
    local gui_events = gui.gui_events

    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    assert(fc_entity)

    local description = fc_entity.main.combinator_description
    local has_description = description ~= ''

    return {
        type = 'frame',
        name = 'gui_root',
        direction = 'vertical',
        handler = { [defines.events.on_gui_closed] = gui_events.onWindowClosed },
        elem_mods = { auto_center = true },
        children = {
            { -- Title Bar
                type = 'flow',
                style = 'frame_header_flow',
                drag_target = 'gui_root',
                children = {
                    {
                        type = 'label',
                        style = 'frame_title',
                        caption = { 'entity-name.' .. const.filter_combinator_name },
                        drag_target = 'gui_root',
                        ignored_by_interaction = true,
                    },
                    {
                        type = 'empty-widget',
                        style = 'framework_titlebar_drag_handle',
                        ignored_by_interaction = true,
                    },
                    {
                        type = 'sprite-button',
                        style = 'frame_action_button',
                        sprite = 'utility/close',
                        hovered_sprite = 'utility/close_black',
                        clicked_sprite = 'utility/close_black',
                        mouse_button_filter = { 'left' },
                        tooltip = { 'gui.close-instruction' },
                        handler = { [defines.events.on_gui_click] = gui_events.onWindowClosed },
                    },
                },
            }, -- Title Bar End
            { -- Body
                type = 'frame',
                style = 'entity_frame',
                children = {
                    {
                        type = 'flow',
                        style = 'two_module_spacing_vertical_flow',
                        direction = 'vertical',
                        children = {
                            {
                                type = 'frame',
                                direction = 'horizontal',
                                style = 'framework_subheader_frame',
                                children = {
                                    {
                                        type = 'label',
                                        style = 'subheader_caption_label',
                                        caption = { '', { 'gui-arithmetic.input' }, { 'colon' } },
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'connections_input',
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'combinator_input_red',
                                        visible = false,
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'combinator_input_green',
                                        visible = false,
                                    },
                                    {
                                        type = 'empty-widget',
                                        style_mods = { horizontally_stretchable = true },
                                    },
                                    {
                                        type = 'label',
                                        style = 'subheader_caption_label',
                                        caption = { '', { 'gui-arithmetic.output' }, { 'colon' } },
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'connections_output',
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'combinator_output_red',
                                        visible = false,
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'combinator_output_green',
                                        visible = false,
                                    },
                                },
                            },
                            {
                                type = 'flow',
                                style = 'framework_indicator_flow',
                                children = {
                                    {
                                        type = 'sprite',
                                        name = 'status-lamp',
                                        style = 'framework_indicator',
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        name = 'status-label',
                                    },
                                    {
                                        type = 'empty-widget',
                                        style_mods = { horizontally_stretchable = true },
                                    },
                                    {
                                        type = 'label',
                                        style = 'label',
                                        caption = { const:locale('id'), fc_entity.main.unit_number },
                                    },
                                },
                            },
                            {
                                type = 'frame',
                                style = 'deep_frame_in_shallow_frame',
                                name = 'preview_frame',
                                children = {
                                    {
                                        type = 'entity-preview',
                                        name = 'preview',
                                        style = 'wide_entity_button',
                                        elem_mods = { entity = fc_entity.main },
                                    },
                                },
                            },
                            {
                                type = 'label',
                                style = 'semibold_label',
                                caption = { 'gui-constant.output' },
                            },
                            {
                                type = 'switch',
                                name = 'on-off',
                                right_label_caption = { 'gui-constant.on' },
                                left_label_caption = { 'gui-constant.off' },
                                handler = { [defines.events.on_gui_switch_state_changed] = gui_events.onSwitchEnabled },
                            },
                            {
                                type = 'label',
                                style = 'semibold_label',
                                caption = { const:locale('mode-heading') },
                            },
                            {
                                type = 'switch',
                                name = 'incl-excl',
                                right_label_caption = { const:locale('mode-exclude') },
                                right_label_tooltip = { const:locale('mode-exclude-tooltip') },
                                left_label_caption = { const:locale('mode-include') },
                                left_label_tooltip = { const:locale('mode-include-tooltip') },
                                handler = { [defines.events.on_gui_switch_state_changed] = gui_events.onSwitchExclusive },
                            },
                            {
                                type = 'line',
                            },
                            {
                                type = 'checkbox',
                                caption = { const:locale('mode-wire') },
                                name = 'mode-wire',
                                handler = { [defines.events.on_gui_checked_state_changed] = gui_events.onToggleWireMode },
                                state = false,
                            },
                            {
                                type = 'flow',
                                direction = 'horizontal',
                                name = 'wire-select',
                                children = {
                                    {
                                        type = 'radiobutton',
                                        caption = { 'item-name.red-wire' },
                                        name = 'red-wire-indicator',
                                        handler = { [defines.events.on_gui_checked_state_changed] = gui_events.onSwitchRedWire },
                                        state = false,
                                    },
                                    {
                                        type = 'radiobutton',
                                        caption = { 'item-name.green-wire' },
                                        name = 'green-wire-indicator',
                                        handler = { [defines.events.on_gui_checked_state_changed] = gui_events.onSwitchGreenWire },
                                        state = false,
                                    },
                                },
                            },
                            {
                                type = 'label',
                                name = 'item-grid-label',
                                style = 'semibold_label',
                                caption = { const:locale('signals-heading') },
                            },
                            {
                                type = 'scroll-pane',
                                name = 'item-grid',
                                style = 'logistic_sections_scroll_pane',
                                direction = 'vertical',
                                vertical_scroll_policy = 'auto-and-reserve-space',
                                horizontal_scroll_policy = 'never',
                                children = {
                                    {
                                        type = 'table',
                                        style = 'slot_table',
                                        name = 'signals',
                                        column_count = 10,
                                    },
                                },
                            },
                            {
                                type = 'line',
                            },
                            {
                                type = 'table',
                                column_count = 2,
                                vertical_centering = false,
                                style_mods = {
                                    horizontal_spacing = 24,
                                },
                                children = {
                                    {
                                        type = 'label',
                                        style = 'semibold_label',
                                        caption = { 'description.input-signals' },
                                    },
                                    {
                                        type = 'label',
                                        style = 'semibold_label',
                                        caption = { 'description.output-signals' },
                                    },
                                    {
                                        type = 'scroll-pane',
                                        style = 'deep_slots_scroll_pane',
                                        direction = 'vertical',
                                        name = 'input-view-pane',
                                        visible = true,
                                        vertical_scroll_policy = 'auto-and-reserve-space',
                                        horizontal_scroll_policy = 'never',
                                        style_mods = {
                                            width = 400,
                                        },
                                        children = {
                                            {
                                                type = 'table',
                                                style = 'filter_slot_table',
                                                name = 'input-signal-view',
                                                column_count = 10,
                                                style_mods = {
                                                    vertical_spacing = 4,
                                                },
                                            },
                                        },
                                    },
                                    {
                                        type = 'scroll-pane',
                                        style = 'deep_slots_scroll_pane',
                                        direction = 'vertical',
                                        name = 'output-view-pane',
                                        visible = true,
                                        vertical_scroll_policy = 'auto-and-reserve-space',
                                        horizontal_scroll_policy = 'never',
                                        style_mods = {
                                            width = 400,
                                        },
                                        children = {
                                            {
                                                type = 'table',
                                                style = 'filter_slot_table',
                                                name = 'output-signal-view',
                                                column_count = 10,
                                                style_mods = {
                                                    vertical_spacing = 4,
                                                },
                                            },
                                        },
                                    },
                                },
                            },
                            {
                                type = 'line',
                            },
                            {
                                type = 'button',
                                name = 'add-description',
                                caption = { 'gui-edit-label.add-description' },
                                visible = not has_description,
                                mouse_button_filter = { 'left' },
                                elem_mods = { auto_toggle = true },
                                handler = { [defines.events.on_gui_click] = gui_events.onEditDescription },
                            },
                            {
                                type = 'flow',
                                name = 'description-view',
                                direction = 'vertical',
                                visible = has_description,
                                children = {
                                    {
                                        type = 'flow',
                                        direction = 'horizontal',
                                        style_mods = { vertical_align = 'center' },
                                        children = {
                                            {
                                                type = 'label',
                                                style = 'semibold_label',
                                                caption = { 'gui-mod-info.description' },
                                            },
                                            {
                                                type = 'sprite-button',
                                                name = 'edit-description',
                                                style = 'mini_button_aligned_to_text_vertically_when_centered',
                                                sprite = 'utility/rename_icon',
                                                tooltip = { 'gui-edit-label.edit-description' },
                                                mouse_button_filter = { 'left' },
                                                elem_mods = { auto_toggle = true },
                                                handler = { [defines.events.on_gui_click] = gui_events.onEditDescription },
                                            },
                                        },
                                    },
                                    {
                                        type = 'label',
                                        name = 'description-text',
                                        caption = description,
                                        style_mods = {
                                            -- single_line is a LabelStyle property, not a gui element add parameter
                                            single_line = false,
                                            horizontally_stretchable = true,
                                            horizontally_squashable = true,
                                        },
                                    },
                                },
                            },
                        },
                    },
                },
            },
        },
    }
end

----------------------------------------------------------------------------------------------------
-- Input/Output signals
----------------------------------------------------------------------------------------------------

local color_map = {
    [defines.wire_connector_id.combinator_input_red] = 'red',
    [defines.wire_connector_id.combinator_input_green] = 'green',
    [defines.wire_connector_id.combinator_output_red] = 'red',
    [defines.wire_connector_id.combinator_output_green] = 'green',
}

---@param gui_element LuaGuiElement?
---@param fc_entity FilterCombinatorData?
---@param wires defines.wire_connector_id[]
local function render_network_signals(gui_element, fc_entity, wires)
    if not fc_entity then return end

    assert(gui_element)
    gui_element.clear()

    for _, connector_id in pairs(wires) do
        local signals = fc_entity.main.get_signals(connector_id)
        if signals then
            local signal_count = 0
            for _, signal in ipairs(signals) do
                local _button = gui_element.add {
                    type = 'sprite-button',
                    sprite = signal_converter:signal_to_sprite_name(signal),
                    number = signal.count,
                    quality = tostring(signal.signal.quality or 'normal'),
                    style = color_map[connector_id] .. '_circuit_network_content_slot',
                    tooltip = signal_converter:signal_to_prototype(signal).localised_name,
                    elem_tooltip = signal_converter:signal_to_elem_id(signal),
                    enabled = true,
                }
                signal_count = signal_count + 1
            end
            while (signal_count % 10) > 0 do
                gui_element.add {
                    type = 'sprite',
                    enabled = true,
                }
                signal_count = signal_count + 1
            end
        end
    end
end

----------------------------------------------------------------------------------------------------
-- UI Callbacks
----------------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------
-- close the UI (button or shortcut key)
----------------------------------------------------------------------------------------------------

--- close the UI (button or shortcut key)
---@param event EventData.on_gui_click|EventData.on_gui_closed|framework.gui.custominput_data
---@param gui framework.gui
function Gui.onWindowClosed(event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if fc_entity then This.fico:reconfigure(fc_entity) end
    Framework.gui_manager:destroyGuiByPlayer(event.player_index)
end

---@param event EventData.on_gui_click
---@param gui framework.gui
function Gui.onEditDescription(event, gui)
    local player = Player.get(event.player_index)
    if not player then return end

    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not (fc_entity and fc_entity.main and fc_entity.main.valid) then return end

    ---@cast This.desc_gui -?

    if event.element.toggled then
        -- Ignore the on_gui_closed event emitted when player.opened moves to the editor.
        Framework.gui_manager:createCustominput(player.index, {
            input_name = const.custom_input_ignore_close,
            tick = game.tick,
            element = player.opened, --[[@as LuaGuiElement? ]]
        })

        This.desc_gui.openGui(player, fc_entity.main, event.element)
    else
        This.desc_gui.closeGui(player.index)
    end
end

----------------------------------------------------------------------------------------------------

local on_off_values = {
    left = false,
    right = true,
}

local values_on_off = table.invert(on_off_values)

--- Enable / Disable switch
---
---@param event EventData.on_gui_switch_state_changed
---@param gui framework.gui
function Gui.onSwitchEnabled(event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    fc_entity.config.enabled = on_off_values[event.element.switch_state] or false
end

----------------------------------------------------------------------------------------------------

local incl_excl_values = {
    left = true,
    right = false,
}

local values_incl_excl = table.invert(incl_excl_values)

--- inclusive/exclusive switch
---
---@param event EventData.on_gui_switch_state_changed
---@param gui framework.gui
function Gui.onSwitchExclusive(event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    fc_entity.config.include_mode = incl_excl_values[event.element.switch_state] or false
end

----------------------------------------------------------------------------------------------------

--- switch green wire
---@param _event EventData.on_gui_checked_state_changed
---@param gui framework.gui
function Gui.onSwitchGreenWire(_event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    fc_entity.config.filter_wire = defines.wire_type.green
end

----------------------------------------------------------------------------------------------------

--- switch red wire
---@param _event EventData.on_gui_checked_state_changed
---@param gui framework.gui
function Gui.onSwitchRedWire(_event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    fc_entity.config.filter_wire = defines.wire_type.red
end

----------------------------------------------------------------------------------------------------

---@param event EventData.on_gui_checked_state_changed
---@param gui framework.gui
function Gui.onToggleWireMode(event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    fc_entity.config.use_wire = event.element.state
end

----------------------------------------------------------------------------------------------------

---@param event EventData.on_gui_elem_changed
---@param gui framework.gui
function Gui.onSelectSignal(event, gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return end

    if not event.element.tags then return end

    local signal = event.element.elem_value --[[@as SignalID?]]
    local slot = event.element.tags.idx --[[@as number]]

    if signal then
        local quality = signal.quality or 'normal'
        local type = signal.type or 'item'
        for _, filter in pairs(fc_entity.config.filters) do
            ---@cast filter.value -?
            if filter.value.name == signal.name and (filter.value.type or 'item') == type and (filter.value.quality or 'normal') == quality then
                local previous = fc_entity.config.filters[slot]
                local value = previous and previous.value
                event.element.elem_value = value and { name = value.name, type = value.type, quality = value.quality } or nil
                local player = Player.get(event.player_index)
                if player then
                    ---@type LuaCustomTable<string, LuaPrototypeBase>?
                    local item_type = prototypes[type == 'virtual' and 'virtual_signal' or type]
                    if item_type then
                        local item_name = item_type[signal.name]
                        if item_name then
                            player.create_local_flying_text {
                                text = { const:locale('signal-selected'), item_name.localised_name },
                                create_at_cursor = true,
                            }
                            player.play_sound {
                                path = 'utility/cannot_build',
                                position = player.position,
                                volume_modifier = 1,
                            }
                        end
                    end
                end
                return
            end
        end

        fc_entity.config.filters[slot] = {
            value = { name = signal.name, type = type, quality = quality, comparator = '=' },
            min = 1,
        }
    else
        fc_entity.config.filters[slot] = nil
    end
end

----------------------------------------------------------------------------------------------------
-- create grid buttons for "all signals" constant combinator
----------------------------------------------------------------------------------------------------

---@param gui framework.gui
---@param fc_entity FilterCombinatorData
---@return framework.gui.element_definition[] gui_elements
local function make_grid_buttons(gui, fc_entity)
    local filters = fc_entity.config.filters
    local list = {}

    local last_slot = 0
    for idx, filter in pairs(filters) do
        if type(idx) == 'number' and filter.value and idx > last_slot then last_slot = idx end
    end

    local base = 0

    repeat
        local has_signals = false
        for j = 1, 10 do
            local idx = base + j
            local entry = {
                type = 'choose-elem-button',
                tags = { idx = idx },
                style = 'slot_button',
                elem_type = 'signal',
                handler = { [defines.events.on_gui_elem_changed] = gui.gui_events.onSelectSignal },
            }
            if filters[idx] and filters[idx].value then
                entry.signal = { name = filters[idx].value.name, type = filters[idx].value.type, quality = filters[idx].value.quality }
                has_signals = true
            end
            table.insert(list, entry)
        end

        base = base + 10
        -- exit if there are at least two rows and one is a full row of empty signals
    until base > 10 and base >= last_slot and not has_signals

    return list
end

----------------------------------------------------------------------------------------------------
-- GUI state updater
----------------------------------------------------------------------------------------------------

---@param gui framework.gui
---@param fc_entity FilterCombinatorData
local function update_gui(gui, fc_entity)
    local fc_config = fc_entity.config

    local on_off = assert(gui:findElement('on-off'))
    on_off.switch_state = values_on_off[fc_config.enabled]

    local incl_excl = assert(gui:findElement('incl-excl'))
    incl_excl.switch_state = values_incl_excl[fc_config.include_mode]

    local mode_wire = assert(gui:findElement('mode-wire'))
    mode_wire.state = fc_config.use_wire

    local wire_select = assert(gui:findElement('wire-select'))
    wire_select.visible = fc_config.use_wire

    local item_grid = assert(gui:findElement('item-grid'))
    item_grid.visible = not fc_config.use_wire
    local item_grid_label = assert(gui:findElement('item-grid-label'))
    item_grid_label.visible = not fc_config.use_wire

    local red_wire = assert(gui:findElement('red-wire-indicator'))
    red_wire.state = fc_config.filter_wire == defines.wire_type.red

    local green_wire = assert(gui:findElement('green-wire-indicator'))
    green_wire.state = fc_config.filter_wire == defines.wire_type.green

    local slot_buttons = make_grid_buttons(gui, fc_entity)
    gui:replaceChildren('signals', slot_buttons)
end

---@param gui framework.gui
---@param description string
local function update_description(gui, description)
    local has_description = description ~= ''

    local add_description = assert(gui:findElement('add-description'))
    add_description.visible = not has_description

    local description_view = assert(gui:findElement('description-view'))
    description_view.visible = has_description

    local description_text = assert(gui:findElement('description-text'))
    description_text.caption = description
end

---@param gui framework.gui
---@param fc_entity FilterCombinatorData
---@return table<defines.wire_connector_id, boolean> connection_state
local function refresh_gui(gui, fc_entity)
    local fc_config = fc_entity.config

    local entity_status = (not fc_config.enabled) and defines.entity_status.disabled -- if not enabled, status is disabled
        or fc_config.status                                                          -- if enabled, the registered state takes precedence if present
        or defines.entity_status.working -- otherwise, it is working

    local lamp = assert(gui:findElement('status-lamp'))
    lamp.sprite = tools.STATUS_SPRITES[entity_status] or tools.STATUS_LEDS.RED

    local status = assert(gui:findElement('status-label'))
    status.caption = { tools.STATUS_NAMES[entity_status] }

    -- render input signals
    local input_signals = assert(gui:findElement('input-signal-view'))
    render_network_signals(input_signals, fc_entity, { defines.wire_connector_id.combinator_input_green, defines.wire_connector_id.combinator_input_red })

    -- render output signals
    local output_signals = assert(gui:findElement('output-signal-view'))
    render_network_signals(output_signals, fc_entity, { defines.wire_connector_id.combinator_output_green, defines.wire_connector_id.combinator_output_red })

    local connection_state = {}

    -- render network ids for Input/Output network header
    for _, pin in pairs { 'input', 'output' } do
        local connections = assert(gui:findElement('connections_' .. pin))
        connections.caption = { 'gui-control-behavior.not-connected' }
        for _, color in pairs { 'red', 'green' } do
            local pin_name = ('combinator_%s_%s'):format(pin, color)

            local connector_id = defines.wire_connector_id[pin_name]
            ---@cast connector_id -?
            local wire_connector = fc_entity.main.get_wire_connector(connector_id, false)
            local connect = false

            local wire_connection = assert(gui:findElement(pin_name))
            wire_connection.caption = nil

            if wire_connector then
                for _, connection in pairs(wire_connector.connections) do
                    connect = connect or (connection.origin == defines.wire_origin.player)
                    if connect then break end
                end

                connection_state[connector_id] = connect
                wire_connection.visible = connect
                if connect then
                    connections.caption = { 'gui-control-behavior.connected-to-network' }
                    wire_connection.caption = { ('gui-control-behavior.%s-network-id'):format(color), wire_connector.network_id }
                end
            end
        end
    end
    return connection_state
end

----------------------------------------------------------------------------------------------------
-- Event ticker
----------------------------------------------------------------------------------------------------

---@param gui framework.gui
---@return boolean
function Gui.guiUpdater(gui)
    ---@cast gui.entity_id -?
    local fc_entity = This.fico:entity(gui.entity_id)
    if not fc_entity then return false end

    local context = gui.context --[[@as filter_combinator.GuiContext ]]

    This.fico:tick(fc_entity)

    -- always update wire state and preview
    local connection_state = refresh_gui(gui, fc_entity)

    local description = fc_entity.main.combinator_description

    local refresh_config = not (context.last_config and table.compare(context.last_config, fc_entity.config))
    local refresh_state = not (context.last_connection_state and table.compare(context.last_connection_state, connection_state))
    local refresh_description = context.last_description ~= description

    if refresh_config or refresh_state then
        update_gui(gui, fc_entity)
    end

    if refresh_description then
        update_description(gui, description)
        context.last_description = description
    end

    if refresh_config then
        This.fico:reconfigure(fc_entity)
        context.last_config = tools.copy(fc_entity.config)
    end

    if refresh_state then
        context.last_connection_state = connection_state
    end

    return true
end

----------------------------------------------------------------------------------------------------
-- open gui handler
----------------------------------------------------------------------------------------------------

---@param event EventData.on_gui_opened
function Gui.onGuiOpened(event)
    local player = Player.get(event.player_index)
    if not player then return end

    local entity = event and event.entity
    if not entity then
        player.opened = nil
        return
    end

    assert(entity.unit_number)
    local fc_entity = This.fico:entity(entity.unit_number)

    if not fc_entity then
        assert(event.entity)
        log('Data missing for ' .. event.entity.name
            .. ' on ' .. event.entity.surface.name
            .. ' at ' .. serpent.line(event.entity.position)
            .. ' refusing to display UI')
        player.opened = nil
        return
    end

    ---@class filter_combinator.GuiContext: framework.gui.context
    ---@field last_config FilterCombinatorConfig?
    ---@field last_connection_state table<defines.wire_connector_id, boolean>?
    ---@field last_description string?
    local gui_context = {
        last_config = nil,
        last_connection_state = nil,
        last_description = nil,
    }

    local gui = Framework.gui_manager:createGui {
        type = Gui.NAME,
        player_index = event.player_index,
        parent = player.gui.screen,
        ui_tree_provider = Gui.getUi,
        context = gui_context,
        entity_id = entity.unit_number,
    }

    player.opened = gui.root
end

function Gui.onGhostGuiOpened(event)
    local player = Player.get(event.player_index)
    if not player then return end

    player.opened = nil
end

----------------------------------------------------------------------------------------------------
-- Event registration
----------------------------------------------------------------------------------------------------

local function init_gui()
    Framework.gui_manager:registerGuiType(Gui.NAME, get_gui_event_definition())

    local match_main_entity = Matchers:matchEventEntityName(const.filter_combinator_name)
    local match_ghost_main_entity = Matchers:matchEventEntityGhostName(const.filter_combinator_name)

    Event.on_event(defines.events.on_gui_opened, Gui.onGuiOpened, match_main_entity)
    Event.on_event(defines.events.on_gui_opened, Gui.onGhostGuiOpened, match_ghost_main_entity)
end

Event.on_init(init_gui)
Event.on_load(init_gui)

return Gui
