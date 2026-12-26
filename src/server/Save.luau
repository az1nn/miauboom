-- Reads v1, writes v2. A token identifies one write attempt, not a session lock.
local Save = {}
Save.version = 2
Save.maxHistory = 50
Save.maxCollection = 1000

local MAX_REVISION = 2147483647
local STAT_KEYS = {"strength", "luck", "affection", "agility", "intelligence"}
local BOOLEAN_CAT_FIELDS = {"pee", "poop", "communityCareReceived", "communityCareGiven", "varietyAwarded"}
local V1_FIELDS = {version = true, token = true, data = true}
local V2_FIELDS = {version = true, revision = true, token = true, updatedAt = true, data = true}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function bounded(value, min, max)
    return finite(value) and value >= min and value <= max
end

local function integer(value, min, max)
    return bounded(value, min, max) and value % 1 == 0
end

local function text(value, limit)
    return type(value) == "string" and #value > 0 and #value <= limit and utf8.len(value) ~= nil
end

-- Validate the DataStore value tree, optionally detaching the caller's tables. Depth
-- and per-table bounds also reject cycles and prevent unbounded traversal.
local function dataTree(value, depth, copy)
    local kind = type(value)
    if kind == "number" then return finite(value), value end
    if kind == "string" then return utf8.len(value) ~= nil, value end
    if kind == "boolean" then return true, value end
    if kind ~= "table" or depth == 0 or getmetatable(value) ~= nil then return false end
    local result = if copy then {} else value
    local size, keyKind = 0, nil
    for key, child in value do
        local thisKind = type(key)
        if keyKind and keyKind ~= thisKind then return false end
        keyKind = thisKind
        if thisKind == "number" then
            if not integer(key, 1, #value) then return false end
        elseif thisKind ~= "string" or not utf8.len(key) then
            return false
        end
        size += 1
        if size > Save.maxCollection then return false end
        local valid, detached = dataTree(child, depth - 1, copy)
        if not valid then return false end
        if copy then result[key] = detached end
    end
    if keyKind == "number" and size ~= #value then return false end
    return true, result
end

local function array(value, minimum, maximum)
    if type(value) ~= "table" or #value < minimum or #value > maximum then return false end
    local size = 0
    for key in value do
        if not integer(key, 1, #value) then return false end
        size += 1
    end
    return size == #value
end

local function dictionary(value, validate)
    if type(value) ~= "table" then return false end
    for key, member in value do
        if type(key) ~= "string" or (validate and not validate(member)) then return false end
    end
    return true
end

local function boolean(value)
    return type(value) == "boolean"
end

local function statMap(stats)
    if not dictionary(stats) then return false end
    for _, key in STAT_KEYS do
        if not integer(stats[key], 1, 10) then return false end
    end
    return true
end

local function validStats(stats)
    if not array(stats, 3, #STAT_KEYS) then return false end
    for _, value in stats do
        if not integer(value, 1, 10) then return false end
    end
    return true
end

local function optionPair(options, generation)
    if not array(options, 2, 2) then return false end
    for _, option in options do
        if type(option) ~= "table" or not text(option.optionId, 192)
            or not text(option.catId, 192) or option.generation ~= generation + 1
            or not integer(option.coat, 1, 3) or not integer(option.statBonus, 1, 3)
            or type(option.traits) ~= "table" or not text(option.personalityId, 64) then
            return false
        end
    end
    return options[1].optionId ~= options[2].optionId and options[1].catId ~= options[2].catId
end

local function sameValue(left, right)
    if left == right then return true end
    if type(left) ~= "table" or type(right) ~= "table" then return false end
    for key, value in left do
        if not sameValue(value, right[key]) then return false end
    end
    for key in right do
        if left[key] == nil then return false end
    end
    return true
end

local function validChoice(cat, legacy)
    if not array(cat.gifts, 2, 2) or not integer(cat.gifts[1], 1, 3) or not integer(cat.gifts[2], 1, 3) then return false end
    if legacy and cat.boomId == nil and cat.boomOptions == nil and cat.boomRecord == nil then return true end
    if not text(cat.boomId, 128) or not optionPair(cat.boomOptions, cat.generation) then return false end
    local record = cat.boomRecord
    if record == nil then return true end
    return type(record) == "table" and record.boomId == cat.boomId and record.generation == cat.generation
        and record.status == "pending" and record.selectedOptionId == nil and sameValue(record.options, cat.boomOptions)
end

local function history(value, lineage)
    if not array(value, 0, Save.maxHistory) then return false end
    for _, entry in value do
        if type(entry) ~= "table" or not text(entry.boomId, 128) or not integer(entry.generation, 1, 1000000) then
            return false
        end
        if lineage then
            if not optionPair(entry.options, entry.generation) then return false end
            if entry.selectedOptionId ~= entry.options[1].optionId and entry.selectedOptionId ~= entry.options[2].optionId then return false end
        elseif not integer(entry.selected, 1, 2) then
            return false
        end
    end
    return true
end

local function validProfile(profile, legacy)
    if type(profile) ~= "table" or not bounded(profile.coins, 0, 100000000) then return false end
    local cat = profile.cat
    if type(cat) ~= "table" or not integer(cat.generation, 1, 1000000) or not bounded(cat.xp, 0, 120)
        or not validStats(cat.stats) or not integer(cat.coat, 1, 3) then return false end
    if not legacy and (type(profile.family) ~= "table" or type(profile.inventory) ~= "table"
        or type(profile.owned) ~= "table" or type(profile.ftue) ~= "table"
        or not text(cat.catId, 192) or cat.needs == nil or cat.skills == nil) then return false end
    if cat.semanticStats ~= nil and not statMap(cat.semanticStats) then return false end
    if cat.phase == "choose" then
        if cat.xp ~= 120 or not validChoice(cat, legacy) then return false end
    elseif cat.phase ~= "care" or cat.xp == 120 or cat.boomId ~= nil or cat.boomOptions ~= nil or cat.boomRecord ~= nil then
        return false
    end
    if cat.needs ~= nil then
        if not array(cat.needs, 4, 4) then return false end
        for _, need in cat.needs do
            if not bounded(need, 0, 100) then return false end
        end
    end
    if cat.skills ~= nil then
        if not array(cat.skills, 3, 32) then return false end
        for _, skill in cat.skills do
            if not boolean(skill) then return false end
        end
    end
    for _, field in BOOLEAN_CAT_FIELDS do
        if cat[field] ~= nil and not boolean(cat[field]) then return false end
    end
    if cat.points ~= nil and not integer(cat.points, 0, 3) then return false end
    if cat.careCount ~= nil and not integer(cat.careCount, 0, MAX_REVISION) then return false end
    if cat.careKinds ~= nil and not integer(cat.careKinds, 0, 63) then return false end
    if cat.varietyKinds ~= nil and not integer(cat.varietyKinds, 0, 63) then return false end
    if cat.progressRequests ~= nil then
        if not dictionary(cat.progressRequests) then return false end
        for requestId, accepted in cat.progressRequests do
            if accepted ~= true or not text(requestId, 80) then return false end
        end
    end
    if cat.skillIds ~= nil and not dictionary(cat.skillIds, boolean) then return false end
    if profile.owned ~= nil and not dictionary(profile.owned, boolean) then return false end
    if profile.boomHistory ~= nil and not history(profile.boomHistory, false) then return false end
    local family = profile.family
    if family ~= nil then
        if type(family) ~= "table" or not text(family.familyId, 128) then return false end
        if family.nextCat ~= nil and not integer(family.nextCat, 0, MAX_REVISION) then return false end
        if family.nextBoom ~= nil and not integer(family.nextBoom, 0, MAX_REVISION) then return false end
        if family.lineage ~= nil and not history(family.lineage, true) then return false end
        if (not legacy or family.activeCatId ~= nil) and family.activeCatId ~= cat.catId then return false end
        if family.lineageSummary ~= nil then
            local summary = family.lineageSummary
            if not dictionary(summary) then return false end
            for _, field in {"total", "selected", "notSelected"} do
                if not integer(summary[field], 0, MAX_REVISION) then return false end
            end
        end
    end
    local inventory = profile.inventory
    if inventory ~= nil then
        if type(inventory) ~= "table" or not dictionary(inventory.owned, boolean) or not dictionary(inventory.layout, function(item)
            return text(item, 128)
        end) then return false end
        if inventory.effectsApplied ~= nil and not dictionary(inventory.effectsApplied, boolean) then return false end
        if inventory.layoutRevision ~= nil and not integer(inventory.layoutRevision, 0, MAX_REVISION) then return false end
        if inventory.processed ~= nil and not dictionary(inventory.processed) then return false end
        if inventory.requestOrder ~= nil then
            if not array(inventory.requestOrder, 0, 32) then return false end
            for _, requestId in inventory.requestOrder do
                if not text(requestId, 80) then return false end
            end
        end
    end
    if profile.ftue ~= nil then
        local ftue = profile.ftue
        if type(ftue) ~= "table" or not text(ftue.step, 32) or not dictionary(ftue.completed, boolean) then return false end
    end
    if profile.preferences ~= nil and not dictionary(profile.preferences, boolean) then return false end
    if profile.entitlements ~= nil and not dictionary(profile.entitlements, boolean) then return false end
    if profile.cosmetic ~= nil and not text(profile.cosmetic, 128) then return false end
    if profile.entitlementLedger ~= nil then
        if not dictionary(profile.entitlementLedger) then return false end
        for itemId, grant in profile.entitlementLedger do
            if type(grant) ~= "table" or grant.itemId ~= itemId or grant.grantState ~= "granted"
                or not text(grant.source, 64) or not finite(grant.grantedAt) then return false end
        end
    end
    if profile.receiptLedger ~= nil then
        if not dictionary(profile.receiptLedger) then return false end
        for purchaseId, grant in profile.receiptLedger do
            if type(grant) ~= "table" or grant.purchaseId ~= purchaseId or grant.grantState ~= "granted"
                or not integer(grant.productId, 1, 9007199254740991) or not text(grant.itemId, 128)
                or not finite(grant.grantedAt) then return false end
        end
    end
    return true
end

function Save.validateProfile(profile)
    local serializable = dataTree(profile, 16, false)
    return serializable and validProfile(profile, false)
end

function Save.validateEnvelope(record)
    if type(record) ~= "table" or not text(record.token, 128) or type(record.data) ~= "table" then
        return false, "INVALID_ENVELOPE"
    end
    local legacy = record.version == 1
    if not legacy and (record.version ~= Save.version or not integer(record.revision, 0, MAX_REVISION) or not finite(record.updatedAt)) then
        return false, "INCOMPATIBLE"
    end
    local fields = if legacy then V1_FIELDS else V2_FIELDS
    for key in record do
        if not fields[key] then return false, "INVALID_ENVELOPE" end
    end
    if not dataTree(record.data, 16, false) or not validProfile(record.data, legacy) then return false, "INVALID_PROFILE" end
    return true, if legacy then "LEGACY" else "CURRENT"
end

function Save.validate(record)
    local ok = Save.validateEnvelope(record)
    return ok
end

function Save.migrate(profile, Rules, familyId)
    local valid, detached = dataTree(profile, 16, true)
    if not valid or not validProfile(detached, true) then return nil, "INVALID_PROFILE" end
    local migrator = if type(Rules) == "function" then Rules else if type(Rules) == "table" then Rules.migrate else nil
    if type(migrator) == "function" then
        local ok, result = pcall(migrator, detached, familyId)
        if not ok then return nil, "INVALID_PROFILE" end
        detached = result
    end
    if not Save.validateProfile(detached) then return nil, "INVALID_PROFILE" end
    return detached
end

local function validStore(store)
    if typeof(store) == "Instance" then return store:IsA("DataStore") end
    return type(store) == "table" and type(store.GetAsync) == "function" and type(store.UpdateAsync) == "function"
end

local function legacyFamilyId(token)
    -- Local deterministic identity for pre-family saves; unrelated to the player key.
    local hash = 17
    for index = 1, #token do hash = (hash * 31 + string.byte(token, index)) % MAX_REVISION end
    return "legacy-family-" .. hash
end

function Save.open(store, key, newProfile, migrator)
    if not validStore(store) or not text(key, 50) or type(newProfile) ~= "function" then return nil, "INVALID_INPUT" end
    local ok, record = pcall(store.GetAsync, store, key)
    if not ok then return nil, "UNAVAILABLE" end
    local profile, version, token, familyId
    local revision = 0
    if record ~= nil then
        local valid, reason = Save.validateEnvelope(record)
        if not valid then return nil, reason end
        profile, version, token = record.data, record.version, record.token
        if version == Save.version then revision = record.revision else familyId = legacyFamilyId(token) end
    else
        ok, profile = pcall(newProfile)
        if not ok or not Save.validateProfile(profile) then return nil, "INVALID_PROFILE" end
    end
    local migrated, reason = Save.migrate(profile, migrator, familyId)
    if not migrated then return nil, reason end
    return {
        store = store,
        key = key,
        token = token,
        revision = revision,
        commandRevision = revision,
        persistedRevision = revision,
        profile = migrated,
        migrated = version ~= Save.version,
        _storedVersion = version,
    }
end

function Save.write(session, token, snapshot, clock)
    if type(session) ~= "table" or not validStore(session.store) or not text(session.key, 50) or not text(token, 128) then
        return false, "INVALID_INPUT"
    end
    local expectedVersion, expectedRevision, expectedToken = session._storedVersion, session.persistedRevision, session.token
    if not integer(expectedRevision, 0, MAX_REVISION) then return false, "INVALID_INPUT" end
    local pending = session._pendingWrite
    local repeatWrite = session._lastWriteToken == token
    if pending and pending.token ~= token then return false, "CONFLICT" end
    if not pending and not repeatWrite then
        if expectedToken == token then return false, "CONFLICT" end
        if expectedRevision == MAX_REVISION then return false, "INCOMPATIBLE" end
        local valid, detached = dataTree(snapshot, 16, true)
        if not valid or not validProfile(detached, false) then return false, "INVALID_INPUT" end
        local okClock, now = pcall(clock or os.time)
        if not okClock or not finite(now) then return false, "INVALID_INPUT" end
        pending = {version = Save.version, revision = expectedRevision + 1, token = token, updatedAt = now, data = detached}
        session._pendingWrite = pending
    end

    local reason, alreadyStored
    local ok, result = pcall(session.store.UpdateAsync, session.store, session.key, function(old, keyInfo)
        reason, alreadyStored = nil, nil -- Roblox may re-run the transform on a newer value.
        if old ~= nil then
            local valid, invalidReason = Save.validateEnvelope(old)
            if not valid then reason = invalidReason return nil end
            if old.version == Save.version and old.token == token then
                local sameCommit = if repeatWrite then old.revision == expectedRevision
                    else old.revision == pending.revision and old.updatedAt == pending.updatedAt and sameValue(old.data, pending.data)
                if sameCommit then alreadyStored = old else reason = "CONFLICT" end
                return nil -- Do not create a new DataStore version merely to acknowledge a retry.
            end
            local revision = if old.version == Save.version then old.revision else 0
            if repeatWrite or old.version ~= expectedVersion or revision ~= expectedRevision or old.token ~= expectedToken then
                reason = "CONFLICT"
                return nil
            end
        elseif expectedVersion ~= nil then
            reason = "CONFLICT"
            return nil
        end
        -- Preserve any existing key metadata and associated users on a successful write.
        if keyInfo then return pending, keyInfo:GetUserIds(), keyInfo:GetMetadata() end
        return pending
    end)
    if not ok then return false, "UNAVAILABLE" end
    if reason then
        session._pendingWrite = nil
        return false, reason
    end
    local committed = alreadyStored or result
    local revision = if repeatWrite then expectedRevision else pending.revision
    if type(committed) ~= "table" or committed.version ~= Save.version or committed.token ~= token or committed.revision ~= revision then
        return false, "UNAVAILABLE"
    end
    session.token = token
    session.persistedRevision = revision
    session._storedVersion = Save.version
    session._lastWriteToken = token
    session._pendingWrite = nil
    session.migrated = false
    return true, "ok"
end

return Save