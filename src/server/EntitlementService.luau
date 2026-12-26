-- Server-only cosmetic entitlement authority.
-- Every new grant requires an allowlisted product and a durable write. A
-- missing marketplace/store dependency therefore fails closed.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local PremiumCatalog = require(if shared then shared:WaitForChild("PremiumCatalog") else "../shared/PremiumCatalog")

local EntitlementService = {}
EntitlementService.__index = EntitlementService

local function finiteInteger(value)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
        and value % 1 == 0
        and value > 0
end

local function copy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for key, child in value do
        result[copy(key, seen)] = copy(child, seen)
    end
    return result
end

local function profileOf(target)
    if type(target) ~= "table" then return nil, nil end
    if type(target.profile) == "table" then return target.profile, target end
    return target, target
end

local function clearAndCopy(destination, source)
    for key in destination do destination[key] = nil end
    for key, value in source do destination[key] = value end
end

local function entryFor(source, itemId)
    if type(source) ~= "table" or type(itemId) ~= "string" then return nil end
    local entries = source.catalog or source
    local item = entries[itemId]
    return if type(item) == "table" then item else nil
end

local function validGamePass(entry)
    return type(entry) == "table"
        and type(entry.itemId) == "string"
        and entry.itemId ~= ""
        and entry.platformType == "game_pass"
        and finiteInteger(entry.platformId)
        and (entry.gamePassId == nil or entry.gamePassId == entry.platformId)
        and entry.effectId == nil
end

function EntitlementService.new(deps)
    deps = deps or {}
    local catalog = deps.catalog or PremiumCatalog
    return setmetatable({
        _catalog = catalog,
        _marketplace = deps.marketplace,
        _persist = deps.persist,
        _store = deps.store,
        _keyFor = deps.keyFor,
        _flags = deps.flags,
        _enabled = deps.enabled,
        _clock = if type(deps.clock) == "function" then deps.clock else os.time,
        _receiptProducts = deps.developerProducts or deps.receiptProducts or {},
    }, EntitlementService)
end

function EntitlementService:_isEnabled()
    if self._enabled ~= nil then return self._enabled == true end
    if type(self._catalog.isEnabled) == "function" then
        return self._catalog.isEnabled(self._flags)
    end
    return false
end

function EntitlementService:_entry(itemId)
    local entry = entryFor(self._catalog, itemId)
    if type(self._catalog.allowlisted) == "function" then
        if not self._catalog.allowlisted(itemId) then return nil end
    elseif not validGamePass(entry) then
        return nil
    end
    if not validGamePass(entry) or entry.itemId ~= itemId then return nil end
    return entry
end

function EntitlementService:isAllowlisted(itemId)
    return self:_entry(itemId) ~= nil
end

function EntitlementService:isEnabled()
    return self:_isEnabled()
end

function EntitlementService:owns(target, itemId)
    local profile = profileOf(target)
    if not profile then return false end
    local entitlements = if type(profile.entitlements) == "table" then profile.entitlements else nil
    return entitlements ~= nil and entitlements[itemId] == true
end

function EntitlementService:snapshot(target)
    local profile = profileOf(target)
    local result = {}
    if not profile or type(profile.entitlements) ~= "table" then return result end
    for itemId, owned in profile.entitlements do
        if type(itemId) == "string" and owned == true then result[itemId] = true end
    end
    return result
end

function EntitlementService:equip(target, itemId)
    local profile = profileOf(target)
    if not profile or type(itemId) ~= "string" then return false, "INVALID_INPUT" end
    if not self:_entry(itemId) then return false, "INVALID_PRODUCT" end
    if not self:owns(profile, itemId) then return false, "NOT_OWNED" end
    if not self:_isEnabled() then return false, "UNAVAILABLE" end
    if profile.cosmetic == itemId then return true, "REPLAY" end
    return self:_commit(target, itemId, function(candidate)
        candidate.cosmetic = itemId
        return true, "EQUIPPED"
    end)
end

