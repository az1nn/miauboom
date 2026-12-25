-- Cada gravação referencia a versão lida. Repetir uma tentativa é idempotente.
local Save = {}
function Save.open(store, key, newProfile)
    local record = store:GetAsync(key)
    if record ~= nil then
        assert(
            record.version == 1 and type(record.token) == "string" and type(record.data) == "table",
            "perfil incompatível"
        )
    end
    return { store = store, key = key, token = record and record.token, profile = if record
        then record.data
        else newProfile() }
end
function Save.write(s, token, snapshot)
    local result = s.store:UpdateAsync(s.key, function(old)
        if old and old.token == token then
            return old
        end
        if (old and old.token) ~= s.token or (old and old.version ~= 1) then
            return nil
        end
        return { version = 1, token = token, data = snapshot }
    end)
    if not result or result.token ~= token then
        return false
    end
    s.token = token
    return true
end
return Save
