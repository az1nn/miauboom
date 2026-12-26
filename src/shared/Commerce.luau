local Commerce = {}

Commerce.version = 1
Commerce.enabled = false
Commerce.catalog = {
    cozy_scarf = {itemId = "cozy_scarf", productId = nil, kind = "game_pass", visualAssetId = "cozy/scarf"},
    boom_sparkles = {itemId = "boom_sparkles", productId = nil, kind = "game_pass", visualAssetId = "cozy/sparkles"},
}

local function state(profile)
    profile.entitlements = profile.entitlements or {}
    profile.receiptLedger = profile.receiptLedger or {}
    return profile.entitlements, profile.receiptLedger
end

function Commerce.allowlisted(itemId)
    local item = Commerce.catalog[itemId]
    return item and type(item.productId) == "number" and item.productId > 0
end

function Commerce.equip(profile, itemId)
    local entitlements = state(profile)
    if not Commerce.enabled then return false, "UNAVAILABLE" end
    if not Commerce.catalog[itemId] or not entitlements[itemId] then return false, "NOT_OWNED" end
    profile.cosmetic = itemId
    return true, itemId
end

function Commerce.grantReceipt(profile, purchaseId, itemId)
    local entitlements, ledger = state(profile)
    if type(purchaseId) ~= "string" or purchaseId == "" or not Commerce.allowlisted(itemId) then
        return false, "INVALID_RECEIPT"
    end
    if ledger[purchaseId] then return true, "REPLAY" end
    ledger[purchaseId] = itemId
    entitlements[itemId] = true
    return true, "GRANTED"
end

function Commerce.snapshot(profile)
    local result = {}
    local entitlements = state(profile)
    for itemId, owned in entitlements do
        if owned then result[itemId] = true end
    end
    return result
end

return Commerce