function EntitlementService:_durableWrite(target, candidate, itemId)
    local profile, session = profileOf(target)
    if not profile then return false, "INVALID_INPUT" end

    if type(self._persist) == "function" then
        local ok, accepted, reason, persisted = pcall(self._persist, session, candidate)
        if not ok then return false, "UNAVAILABLE" end
        if accepted == false or accepted == nil then return false, reason or "UNAVAILABLE" end
        if type(accepted) == "table" then persisted = accepted end
        return true, "ok", persisted, nil
    end

    local store = if type(session.store) == "table" then session.store else self._store
    local key = session.key
    if key == nil and type(self._keyFor) == "function" then
        local ok, value = pcall(self._keyFor, session, candidate)
        if not ok then return false, "UNAVAILABLE" end
        key = value
    end
    if type(store) ~= "table" or type(key) ~= "string" or type(store.UpdateAsync) ~= "function" then
        return false, "UNAVAILABLE"
    end

    local result
    local expectedRevision = session.revision
    local expectedToken = session.token
    local ok = pcall(function()
        result = store:UpdateAsync(key, function(old)
            if type(old) ~= "table" then return nil end
            if type(old.revision) == "number"
                and type(expectedRevision) == "number"
                and old.revision ~= expectedRevision
            then
                return nil
            end
            if type(old.token) == "string"
                and type(expectedToken) == "string"
                and old.token ~= expectedToken
            then
                return nil
            end
            local envelope = copy(old)
            local current = if type(envelope.data) == "table" then envelope.data else envelope
            local merged = copy(current)
            merged.entitlements = if type(merged.entitlements) == "table" then merged.entitlements else {}
            merged.receiptLedger = if type(merged.receiptLedger) == "table" then merged.receiptLedger else {}
            merged.entitlementLedger = if type(merged.entitlementLedger) == "table" then merged.entitlementLedger else {}
            for itemId, owned in candidate.entitlements do
                if owned == true then merged.entitlements[itemId] = true end
            end
            for purchaseId, record in candidate.receiptLedger do
                if merged.receiptLedger[purchaseId] == nil then merged.receiptLedger[purchaseId] = copy(record) end
            end
            for itemId, record in candidate.entitlementLedger do
                if merged.entitlementLedger[itemId] == nil then merged.entitlementLedger[itemId] = copy(record) end
            end
            if candidate.cosmetic ~= current.cosmetic then merged.cosmetic = candidate.cosmetic end
            if type(envelope.data) == "table" then envelope.data = merged else envelope = merged end
            if type(envelope.revision) == "number" then envelope.revision += 1 end
            return envelope
        end)
    end)
    if not ok then return false, "UNAVAILABLE" end
    if type(result) ~= "table" then return false, "UNAVAILABLE" end
    local persisted = if type(result.data) == "table" then result.data else result
    return true, "ok", persisted, result
end

function EntitlementService:_commit(target, itemId, mutate)
    local profile = profileOf(target)
    if not profile then return false, "INVALID_INPUT" end
    local candidate = copy(profile)
    candidate.entitlements = if type(candidate.entitlements) == "table" then candidate.entitlements else {}
    candidate.receiptLedger = if type(candidate.receiptLedger) == "table" then candidate.receiptLedger else {}
    candidate.entitlementLedger = if type(candidate.entitlementLedger) == "table" then candidate.entitlementLedger else {}
    local ok, reason = mutate(candidate)
    if not ok then return false, reason end
    local accepted, writeReason, persisted, record = self:_durableWrite(target, candidate, itemId)
    if not accepted then return false, writeReason end
    local _, session = profileOf(target)
    if type(session) == "table" and type(record) == "table" then
        if type(record.revision) == "number" then session.revision = record.revision end
        if type(record.token) == "string" then session.token = record.token end
    end
    if type(persisted) == "table" then
        local saved = copy(persisted)
        clearAndCopy(profile, saved)
    else
        clearAndCopy(profile, candidate)
    end
    return true, reason or "GRANTED"
end

