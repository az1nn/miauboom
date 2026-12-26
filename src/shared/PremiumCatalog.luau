-- Cosmetic-only Game Pass catalog. IDs stay unset until an authorized universe is ready.
local FeatureFlags = require(if script then script.Parent.FeatureFlags else "../shared/FeatureFlags")

local PremiumCatalog = {}
PremiumCatalog.version = 1
PremiumCatalog.platformType = "game_pass"
PremiumCatalog.enabled = false

-- A nil platformId is intentional: an arbitrary or placeholder ID must never be
-- accepted as a purchasable product. Add an approved Game Pass ID only in the
-- authorized universe and keep premiumCosmetics disabled until that gate passes.
PremiumCatalog.catalog = {
    cozy_scarf = {
        itemId = "cozy_scarf",
        platformType = "game_pass",
        platformId = nil,
        gamePassId = nil,
        presentationAssetId = "cozy/scarf",
        visualAssetId = "cozy/scarf",
        effectId = nil,
    },
    boom_sparkles = {
        itemId = "boom_sparkles",
        platformType = "game_pass",
        platformId = nil,
        gamePassId = nil,
        presentationAssetId = "cozy/sparkles",
        visualAssetId = "cozy/sparkles",
        effectId = nil,
    },
}

local function validPlatformId(value)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
        and value % 1 == 0
        and value > 0
end

local function itemFor(source, itemId)
    if type(source) ~= "table" or type(itemId) ~= "string" then return nil end
    local entries = source.catalog or source
    local item = entries[itemId]
    return if type(item) == "table" then item else nil
end

function PremiumCatalog.get(itemId)
    return itemFor(PremiumCatalog, itemId)
end

function PremiumCatalog.validate(item)
    if type(item) ~= "table"
        or type(item.itemId) ~= "string"
        or item.itemId == ""
        or item.platformType ~= "game_pass"
        or not validPlatformId(item.platformId)
        or (item.gamePassId ~= nil and item.gamePassId ~= item.platformId)
        or item.effectId ~= nil
    then
        return false
    end
    return true
end

function PremiumCatalog.allowlisted(itemId)
    local item = PremiumCatalog.get(itemId)
    return PremiumCatalog.validate(item) and item.itemId == itemId
end

function PremiumCatalog.isEnabled(flags)
    if flags ~= nil then
        return FeatureFlags.isEnabled(flags, "premiumCosmetics")
    end
    return PremiumCatalog.enabled == true and FeatureFlags.isEnabled(nil, "premiumCosmetics")
end

function PremiumCatalog.list(source)
    local entries = if type(source) == "table" then (source.catalog or source) else PremiumCatalog.catalog
    local result = {}
    for itemId, item in entries do
        if type(itemId) == "string" and PremiumCatalog.validate(item) and item.itemId == itemId then
            result[#result + 1] = item
        end
    end
    table.sort(result, function(a, b) return a.itemId < b.itemId end)
    return result
end

return PremiumCatalog
