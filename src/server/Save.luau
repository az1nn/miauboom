-- Versioned DataStore adapter. Reads v1, writes v2, and never invents a profile on failure.
local Save = {}
Save.version = 2
Save.maxHistory = 50
Save.maxCollection = 1000

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function integer(value, min, max)
    return finite(value) and value % 1 == 0 and value >= min and value <= max
end

local function validStats(stats)
    if type(stats) ~= "table" then return false end
    if type(stats.strength) == "number" then
        for _, key in ipairs({"strength", "luck", "affection", "agility", "intelligence"}) do
            if not integer(stats[key], 1, 10) then return false end
        end
        return true
    end
    if #stats < 3 then return false end
    for i = 1, 3 do
        if not integer(stats[i], 1, 10) then return false end
    end
    return true
end

local function validHistory(value)
    return type(value) ~= "table" or #value <= Save.maxHistory
end

local function validProfile(profile)
    if type(profile) ~= "table" or not finite(profile.coins) or profile.coins < 0 or profile.coins > 100000000 then
        return false
    end
    if type(profile.cat) ~= "table" then return false end
    local cat = profile.cat
    if not integer(cat.generation, 1, 1000000) then return false end
    if not finite(cat.xp) or cat.xp < 0 or cat.xp > 120 then return false end
    if not validStats(cat.stats) then return false end
    if cat.phase ~= "care" and cat.phase ~= "choose" then return false end
    if type(cat.needs) == "table" then
        if #cat.needs > 8 then return false end
        for _, need in ipairs(cat.needs) do
            if not finite(need) or need < 0 or need > 100 then return false end
        end
    end
    if type(cat.skills) == "table" and #cat.skills > 32 then return false end
    if cat.phase == "choose" and (type(cat.boomId) ~= "string" or #cat.boomId > 128 or type(cat.boomOptions) ~= "table" or #cat.boomOptions ~= 2) then
        return false
    end
    if not validHistory(profile.boomHistory) or (profile.family and not validHistory(profile.family.lineage)) then return false end
    if type(profile.inventory) == "table" then
        if type(profile.inventory.owned) ~= "table" or type(profile.inventory.layout) ~= "table" then return false end
    end
    return true
end

function Save.validateProfile(profile)
    return validProfile(profile)
end

function Save.validateEnvelope(record)
    if type(record) ~= "table" or type(record.token) ~= "string" or type(record.data) ~= "table" then
        return false, "INVALID_ENVELOPE"
    end
    local fields = if record.version == 1
        then {version = true, token = true, data = true}
        else {version = true, revision = true, token = true, updatedAt = true, data = true}
    for key in record do
        if type(key) ~= "string" or not fields[key] then return false, "INVALID_ENVELOPE" end
    end
    if record.version == 1 then
        if not validProfile(record.data) then return false, "INVALID_PROFILE" end
        return true, "LEGACY"
    end
    if record.version ~= Save.version or not integer(record.revision, 0, 2147483647) or not finite(record.updatedAt) or not validProfile(record.data) then
        return false, "INCOMPATIBLE"
    end
    return true, "CURRENT"
end

function Save.validate(record)
    local ok = Save.validateEnvelope(record)
    return ok
end

function Save.migrate(profile, Rules)
    if type(profile) ~= "table" then return nil, "INVALID_PROFILE" end
    local migrator = if type(Rules) == "function" then Rules else if type(Rules) == "table" then Rules.migrate else nil
    if type(migrator) == "function" then
        local ok, result = pcall(migrator, profile)
        if not ok or type(result) ~= "table" then return nil, "INVALID_PROFILE" end
        profile = result
    end
    if not validProfile(profile) then return nil, "INVALID_PROFILE" end
    return profile
end

function Save.open(store, key, newProfile, migrator)
    if type(store) ~= "table" or type(key) ~= "string" or type(newProfile) ~= "function" then
        return nil, "INVALID_INPUT"
    end
    local ok, record = pcall(function() return store:GetAsync(key) end)
    if not ok then return nil, "UNAVAILABLE" end
    local profile
    local revision = 0
    local token
    local migrated = false
    if record ~= nil then
        local valid, reason = Save.validateEnvelope(record)
        if not valid then return nil, reason end
        local migratedProfile, migrateReason = Save.migrate(record.data, migrator)
        if not migratedProfile then return nil, migrateReason end
        profile = migratedProfile
        token = record.token
        revision = if record.version == Save.version then record.revision else 0
        migrated = record.version ~= Save.version
    else
        local okNew, new = pcall(newProfile)
        if not okNew or not validProfile(new) then return nil, "INVALID_PROFILE" end
        profile = new
        migrated = true
    end
    return {
        store = store,
        key = key,
        token = token,
        revision = revision,
        commandRevision = revision,
        persistedRevision = revision,
        profile = profile,
        migrated = migrated,
    }
end

function Save.write(session, token, snapshot, clock)
    if type(session) ~= "table" or type(session.store) ~= "table" or type(session.key) ~= "string" or type(token) ~= "string" or not validProfile(snapshot) then
        return false, "INVALID_INPUT"
    end
    local now = if type(clock) == "function" then clock() else os.time()
    local expectedRevision = session.persistedRevision
    if expectedRevision == nil then expectedRevision = session.revision or 0 end
    local expectedToken = session.token
    local result
    local ok, err = pcall(function()
        result = session.store:UpdateAsync(session.key, function(old)
            if old ~= nil then
                local valid, reason = Save.validateEnvelope(old)
                if not valid then return nil, reason end
                local oldRevision = if old.version == Save.version then old.revision else 0
                if oldRevision ~= expectedRevision or (expectedToken ~= nil and old.token ~= expectedToken) then
                    return nil, "CONFLICT"
                end
            elseif expectedRevision ~= 0 or expectedToken ~= nil then
                return nil, "CONFLICT"
            end
            return {version = Save.version, revision = expectedRevision + 1, token = token, updatedAt = now, data = snapshot}
        end)
    end)
    if not ok then return false, "UNAVAILABLE" end
    if type(result) ~= "table" then return false, "CONFLICT" end
    local valid, reason = Save.validateEnvelope(result)
    if not valid or result.token ~= token then return false, reason or "CONFLICT" end
    session.token = token
    session.persistedRevision = result.revision
    if session.commandRevision == nil then session.revision = result.revision end
    session.migrated = false
    return true, "ok"
end

return Save