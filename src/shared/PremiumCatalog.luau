-- Stable cosmetic identifiers; platform IDs and approval belong to the authorized universe.
local FeatureFlags = require(if script then script.Parent.FeatureFlags else "../shared/FeatureFlags")

local PremiumCatalog = {}
PremiumCatalog.version = 1
PremiumCatalog.catalog = {
    cozy_scarf = {
        itemId = "cozy_scarf",
        label = "Cachecol aconchegante",
        platformType = "game_pass",
        presentationAssetId = "cozy/scarf",
    },
    boom_sparkles = {
        itemId = "boom_sparkles",
        label = "Brilhos do BOOM",
        platformType = "game_pass",
        presentationAssetId = "cozy/sparkles",
    },
}

function PremiumCatalog.isItemId(itemId)
    return type(itemId) == "string" and #itemId <= 64 and itemId:match("^[%w_-]+$") ~= nil
end

function PremiumCatalog.isPlatformId(value)
    return type(value) == "number" and value > 0 and value <= 9007199254740991 and value % 1 == 0
end

function PremiumCatalog.isEnabled(flags)
    return FeatureFlags.isEnabled(flags, "premiumCosmetics")
end

function PremiumCatalog.cosmetic(source, itemId)
    if not PremiumCatalog.isItemId(itemId) then return nil end
    local item = source.catalog[itemId]
    if type(item) ~= "table" or item.itemId ~= itemId or item.effectId ~= nil
        or type(item.label) ~= "string" or #item.label == 0
        or type(item.presentationAssetId) ~= "string" or #item.presentationAssetId == 0
    then
        return nil
    end
    return item
end

function PremiumCatalog.gamePass(source, itemId)
    local item = PremiumCatalog.cosmetic(source, itemId)
    if not item or item.platformType ~= "game_pass" or item.approved ~= true
        or not PremiumCatalog.isPlatformId(item.platformId)
    then
        return nil
    end
    -- Two offers for one pass would not grant exactly the advertised item.
    for otherId, other in source.catalog do
        if otherId ~= itemId and type(other) == "table" and other.platformType == "game_pass"
            and other.approved == true and other.platformId == item.platformId
        then
            return nil
        end
    end
    return item
end

return PremiumCatalog
