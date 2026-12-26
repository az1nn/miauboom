-- Server-only authority. Entitlements, equipped appearance and receipts share the profile save boundary.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("PremiumCatalog") else "../shared/PremiumCatalog")
local Save = require(if script then script.Parent.Save else "./Save")

local EntitlementService = {}
EntitlementService.__index = EntitlementService

local function owns(profile, itemId)
    return type(profile.entitlements) == "table" and profile.entitlements[itemId] == true
end

local function receiptMatches(profile, purchaseId, productId, itemId)
    local ledger = profile.receiptLedger
    local record = if type(ledger) == "table" then ledger[purchaseId] else nil
    return type(record) == "table" and record.purchaseId == purchaseId and record.productId == productId
        and record.itemId == itemId and record.grantState == "granted" and owns(profile, itemId)
end

function EntitlementService.new(deps)
    deps = deps or {}
    return setmetatable({
        _catalog = deps.catalog or Catalog,
        _flags = deps.flags,
        _persist = deps.persist,
        _clock = deps.clock or os.time,
        _receiptProducts = deps.developerProducts or {},
    }, EntitlementService)
end

function EntitlementService:isEnabled()
    return Catalog.isEnabled(self._flags)
end

function EntitlementService:gamePass(itemId)
    return Catalog.gamePass(self._catalog, itemId)
end

function EntitlementService:gamePasses()
    local items = {}
    for itemId in self._catalog.catalog do
        local entry = self:gamePass(itemId)
        if entry then items[#items + 1] = entry end
    end
    table.sort(items, function(a, b) return a.itemId < b.itemId end)
    return items
end

function EntitlementService:receiptProduct(productId)
    if not Catalog.isPlatformId(productId) then return nil end
    local entry = self._receiptProducts[productId]
    if type(entry) == "table" and entry.approved == true and entry.kind == "developer_product"
        and entry.productId == productId and entry.effectId == nil
        and Catalog.cosmetic(self._catalog, entry.itemId)
    then
        return entry
    end
    return nil
end

function EntitlementService:hasReceiptProducts()
    for productId in self._receiptProducts do
        if self:receiptProduct(productId) then return true end
    end
    return false
end

function EntitlementService:owns(session, itemId)
    return owns(session.profile, itemId)
end

function EntitlementService:_commit(session, mutate, confirmed)
    if type(self._persist) ~= "function" or session.entitlementWriting then return false, "UNAVAILABLE" end
    -- Only copy modified fields here; Save.write detaches the full profile for UpdateAsync.
    local candidate = table.clone(session.profile)
    mutate(candidate)
    session.entitlementWriting = true
    local ok, accepted, persisted = pcall(self._persist, session, candidate)
    session.entitlementWriting = nil
    if not ok or accepted ~= true or type(persisted) ~= "table" or not confirmed(persisted) then
        return false, if ok and not accepted and persisted == "CONFLICT" then "CONFLICT" else "UNAVAILABLE"
    end
    -- Keep newer non-premium session changes; the durable write serialized the candidate.
    local profile = session.profile
    profile.entitlements = persisted.entitlements
    profile.entitlementLedger = persisted.entitlementLedger
    profile.receiptLedger = persisted.receiptLedger
    profile.cosmetic = persisted.cosmetic
    return true
end

function EntitlementService:equip(session, itemId)
    if not self:isEnabled() then return false, "UNAVAILABLE" end
    if not self:gamePass(itemId) then
        local approved = false
        for productId in self._receiptProducts do
            local entry = self:receiptProduct(productId)
            if entry and entry.itemId == itemId then
                approved = true
                break
            end
        end
        if not approved then return false, "UNAVAILABLE" end
    end
    if not self:owns(session, itemId) then return false, "NOT_ELIGIBLE" end
    if session.profile.cosmetic == itemId then return true, "REPLAY" end
    local ok, reason = self:_commit(session, function(candidate)
        candidate.cosmetic = itemId
    end, function(saved)
        return saved.cosmetic == itemId and owns(saved, itemId)
    end)
    return ok, reason or "EQUIPPED"
end

local function grant(candidate, itemId, source, grantedAt, purchaseId)
    if not owns(candidate, itemId) then
        candidate.entitlements = table.clone(candidate.entitlements or {})
        candidate.entitlements[itemId] = true
    end
    if not candidate.entitlementLedger or candidate.entitlementLedger[itemId] == nil then
        candidate.entitlementLedger = table.clone(candidate.entitlementLedger or {})
        candidate.entitlementLedger[itemId] = {
            itemId = itemId,
            grantState = "granted",
            source = source,
            grantedAt = grantedAt,
            purchaseId = purchaseId,
        }
    end
end

-- Only called by the Roblox adapter after an authenticated, permanent ownership check.
function EntitlementService:grantVerifiedPass(session, itemId)
    if not self:isEnabled() or not self:gamePass(itemId) then return false, "UNAVAILABLE" end
    if self:owns(session, itemId) then return true, "REPLAY" end
    local ok, reason = self:_commit(session, function(candidate)
        grant(candidate, itemId, "game_pass", self._clock())
    end, function(saved)
        return owns(saved, itemId) and type(saved.entitlementLedger) == "table"
            and type(saved.entitlementLedger[itemId]) == "table"
            and saved.entitlementLedger[itemId].grantState == "granted"
    end)
    return ok, reason or "GRANTED"
end

-- Only called by the server's official ProcessReceipt adapter.
function EntitlementService:grantReceipt(session, purchaseId, productId)
    local entry = self:receiptProduct(productId)
    if not entry then return false, "INVALID_PRODUCT" end
    local itemId, profile = entry.itemId, session.profile
    if profile.receiptLedger ~= nil and type(profile.receiptLedger) ~= "table" then
        return false, "CONFLICT"
    end
    if profile.receiptLedger and profile.receiptLedger[purchaseId] ~= nil then
        if receiptMatches(profile, purchaseId, productId, itemId) then return true, "REPLAY" end
        return false, "CONFLICT"
    end
    if not self:isEnabled() then return false, "UNAVAILABLE" end
    -- Never evict acknowledged receipts. At the profile budget, defer new grants.
    if profile.receiptLedger then
        local count = 0
        for _ in profile.receiptLedger do
            count += 1
            if count >= Save.maxCollection then return false, "UNAVAILABLE" end
        end
    end
    local ok, reason = self:_commit(session, function(candidate)
        local grantedAt = self._clock()
        grant(candidate, itemId, "developer_product", grantedAt, purchaseId)
        candidate.receiptLedger = table.clone(candidate.receiptLedger or {})
        candidate.receiptLedger[purchaseId] = {
            purchaseId = purchaseId,
            productId = productId,
            itemId = itemId,
            grantState = "granted",
            grantedAt = grantedAt,
        }
    end, function(saved)
        return receiptMatches(saved, purchaseId, productId, itemId)
    end)
    return ok, reason or "GRANTED"
end

return EntitlementService
