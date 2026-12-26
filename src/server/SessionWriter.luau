local SessionWriter = {}
SessionWriter.__index = SessionWriter

function SessionWriter.new(save, newToken, wait, clock)
    return setmetatable({save = save, newToken = newToken, wait = wait, clock = clock}, SessionWriter)
end

function SessionWriter:persist(session, candidate)
    if not session.store or session.failed then return false, "UNAVAILABLE" end
    if candidate and session.writing then return false, "UNAVAILABLE" end
    while session.writing do self.wait() end
    if session.failed then return false, "UNAVAILABLE" end
    session.writing = true
    local snapshot = candidate or session.profile
    local token = self.newToken()
    local accepted, reason
    for attempt = 1, 3 do
        accepted, reason = self.save.write(session, token, snapshot, self.clock)
        if accepted or reason ~= "UNAVAILABLE" then break end
        if attempt < 3 then self.wait(attempt) end
    end
    session.writing = false
    if not accepted then session.failed = true end
    if session.telemetry then
        session.telemetry:saveResult(if accepted then "ok" elseif reason == "CONFLICT" then "conflict" else "unavailable")
    end
    if accepted then return true, snapshot end
    return false, reason
end

return SessionWriter
