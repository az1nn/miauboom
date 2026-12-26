-- Roblox-free village orchestration; identity and profiles come only from the
-- registered server session. There are no offline or publicly published visits.
-- Only canInteract may yield; world, handle, clock and delivery adapters are synchronous.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Policy = require(if shared then shared.VisitPolicy else "../shared/VisitPolicy")
local Coop = require(if shared then shared.CoopActivity else "../shared/CoopActivity")

local Village = {}
Village.__index = Village

local DEFAULT_TTL = 300
local MAX_CAPACITY = 8 -- candidate local budget, not a validated release limit
local REQUEST_WINDOW = 10
local REQUEST_BUDGET = 24
local REQUEST_HISTORY = 128
local REACTION_INTERVAL = 2

local fields = {
    list = {}, optIn = {enabled = true}, effects = {enabled = true}, request = {targetHandle = true},
    approve = {visitId = true}, revoke = {visitId = true}, leave = {visitId = true},
    view = {visitId = true}, react = {visitId = true, reaction = true}, help = {visitId = true},
}

local function finite(value)
    return type(value) == "number" and value > -math.huge and value < math.huge
end

local function validToken(value, limit)
    return type(value) == "string" and #value > 0 and #value <= limit and not value:find("%c")
end

local function validInput(input)
    if type(input) ~= "table" or type(input.operation) ~= "string" then return false end
    local allowed = fields[input.operation]
    if not allowed then return false end
    for key in input do
        if key ~= "operation" and not allowed[key] then return false end
    end
    return (not allowed.enabled or type(input.enabled) == "boolean")
        and (not allowed.targetHandle or validToken(input.targetHandle, 80))
        and (not allowed.visitId or validToken(input.visitId, 80))
        and (not allowed.reaction or type(input.reaction) == "string" and Policy.reactions[input.reaction] == true)
end

local function fallback(reason)
    return false, reason, {mode = "solo", reason = reason}
end

local function response(operation)
    return {mode = "village", operation = operation}
end

local function effectsEnabled(record)
    local preferences = record.session.profile.preferences
    return record.effectsEnabled == true and not (type(preferences) == "table" and preferences.reducedMotion == true)
end

local function describe(visit, participant)
    return {
        visitId = visit.id,
        role = if participant == visit.owner then "owner" else "visitor",
        state = visit.state,
        expiresAt = visit.expiresAt,
    }
end

function Village.new(deps)
    deps = deps or {}
    return setmetatable({
        _flags = deps.flags or {},
        _clock = deps.clock or os.clock,
        _newHandle = deps.newHandle,
        _canInteract = deps.canInteract,
        _sendCallback = deps.send,
        _rewardCallback = deps.onReward,
        _world = deps.world,
        _ttl = if finite(deps.ttl) then math.clamp(math.floor(deps.ttl), 1, 3600) else DEFAULT_TTL,
        _capacity = if finite(deps.capacity) then math.clamp(math.floor(deps.capacity), 1, MAX_CAPACITY) else MAX_CAPACITY,
        _slots = {}, _sessions = {}, _users = {}, _sessionIds = {}, _targets = {}, _visits = {},
        _handleSequence = 0,
    }, Village)
end

function Village:_now()
    local now = self._clock()
    return if finite(now) then now else nil
end

function Village:_handle()
    if type(self._newHandle) ~= "function" then return nil end
    local ok, token = pcall(self._newHandle)
    if not ok or not validToken(token, 56) then return nil end
    -- Never reuse a handle, even if the entropy source accidentally repeats.
    self._handleSequence += 1
    return token .. "-" .. tostring(self._handleSequence)
end

function Village:_worldCall(operation, ...)
    if not self._world then return true end
    local method = self._world[operation]
    if type(method) ~= "function" then return false end
    local ok, accepted = pcall(method, self._world, ...)
    return ok and accepted == true
end

function Village:_current(record)
    local session = record.session
    return self._sessions[session] == record and not session.failed and not session.closing and session.userId == record.userId
        and session.sessionId == record.sessionId and Policy.generation(session.profile) ~= nil
end

function Village:_send(record, result)
    if self:_current(record) and type(self._sendCallback) == "function" then
        pcall(self._sendCallback, record.session, result)
    end
end

