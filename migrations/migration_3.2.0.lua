This, Framework = require('lib.init')()

for main_unit_number, fc_entity in pairs(This.fico:entities()) do
    ---@cast fc_entity.ref.main-?
    if not fc_entity.ref.main.valid then
        This.fico:destroy(main_unit_number)
    else
        for name, sub_entity in pairs(fc_entity.ref) do
            -- destroy all but the main entity
            if name ~= 'main' then
                fc_entity.entities[sub_entity.unit_number] = nil
                fc_entity.ref[name] = nil
                sub_entity.destroy()
            end
        end

        ---@cast fc_entity.config.signals Signal[]?
        if fc_entity.config.signals then
            -- migrate old config
            local filters = {}
            for _, signal in pairs(fc_entity.config.signals) do
                ---@cast signal.signal +?
                if signal.signal then
                    ---@cast signal.signal.name -?
                    -- only add signals that actually exist
                    local signal_type = signal.signal.type or 'item'
                    local type = signal_type == 'virtual' and 'virtual_signal' or signal_type
                    if prototypes[type][signal.signal.name] then
                        ---@type LogisticFilter
                        local filter = {
                            value = { name = signal.signal.name, type = signal_type, quality = 'normal' },
                            min = 1,
                        }
                        table.insert(filters, filter)
                    end
                end
            end
            ---@diagnostic disable-next-line: inject-field
            fc_entity.config.signals = nil
            fc_entity.config.filters = filters
        end

        -- recreate all the sub entities again
        This.fico:create_sub_entities(fc_entity)

        -- reconfigure to current config
        This.fico:reconfigure(fc_entity)
    end
end

---@diagnostic disable-next-line: inject-field
storage.all_signals = nil
