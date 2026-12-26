-- One in-flight intent across every input surface. Only a correlated reply can
-- complete it; pushed snapshots can refresh the UI but never replay a reaction.
local Session = {}
Session.__index = Session

function Session.new()
    return setmetatable({sequence = 0}, Session)
end

function Session:begin(action, input)
    if self.pending then return nil, "PENDING" end
    local profile = self.profile
    if action ~= "sync" then
        if not profile or self.revision == nil or self.needsSync then return nil, "SYNC_REQUIRED" end
        local phase = profile.cat.phase
        if action == "pick" then
            if phase ~= "choose" then return nil, "INVALID_PHASE" end
        elseif phase ~= "care" and action ~= "tutorial" and action ~= "preferences" then
            return nil, "INVALID_PHASE"
        end
    end
    self.sequence += 1
    local command = {
        protocolVersion = 2,
        requestId = tostring(self.sequence),
        action = action,
        input = input,
        generation = if action ~= "sync" then profile.cat.generation else nil,
        expectedRevision = if action ~= "sync" then self.revision else nil,
    }
    self.pending = command
    return command
end

function Session:timeout(requestId)
    if not self.pending or self.pending.requestId ~= requestId then return false end
    self.pending = nil
    -- A mutation may already have committed. Reconcile, never resend it blindly.
    self.needsSync = true
    return true
end

function Session:receive(profile, response)
    local command = self.pending
    if not command or not response or response.requestId ~= command.requestId then command = nil end
    if command then self.pending = nil end
    local revision = response and response.revision
    local fresh = profile and profile.cat and type(revision) == "number" and (self.revision == nil or revision >= self.revision)
    if fresh then
        self.profile = profile
        self.revision = revision
        if command and command.action == "sync" and response.status == "OK" then self.needsSync = false end
    end
    return command, fresh == true
end

return Session
