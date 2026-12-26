local Inventory = {}

Inventory.version = 1
Inventory.slots = {"bed", "toy", "feeding", "wall", "floor", "extra"}
Inventory.catalog = {
    scratcher = {itemId = "scratcher", category = "toy", price = 30, allowedSlots = {toy = true}, effectId = "strength_1", visualAssetId = "cozy/scratcher", assetFallback = "3d"},
    golden_bell = {itemId = "golden_bell", category = "toy", price = 45, allowedSlots = {toy = true}, effectId = "luck_1", visualAssetId = "cozy/golden_bell", assetFallback = "3d"},
    cushion = {itemId = "cushion", category = "bed", price = 60, allowedSlots = {bed = true}, effectId = "affection_1", visualAssetId = "cozy/cushion", assetFallback = "3d"},
}
Inventory.legacy = { ["1"] = "scratcher", ["2"] = "golden_bell", ["3"] = "cushion" }
Inventory.fallbackAsset = "3d"
local themes = {{id = "starter", generation = 1}, {id = "garden", generation = 2}}
local maxRequests = 32

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function integer(value, minimum)
    return finite(value) and value % 1 == 0 and value >= minimum
end

local function cloneLayout(layout)
    local copy = {}
    for slot, itemId in pairs(layout or {}) do
        copy[slot] = itemId
    end
    return copy
end

local function validSlot(slot)
    if type(slot) ~= "string" then return false end
    return table.find(Inventory.slots, slot) ~= nil
end

local function ensure(profile)
    profile.inventory = profile.inventory or {version = Inventory.version, owned = {}, layout = {}, layoutRevision = 0}
    profile.inventory.version = profile.inventory.version or Inventory.version
    profile.inventory.owned = if type(profile.inventory.owned) == "table" then profile.inventory.owned else {}
    profile.inventory.layout = if type(profile.inventory.layout) == "table" then profile.inventory.layout else {}
    profile.inventory.effectsApplied = if type(profile.inventory.effectsApplied) == "table" then profile.inventory.effectsApplied else {}
    if type(profile.inventory.requestOrder) ~= "table" then
        -- Old layouts did not bound replay storage. Permanent ownership and
        -- layout CAS, not the replay cache, protect the transactions.
        profile.inventory.requestOrder = {}
        profile.inventory.processed = {}
    end
    if not integer(profile.inventory.layoutRevision, 0) then profile.inventory.layoutRevision = 0 end
    return profile.inventory
end

local function replay(inventory, requestId, kind, signature)
    if type(requestId) ~= "string" or requestId == "" then return nil end
    local previous = inventory.processed[requestId]
    if previous == nil then return nil end
    if type(previous) ~= "table" or previous.kind ~= kind or previous.signature ~= signature then
        return false, "CONFLICT"
    end
    return true, "REPLAY"
end

local function mark(inventory, requestId, kind, signature)
    if type(requestId) == "string" and requestId ~= "" then
        local order = inventory.requestOrder
        table.insert(order, requestId)
        if #order > maxRequests then
            inventory.processed[table.remove(order, 1)] = nil
        end
        inventory.processed[requestId] = {kind = kind, signature = signature}
    end
end

local function checkRevision(inventory, expectedRevision)
    if not integer(expectedRevision, 0) then return false, "INVALID_REVISION" end
    if expectedRevision ~= inventory.layoutRevision then return false, "STALE_REVISION" end
    return true
end

local function validateLayout(profile, layout)
    if type(layout) ~= "table" then return false, "INVALID_LAYOUT" end
    local inventory = ensure(profile)
    for slot, itemId in pairs(layout) do
        if not validSlot(slot) then return false, "INVALID_SLOT" end
        if type(itemId) ~= "string" then return false, "INVALID_ITEM" end
        local item = Inventory.catalog[itemId]
        if not item or not inventory.owned[itemId] then return false, "NOT_OWNED" end
        if not item.allowedSlots[slot] then return false, "INVALID_SLOT" end
    end
    return true
end