function Village:join(session)
    if self._flags.visits ~= true then return fallback("UNAVAILABLE") end
    if type(session) ~= "table" or not finite(session.userId) or session.userId % 1 ~= 0 or session.userId == 0
        or not validToken(session.sessionId, 120) or session.failed or session.closing or not Policy.generation(session.profile) then
        return fallback("UNAVAILABLE")
    end
    local previous = self._sessions[session]
    if previous then return true, {mode = "village", plotHandle = previous.handle, slot = previous.slot} end
    if self._users[session.userId] or self._sessionIds[session.sessionId] then return fallback("UNAVAILABLE") end
    local slot
    for index = 1, self._capacity do
        if not self._slots[index] then slot = index; break end
    end
    if not slot then return fallback("UNAVAILABLE") end
    local handle = self:_handle()
    if not handle then return fallback("UNAVAILABLE") end
    local record = {
        session = session, userId = session.userId, sessionId = session.sessionId, handle = handle, slot = slot,
        seen = {}, order = {}, historyIndex = 0,
    }
    if not self:_worldCall("assign", session, slot) then
        self:_worldCall("release", session, slot)
        return fallback("UNAVAILABLE")
    end
    self._slots[slot] = record
    self._sessions[session] = record
    self._users[record.userId] = record
    self._sessionIds[record.sessionId] = record
    return true, {mode = "village", plotHandle = handle, slot = slot}
end

function Village:_finish(visit, reason, operation, requester)
    self._visits[visit.id] = nil
    visit.visitor.outgoing = nil
    if visit.state == "active" and self:_current(visit.visitor) then
        self:_worldCall("returnHome", visit.visitor.session, visit.visitor.slot)
    end
    local function ended(participant)
        local summary = describe(visit, participant)
        summary.state = "ended"
        return {
            mode = if participant == visit.visitor then "solo" else "village",
            operation = operation, reason = reason, visit = summary,
        }
    end
    if requester ~= visit.owner then self:_send(visit.owner, ended(visit.owner)) end
    if requester ~= visit.visitor then self:_send(visit.visitor, ended(visit.visitor)) end
    return if requester then ended(requester) else nil
end

function Village:_unpublish(record, reason, operation)
    if record.targetHandle then self._targets[record.targetHandle] = nil end
    record.targetHandle = nil
    for _, visit in self._visits do
        if visit.owner == record or visit.visitor == record then self:_finish(visit, reason, operation, record) end
    end
    -- Cancels requests whose native policy check began before opt-out.
    record.consentRevision = (record.consentRevision or 0) + 1
end

function Village:leave(session)
    local record = self._sessions[session]
    if not record then return true end
    self._sessions[session] = nil
    self._slots[record.slot] = nil
    self._users[record.userId] = nil
    self._sessionIds[record.sessionId] = nil
    self:_unpublish(record, "DISCONNECTED", "leave")
    self:_worldCall("release", session, record.slot)
    return true
end

function Village:_visitCurrent(visit, now)
    return now ~= nil and self._flags.visits == true and self._visits[visit.id] == visit and now < visit.expiresAt
        and self:_current(visit.owner) and self:_current(visit.visitor) and visit.owner.targetHandle == visit.targetHandle
        and Policy.generation(visit.owner.session.profile) == visit.ownerGeneration
        and Policy.generation(visit.visitor.session.profile) == visit.visitorGeneration
end

function Village:sweep()
    local now = self:_now()
    if self._flags.visits ~= true or not now then
        for session in self._sessions do self:leave(session) end
        return
    end
    for session, record in self._sessions do
        if not self:_current(record) then self:leave(session) end
    end
    for _, visit in self._visits do
        if not self:_visitCurrent(visit, now) then
            self:_finish(visit, if now >= visit.expiresAt then "EXPIRED" else "UNAVAILABLE", "leave")
        end
    end
end

function Village:_permitted(owner, visitor, target)
    if not self:_targetCurrent(owner, visitor, target) or type(self._canInteract) ~= "function" then return false end
    local ok, allowed = pcall(self._canInteract, owner.session, visitor.session)
    -- Roblox policy calls yield; both original session/consent bindings must
    -- still be current rather than those of a replacement player/session.
    return ok and allowed == true and self:_targetCurrent(owner, visitor, target)
end

function Village:_targetCurrent(owner, visitor, target)
    return self._flags.visits == true and owner.targetHandle == target and self._targets[target] == owner
        and self:_current(owner) and self:_current(visitor)
        and Policy.canVisit(owner.userId, visitor.userId, "friends", self._flags)
end

