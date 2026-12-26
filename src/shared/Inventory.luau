local Inventory = {}

Inventory.version = 1
Inventory.slots = {"bed", "toy", "feeding", "wall", "floor", "extra"}
Inventory.catalog = {
    scratcher = {itemId = "scratcher", category = "toy", price = 30, allowedSlots = {toy = true}, effectId = "strength_1", visualAssetId = "cozy/scratcher"},
    golden_bell = {itemId = "golden_bell", category = "toy", price = 45, allowedSlots = {toy = true}, effectId = "luck_1", visualAssetId = "cozy/golden_bell"},
    cushion = {itemId = "cushion", category = "bed", price = 60, allowedSlots = {bed = true}, effectId = "affection_1", visualAssetId = "cozy/cushion"},
}
Inventory.legacy = { ["1"] = "scratcher", ["2"] = "golden_bell", ["3"] = "cushion" }

local function ensure(profile)
    profile.inventory = profile.inventory or {version = Inventory.version, owned = {}, layout = {}}
    profile.inventory.owned = profile.inventory.owned or {}
    profile.inventory.layout = profile.inventory.layout or {}
    profile.inventory.effectsApplied = profile.inventory.effectsApplied or {}
    return profile.inventory
end

function Inventory.migrate(profile)
    local inventory = ensure(profile)
    for key, owned in profile.owned or {} do
        if owned then
            local itemId = Inventory.legacy[tostring(key)] or key
            if Inventory.catalog[itemId] then
                inventory.owned[itemId] = true
                inventory.effectsApplied[itemId] = true
            end
        end
    end
    profile.owned = profile.owned or {}
    return profile
end

function Inventory.get(itemId)
    return Inventory.catalog[itemId]
end

function Inventory.buy(profile, itemId, requestId)
    local inventory = ensure(profile)
    local item = Inventory.catalog[itemId]
    if not item then return false, "INVALID_ITEM" end
    if type(requestId) == "string" and inventory.processed and inventory.processed[requestId] then
        return true, "REPLAY"
    end
    inventory.processed = inventory.processed or {}
    if inventory.owned[itemId] then return false, "ALREADY_OWNED" end
    if type(profile.coins) ~= "number" or profile.coins < item.price then return false, "INSUFFICIENT_FUNDS" end
    profile.coins -= item.price
    inventory.owned[itemId] = true
    inventory.effectsApplied[itemId] = true
    if type(requestId) == "string" then inventory.processed[requestId] = true end
    return true, item
end

function Inventory.place(profile, slot, itemId)
    local inventory = ensure(profile)
    local item = Inventory.catalog[itemId]
    if type(slot) ~= "string" or not table.find(Inventory.slots, slot) or not item then return false, "INVALID_LAYOUT" end
    if not inventory.owned[itemId] then return false, "NOT_OWNED" end
    if not item.allowedSlots[slot] then return false, "INVALID_SLOT" end
    inventory.layout[slot] = itemId
    return true, inventory.layout
end

function Inventory.resetLayout(profile)
    ensure(profile).layout = {}
    return true
end

function Inventory.isOwned(profile, itemId)
    return ensure(profile).owned[itemId] == true
end

return Inventory