local function changed(a, b)
    for key, value in pairs(a) do
        if value ~= b[key] then return true end
    end
    for key, value in pairs(b) do
        if value ~= a[key] then return true end
    end
    return false
end

local function layoutSignature(layout)
    local values = {}
    for _, slot in ipairs(Inventory.slots) do
        if layout[slot] ~= nil then
            table.insert(values, slot .. "=" .. tostring(layout[slot]))
        end
    end
    return table.concat(values, ";")
end

function Inventory.migrate(profile)
    local legacyLayout = profile.inventory == nil or profile.inventory.layout == nil
    local inventory = ensure(profile)
    for key, owned in profile.owned or {} do
        if owned == true then
            local itemId = Inventory.legacy[tostring(key)] or key
            if Inventory.catalog[itemId] then
                inventory.owned[itemId] = true
                inventory.effectsApplied[itemId] = true
            end
        end
    end
    if legacyLayout then
        for index = 1, 3 do
            local itemId = Inventory.legacy[tostring(index)]
            if inventory.owned[itemId] then
                local slot = Inventory.catalog[itemId].category
                inventory.layout[slot] = inventory.layout[slot] or itemId
            end
        end
    end
    profile.owned = profile.owned or {}
    return profile
end

function Inventory.get(itemId)
    return if type(itemId) == "string" then Inventory.catalog[itemId] else nil
end

function Inventory.resolveAsset(itemId)
    if type(itemId) ~= "string" then return nil, "INVALID_ITEM" end
    local item = Inventory.catalog[itemId]
    if not item then return {itemId = itemId, fallback = Inventory.fallbackAsset} end
    if integer(item.assetId, 1) then
        return {itemId = itemId, assetId = item.assetId, visualAssetId = item.visualAssetId}
    end
    return {itemId = itemId, fallback = item.assetFallback or Inventory.fallbackAsset, visualAssetId = item.visualAssetId}
end

function Inventory.buy(profile, itemId, requestId, _claimedPrice)
    if profile.cat and profile.cat.phase ~= "care" then return false, "INVALID_PHASE" end
    local item = Inventory.get(itemId)
    if not item then return false, "INVALID_ITEM" end
    local inventory = ensure(profile)
    local wasReplay, replayReason = replay(inventory, requestId, "buy", itemId)
    if wasReplay ~= nil then
        if wasReplay then return true, replayReason end
        return false, replayReason
    end
    -- Price always comes from the server catalog; a claimed price is never used.
    if inventory.owned[itemId] then return false, "ALREADY_OWNED" end
    if type(profile.coins) ~= "number" or not finite(profile.coins) or profile.coins < item.price then return false, "INSUFFICIENT_FUNDS" end
    profile.coins -= item.price
    inventory.owned[itemId] = true
    inventory.effectsApplied[itemId] = true
    mark(inventory, requestId, "buy", itemId)
    return true, item
end

function Inventory.place(profile, slot, itemId, expectedRevision, requestId)
    if profile.cat and profile.cat.phase ~= "care" then return false, "INVALID_PHASE" end
    local item = Inventory.get(itemId)
    if not validSlot(slot) or not item then return false, "INVALID_LAYOUT" end
    if not integer(expectedRevision, 0) then return false, "INVALID_REVISION" end
    local inventory = ensure(profile)
    local signature = slot .. ":" .. itemId .. "@" .. expectedRevision
    local wasReplay, replayReason = replay(inventory, requestId, "place", signature)
    if wasReplay ~= nil then
        if wasReplay then return true, replayReason, inventory.layout, inventory.layoutRevision end
        return false, replayReason
    end
    local revisionOk, revisionReason = checkRevision(inventory, expectedRevision)
    if not revisionOk then return false, revisionReason end
    if not inventory.owned[itemId] then return false, "NOT_OWNED" end
    if not item.allowedSlots[slot] then return false, "INVALID_SLOT" end
    if inventory.layout[slot] ~= itemId then
        inventory.layout[slot] = itemId
        inventory.layoutRevision += 1
    end
    mark(inventory, requestId, "place", signature)
    return true, inventory.layout, inventory.layoutRevision
end