function Village:_list(record)
    local plots, checkedVisits, checkedTargets = {}, {}, {}
    for _, visit in self._visits do
        if visit.owner == record or visit.visitor == record then table.insert(checkedVisits, visit) end
    end
    for _, visit in checkedVisits do
        if self:_visitCurrent(visit, self:_now()) then
            local allowed = self:_permitted(visit.owner, visit.visitor, visit.targetHandle)
            if record == visit.visitor then checkedTargets[visit.targetHandle] = allowed end
            if not allowed and self._visits[visit.id] == visit then self:_finish(visit, "UNAVAILABLE", "leave") end
        end
    end
    for slot = 1, self._capacity do
        local owner = self._slots[slot]
        if owner and owner ~= record and owner.targetHandle then
            local target = owner.targetHandle
            local allowed = checkedTargets[target]
            if allowed == nil then allowed = self:_permitted(owner, record, target) end
            if allowed then table.insert(plots, {targetHandle = target, slot = slot}) end
        end
    end
    self:sweep()
    if not self:_current(record) then return fallback("UNAVAILABLE") end
    for i = #plots, 1, -1 do
        if not self._targets[plots[i].targetHandle] then table.remove(plots, i) end
    end
    local visits, now = {}, self:_now()
    for _, visit in checkedVisits do
        if self:_visitCurrent(visit, now) then table.insert(visits, describe(visit, record)) end
    end
    local result = response("list")
    result.plotHandle = record.handle
    result.slot = record.slot
    result.optedIn = record.targetHandle ~= nil
    result.effectsEnabled = effectsEnabled(record)
    result.plots = plots
    result.visits = visits
    return true, result
end

function Village:_request(visitor, target)
    local owner = self._targets[target]
    local revision = visitor.consentRevision
    local visitorGeneration = Policy.generation(visitor.session.profile)
    if not owner then return fallback("NOT_AUTHORIZED") end
    local ownerGeneration = Policy.generation(owner.session.profile)
    if not self:_permitted(owner, visitor, target) then
        local existing = visitor.outgoing
        if existing and existing.targetHandle == target then self:_finish(existing, "UNAVAILABLE", "leave") end
        return fallback("NOT_AUTHORIZED")
    end
    self:sweep()
    if not self:_targetCurrent(owner, visitor, target) or revision ~= visitor.consentRevision
        or visitorGeneration ~= Policy.generation(visitor.session.profile) or ownerGeneration ~= Policy.generation(owner.session.profile) then
        return fallback("NOT_AUTHORIZED")
    end
    if visitor.outgoing then
        if visitor.outgoing.owner ~= owner then return false, "CONFLICT" end
        local result = response("request")
        result.visit = describe(visitor.outgoing, visitor)
        return true, result
    end
    local id, now = self:_handle(), self:_now()
    if not id or not now then return fallback("UNAVAILABLE") end
    local visit = {
        id = id, owner = owner, visitor = visitor, state = "pending", expiresAt = now + self._ttl,
        targetHandle = target, ownerGeneration = ownerGeneration, visitorGeneration = visitorGeneration,
    }
    self._visits[id] = visit
    visitor.outgoing = visit
    local notice = response("request")
    notice.visit = describe(visit, owner)
    self:_send(owner, notice)
    local result = response("request")
    result.visit = describe(visit, visitor)
    return true, result
end

function Village:_visitOperation(record, input)
    local operation = input.operation
    local visit = self._visits[input.visitId]
    if not visit or (record ~= visit.owner and record ~= visit.visitor) then return fallback("NOT_AUTHORIZED") end
    local isOwner = record == visit.owner
    if (operation == "approve" or operation == "revoke") and not isOwner then return fallback("NOT_AUTHORIZED") end
    if (operation == "leave" or operation == "view" or operation == "help") and isOwner then return fallback("NOT_AUTHORIZED") end
    if operation == "leave" or operation == "revoke" then
        return true, self:_finish(visit, if isOwner then "REVOKED" else "LEFT", operation, record)
    end
    if operation ~= "approve" and visit.state ~= "active" then return fallback("NOT_AUTHORIZED") end
    local allowed = self:_permitted(visit.owner, visit.visitor, visit.targetHandle)
    local now = self:_now()
    if not self:_visitCurrent(visit, now) or not allowed then
        if self._visits[visit.id] == visit then self:_finish(visit, "UNAVAILABLE", "leave") end
        return fallback("NOT_AUTHORIZED")
    end
    local result = response(operation)
    if operation == "approve" and visit.state == "pending" then
        if not self:_worldCall("visit", visit.visitor.session, visit.owner.slot) then
            self:_worldCall("returnHome", visit.visitor.session, visit.visitor.slot)
            self:_finish(visit, "UNAVAILABLE", "leave", record)
            return fallback("UNAVAILABLE")
        end
        visit.state = "active"
        visit.expiresAt = now + self._ttl
        local notice = response(operation)
        notice.visit = describe(visit, visit.visitor)
        self:_send(visit.visitor, notice)
    elseif operation == "view" then
        result.projection = Policy.projection(visit.owner.session.profile, effectsEnabled(record))
    elseif operation == "react" then
        if record.lastReaction and now - record.lastReaction < REACTION_INTERVAL then return false, "RATE_LIMITED" end
        record.lastReaction = now
        result.reaction = input.reaction
        local other = if isOwner then visit.visitor else visit.owner
        local notice = response(operation)
        notice.visit = describe(visit, other)
        notice.reaction = input.reaction
        self:_send(other, notice)
    elseif operation == "help" then
        local hostSession, visitorSession = visit.owner.session, visit.visitor.session
        if hostSession.committing or hostSession.premiumWriting or hostSession.commandBusy
            or visitorSession.committing or visitorSession.premiumWriting then
            return false, "UNAVAILABLE"
        end
        local granted, reward = Coop.grant(hostSession.profile, visitorSession.profile, visit.ownerGeneration, visit.visitorGeneration)
        if not granted then return false, reward end
        result.reward = reward
        if type(self._rewardCallback) == "function" then
            pcall(self._rewardCallback, hostSession, "owner")
            pcall(self._rewardCallback, visitorSession, "visitor")
        end
    end
    result.visit = describe(visit, record)
    return true, result
