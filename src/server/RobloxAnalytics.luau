local Telemetry = require(if script then script.Parent.Telemetry else "./Telemetry")
local RobloxAnalytics = {}

-- Use only the native Player argument for attribution. Custom fields are the
-- schema version, one allowlisted category, and the numeric Roblox place build.
-- See AnalyticsService:LogCustomEvent and AnalyticsCustomFieldKeys in Creator Hub.
function RobloxAnalytics.sink(service, player, placeVersion, customFieldKeys)
    if service == nil or player == nil or type(placeVersion) ~= "number" or placeVersion < 0
        or placeVersion >= math.huge or placeVersion % 1 ~= 0 then return nil end
    local schemaField = customFieldKeys.CustomField01.Name
    local categoryField = customFieldKeys.CustomField02.Name
    local buildField = customFieldKeys.CustomField03.Name
    local build = tostring(placeVersion)
    local schema = tostring(Telemetry.schemaVersion)
    return function(event, properties)
        -- Keep the adapter boundary safe even if a caller bypasses the queue.
        local clean = Telemetry.sanitize(event, properties)
        if not clean then return false end
        local category = clean.care_kind or clean.stage or clean.step or clean.result or clean.reason or clean.variant
        if clean.source and clean.variant then
            category = clean.source .. ":" .. clean.variant
        elseif clean.source then
            category = clean.source
        end
        service:LogCustomEvent(player, event, clean.elapsed_seconds or 1, {
            [schemaField] = schema,
            [categoryField] = category,
            [buildField] = build,
        })
        return true
    end
end

return RobloxAnalytics