function Inventory.preview(profile, slot, itemId)
    local inventory = if type(profile) == "table" and type(profile.inventory) == "table" then profile.inventory else {}
    local owned = if type(inventory.owned) == "table" then inventory.owned else {}
    local currentLayout = if type(inventory.layout) == "table" then inventory.layout else {}
    local revision = if integer(inventory.layoutRevision, 0) then inventory.layoutRevision else 0
    local item = Inventory.get(itemId)
    if not validSlot(slot) or not item then return false, "INVALID_LAYOUT" end
    if not owned[itemId] then return false, "NOT_OWNED" end
    if not item.allowedSlots[slot] then return false, "INVALID_SLOT" end
    local layout = cloneLayout(currentLayout)
    layout[slot] = itemId
    return true, {layout = layout, layoutRevision = revision}
end

function Inventory.resetLayout(profile, expectedRevision, requestId)
    if profile.cat and profile.cat.phase ~= "care" then return false, "INVALID_PHASE" end
    if not integer(expectedRevision, 0) then return false, "INVALID_REVISION" end
    local inventory = ensure(profile)
    local signature = tostring(expectedRevision)
    local wasReplay, replayReason = replay(inventory, requestId, "reset", signature)
    if wasReplay ~= nil then
        if wasReplay then return true, replayReason, inventory.layout, inventory.layoutRevision end
        return false, replayReason
    end
    local revisionOk, revisionReason = checkRevision(inventory, expectedRevision)
    if not revisionOk then return false, revisionReason end
    if next(inventory.layout) ~= nil then
        inventory.layout = {}
        inventory.layoutRevision += 1
    end
    mark(inventory, requestId, "reset", signature)
    return true, inventory.layout, inventory.layoutRevision
end

function Inventory.restore(profile, layoutOrSnapshot, expectedRevision, requestId)
    if profile.cat and profile.cat.phase ~= "care" then return false, "INVALID_PHASE" end
    if not integer(expectedRevision, 0) then return false, "INVALID_REVISION" end
    local inventory = ensure(profile)
    local layout = layoutOrSnapshot
    if type(layoutOrSnapshot) == "table" and type(layoutOrSnapshot.layout) == "table" then
        layout = layoutOrSnapshot.layout
    end
    local valid, reason = validateLayout(profile, layout)
    if not valid then return false, reason end
    local signature = layoutSignature(layout) .. "@" .. expectedRevision
    local wasReplay, replayReason = replay(inventory, requestId, "restore", signature)
    if wasReplay ~= nil then
        if wasReplay then return true, replayReason, inventory.layout, inventory.layoutRevision end
        return false, replayReason
    end
    local revisionOk, revisionReason = checkRevision(inventory, expectedRevision)
    if not revisionOk then return false, revisionReason end
    if changed(inventory.layout, layout) then
        inventory.layout = cloneLayout(layout)
        inventory.layoutRevision += 1
    end
    mark(inventory, requestId, "restore", signature)
    return true, inventory.layout, inventory.layoutRevision
end

function Inventory.restoreLayout(profile, layoutOrSnapshot, expectedRevision, requestId)
    return Inventory.restore(profile, layoutOrSnapshot, expectedRevision, requestId)
end

function Inventory.projectLayout(profile)
    local inventory = if type(profile) == "table" and type(profile.inventory) == "table" then profile.inventory else {}
    local result = {}
    for _, slot in ipairs(Inventory.slots) do
        local itemId = inventory.layout and inventory.layout[slot]
        if itemId then
            local asset = Inventory.resolveAsset(itemId)
            table.insert(result, {
                slot = slot,
                itemId = itemId,
                asset = asset,
                fallback = if asset then asset.fallback else Inventory.fallbackAsset,
            })
        end
    end
    return result
end

function Inventory.eligibleThemes(profile)
    local generation = profile.cat.generation
    local ids = {}
    for _, theme in ipairs(themes) do
        if generation >= theme.generation then table.insert(ids, theme.id) end
    end
    return ids
end

function Inventory.isOwned(profile, itemId)
    return ensure(profile).owned[itemId] == true
end

return Inventory