end

-- Main calls this after a newly confirmed owner BOOM, never from a client intent.
function Village:ownerBoom(session)
    self:sweep()
    local owner = self._sessions[session]
    if not owner or not owner.targetHandle then return end
    local cat = session.profile.cat
    local boomId = cat.boomId
    if cat.phase ~= "choose" or not validToken(boomId, 128) or owner.lastBoomId == boomId then return end
    owner.lastBoomId = boomId
    local observers = {}
    for _, visit in self._visits do
        if visit.owner == owner and visit.state == "active" and effectsEnabled(visit.visitor) then
            table.insert(observers, visit)
        end
    end
    for _, visit in observers do
        if self:_visitCurrent(visit, self:_now()) then
            local allowed = self:_permitted(owner, visit.visitor, visit.targetHandle)
            if not allowed then
                if self._visits[visit.id] == visit then self:_finish(visit, "UNAVAILABLE", "leave") end
            elseif self:_visitCurrent(visit, self:_now()) and session.profile.cat.phase == "choose"
                and session.profile.cat.boomId == boomId and effectsEnabled(visit.visitor) then
                local cue = response("boom")
                cue.visit = describe(visit, visit.visitor)
                self:_send(visit.visitor, cue)
            end
        end
    end
end

function Village:_dispatch(record, input)
    local operation = input.operation
    if operation == "list" then return self:_list(record) end
    if operation == "request" then return self:_request(record, input.targetHandle) end
    if operation == "effects" then
        record.effectsEnabled = input.enabled
        local result = response(operation)
        result.effectsEnabled = effectsEnabled(record)
        return true, result
    end
    if operation ~= "optIn" then return self:_visitOperation(record, input) end
    if input.enabled then
        if not record.targetHandle then
            local target = self:_handle()
            if not target then return fallback("UNAVAILABLE") end
            record.targetHandle = target
            self._targets[target] = record
        end
    else
        self:_unpublish(record, "REVOKED", "revoke")
    end
    local result = response(operation)
    if not input.enabled then result.mode = "solo" end
    result.optedIn = input.enabled
    result.plotHandle = record.handle
    result.slot = record.slot
    return true, result
end

function Village:handle(session, input, requestId)
    if self._flags.visits ~= true then return fallback("UNAVAILABLE") end
    if not validInput(input) or not validToken(requestId, 80) then return false, "INVALID_INPUT" end
    self:sweep()
    local record = self._sessions[session]
    if not record then return fallback("UNAVAILABLE") end
    local operation = input.operation
    local terminal = operation == "revoke" or operation == "leave"
    local ending = terminal or ((operation == "optIn" or operation == "effects") and not input.enabled)
    local previous = record.seen[requestId]
    if previous then
        if terminal and previous.result and previous.operation == operation and previous.visitId == input.visitId then
            return true, previous.result
        end
        return false, "CONFLICT"
    end
    -- Cleanup remains possible while a policy call is in flight or a client is rate limited.
    if not ending then
        if record.busy then return false, "RATE_LIMITED" end
        local now = self:_now()
        if not now then return fallback("UNAVAILABLE") end
        if not record.windowStart or now - record.windowStart >= REQUEST_WINDOW then
            record.windowStart, record.windowCount = now, 0
        end
        if record.windowCount >= REQUEST_BUDGET then return false, "RATE_LIMITED" end
        record.windowCount += 1
        record.busy = true
    end
    local index = record.historyIndex % REQUEST_HISTORY + 1
    record.historyIndex = index
    local evicted = record.order[index]
    if evicted then record.seen[evicted] = nil end
    local entry = {}
    record.order[index] = requestId
    record.seen[requestId] = entry
    local ok, result, solo = self:_dispatch(record, input)
    if not ending then record.busy = false end
    if terminal and ok then
        entry.operation, entry.visitId, entry.result = operation, input.visitId, result
    end
    return ok, result, solo
end

return Village
