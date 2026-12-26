-- An asynchronous filter result can only rename the same live cat.
local NameService = {}
NameService.__index = NameService

function NameService.new(filter, isCurrent, clock, studio)
    return setmetatable({filter = filter, isCurrent = isCurrent, clock = clock, studio = studio}, NameService)
end

local function validName(name)
    if type(name) ~= "string" or #name > 64 or not name:find("%S") or name:find("%c") then return false end
    local count = utf8.len(name)
    return count ~= nil and count <= 14
end

function NameService:rename(session, name)
    local cat = session.profile.cat
    if cat.phase ~= "care" then return false, "INVALID_PHASE" end
    if not validName(name) then return false, "INVALID_INPUT" end
    local now = self.clock()
    if session.renameAt and now - session.renameAt < 3 then return false, "RATE_LIMITED" end
    session.renameAt = now
    if self.studio then
        cat.name = name
        return true, "Nome local do teste."
    end
    local ok, filtered = pcall(self.filter, session, name)
    if not self.isCurrent(session) or session.profile.cat ~= cat or cat.phase ~= "care" then
        return false, "STALE_GENERATION"
    end
    if not ok or not validName(filtered) or filtered:find("#", 1, true) then return false, "UNAVAILABLE" end
    cat.name, cat.filteredName = filtered, filtered
    return true, "Nome atualizado!"
end

return NameService