function EntitlementService:grant(target, itemId, source)
    local profile = profileOf(target)
    if not profile or type(itemId) ~= "string" then return false, "INVALID_INPUT" end
    local entry = self:_entry(itemId)
    if not entry then return false, "INVALID_PRODUCT" end
    local entitlements = if type(profile.entitlements) == "table" then profile.entitlements else {}
    if entitlements[itemId] == true then return true, "REPLAY" end
    if not self:_isEnabled() then return false, "UNAVAILABLE" end
    return self:_commit(target, itemId, function(candidate)
        candidate.entitlements[itemId] = true
        candidate.entitlementLedger[itemId] = {
            itemId = itemId,
            grantState = "granted",
            source = if type(source) == "string" and source ~= "" then source else "game_pass",
            grantedAt = self._clock(),
        }
        return true, "GRANTED"
    end)
end

function EntitlementService:_receiptEntry(productId, explicit)
    local entry = explicit
    if entry == nil then
        entry = self._receiptProducts[productId] or self._receiptProducts[tostring(productId)]
    end
    if type(entry) ~= "table"
        or entry.allowlisted == false
        or entry.kind ~= "developer_product"
        or type(entry.itemId) ~= "string"
        or entry.itemId == ""
        or (entry.productId ~= nil and entry.productId ~= productId)
    then
        return nil
    end
    return entry
end

function EntitlementService:grantReceipt(target, purchaseId, productId, explicitEntry)
    local profile = profileOf(target)
    if not profile
        or type(purchaseId) ~= "string"
        or purchaseId == ""
        or #purchaseId > 128
        or not finiteInteger(productId)
    then
        return false, "INVALID_RECEIPT"
    end
    local entry = self:_receiptEntry(productId, explicitEntry)
    if not entry then return false, "INVALID_PRODUCT" end
    local ledger = if type(profile.receiptLedger) == "table" then profile.receiptLedger else {}
    local existing = ledger[purchaseId]
    if existing ~= nil then
        if type(existing) == "table" and (existing.productId ~= nil and existing.productId ~= productId) then
            return false, "CONFLICT"
        end
        return true, "REPLAY"
    end
    if not self:_isEnabled() then return false, "UNAVAILABLE" end
    local itemId = entry.itemId
    if not self:_entry(itemId) then return false, "INVALID_PRODUCT" end
    return self:_commit(target, itemId, function(candidate)
        if candidate.receiptLedger[purchaseId] ~= nil then return true, "REPLAY" end
        candidate.entitlements[itemId] = true
        candidate.receiptLedger[purchaseId] = {
            purchaseId = purchaseId,
            productId = productId,
            itemId = itemId,
            grantState = "granted",
            grantedAt = self._clock(),
        }
        candidate.entitlementLedger[itemId] = {
            itemId = itemId,
            grantState = "granted",
            source = "developer_product",
            purchaseId = purchaseId,
            grantedAt = self._clock(),
        }
        return true, "GRANTED"
    end)
end

function EntitlementService:reconcile(target, userId, itemId)
    local profile = profileOf(target)
    if not profile or not finiteInteger(userId) then return false, "INVALID_INPUT" end
    if itemId ~= nil then
        if self:owns(profile, itemId) then return true, "ALREADY_OWNED" end
        local entry = self:_entry(itemId)
        if not entry then return false, "INVALID_PRODUCT" end
        if not self:_isEnabled() then return false, "UNAVAILABLE" end
        if type(self._marketplace) ~= "table" or type(self._marketplace.UserOwnsGamePassAsync) ~= "function" then
            return false, "UNAVAILABLE"
        end
        local ok, owned = pcall(function()
            return self._marketplace:UserOwnsGamePassAsync(userId, entry.platformId)
        end)
        if not ok then return false, "UNAVAILABLE" end
        if owned ~= true then return false, "NOT_OWNED" end
        return self:grant(target, itemId, "game_pass")
    end

    local found = false
    for candidateId, candidate in self._catalog.catalog or {} do
        if type(candidateId) == "string" and validGamePass(candidate) then
            found = true
            local ok, reason = self:reconcile(target, userId, candidateId)
            if not ok and reason ~= "NOT_OWNED" then return false, reason end
        end
    end
    if not found then return false, "INVALID_PRODUCT" end
    return true, "RECONCILED"
end

return EntitlementService
