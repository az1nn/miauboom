-- DataStore adapter. It validates the envelope before accepting a write and never
-- manufactures a profile when a read is unavailable or incompatible.
local Save = {}
Save.version = 1
Save.maxHistory = 50

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function validProfile(profile)
    if type(profile) ~= "table" or not finite(profile.coins) or profile.coins < 0 or type(profile.cat) ~= "table" then
        return false
    end
    local cat = profile.cat
    if not finite(cat.generation) or cat.generation < 1 or cat.generation % 1 ~= 0 then return false end
    if not finite(cat.xp) or cat.xp < 0 or cat.xp > 120 then return false end
    if type(cat.stats) ~= "table" or #cat.stats < 3 then return false end
    for i = 1, 3 do
        if not finite(cat.stats[i]) or cat.stats[i] < 1 or cat.stats[i] > 10 or cat.stats[i] % 1 ~= 0 then return false end
    end
    if cat.phase ~= "care" and cat.phase ~= "choose" then return false end
    if cat.phase == "choose" and (type(cat.boomId) ~= "string" or type(cat.boomOptions) ~= "table" or #cat.boomOptions ~= 2) then return false end
    return true
end

function Save.validate(record)
    return type(record) == "table"
        and record.version == Save.version
        and type(record.token) == "string"
        and type(record.data) == "table"
        and validProfile(record.data)
end

function Save.migrate(profile, Rules)
    if type(profile) ~= "table" then return nil, "INVALID_PROFILE" end
    if Rules and Rules.migrate then
        local ok, result = pcall(Rules.migrate, profile)
        if not ok then return nil, "INVALID_PROFILE" end
        profile = result
    end
    return profile
end

function Save.open(store, key, newProfile)
    local record = store:GetAsync(key)
    local profile
    if record ~= nil then
        assert(Save.validate(record), "perfil incompatível")
        local migrated, reason = Save.migrate(record.data)
        assert(migrated, reason)
        profile = migrated
    else
        assert(type(newProfile) == "function", "new profile required")
        profile = newProfile()
        assert(validProfile(profile), "perfil inicial inválido")
    end
    return {
        store = store,
        key = key,
        token = if record then record.token else nil,
        profile = profile,
    }
end

function Save.write(s, token, snapshot)
    if type(s) ~= "table" or type(s.store) ~= "table" or type(s.key) ~= "string" or type(token) ~= "string" or not validProfile(snapshot) then
        return false
    end
    local result = s.store:UpdateAsync(s.key, function(old)
        if old and old.token == token then return old end
        if old and (old.version ~= Save.version or old.token ~= s.token) then return nil end
        return {version = Save.version, token = token, data = snapshot}
    end)
    if not result or result.token ~= token or not Save.validate(result) then return false end
    s.token = token
    return true
end

return Save
