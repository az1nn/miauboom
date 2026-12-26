-- Roblox-free visit state machine. Main.server.luau may adapt player/session objects to this API.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local VisitPolicy = require(if shared then shared:WaitForChild("VisitPolicy") else "../shared/VisitPolicy")

local VisitService = {}
VisitService.__index = VisitService

local DEFAULT_TTL = 300
local MAX_TTL = 3600
local MAX_VISITORS = 8

local function validIdentity(value)
    if type(value) == "number" then
        return value == value and value ~= math.huge and value ~= -math.huge and value % 1 == 0 and value >= 1
    end
    return type(value) == "string" and #value > 0 and #value <= 80
end

local function validSessionId(value)
    return type(value) == "string" and #value > 0 and #value <= 120
end

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function copySession(session)
    if not session then return nil end
    return {
        visitId = session.visitId,
        ownerId = session.ownerId,
        visitorId = session.visitorId,
        hostSession = session.hostSession,
        visitorSession = session.visitorSession,
        capability = session.capability,
        permission = session.permission,
        state = session.state,
        expiresAt = session.expiresAt,
        projection = if session.projection then VisitPolicy.sanitize(session.projection) else nil,
        approvedAt = session.approvedAt,
        endedAt = session.endedAt,
        endReason = session.endReason,
    }
end

local function actorParts(actor)
    if type(actor) == "table" then
        return actor.userId or actor.playerId or actor.id, actor.sessionId or actor.session
    end
    return actor, nil
end

function VisitService.new(deps)
    deps = deps or {}
    local flags = deps.flags
    if type(flags) ~= "table" then flags = VisitPolicy.flags end
    local ttl = if finite(deps.ttl) then math.floor(deps.ttl) else DEFAULT_TTL
    ttl = math.max(1, math.min(MAX_TTL, ttl))
    return setmetatable({
        _flags = flags,
        _clock = if type(deps.clock) == "function" then deps.clock else os.clock,
        _ttl = ttl,
        _maxVisitors = if type(deps.maxVisitors) == "number" then math.max(1, math.min(MAX_VISITORS, math.floor(deps.maxVisitors))) else MAX_VISITORS,
        _sessions = {},
        _requests = {},
        _counter = 0,
    }, VisitService)
end

function VisitService:_now()
    local value = self._clock()
    return if finite(value) then value else 0
end

function VisitService:_enabled()
    return self._flags.visits == true
end

function VisitService:_fallback(reason)
    return false, reason or "UNAVAILABLE", {mode = "solo", reason = reason or "UNAVAILABLE"}
end

function VisitService:_newId()
    self._counter += 1
    return "visit-" .. tostring(self._counter)
end

function VisitService:_finish(session, reason)
    if session.state == "ended" then return false end
    session.state = "ended"
    session.endReason = reason or "ENDED"
    session.endedAt = self:_now()
    return true
end

function VisitService:_sweep()
    local now = self:_now()
    for _, session in self._sessions do
        if session.state ~= "ended" and now >= session.expiresAt then
            self:_finish(session, "EXPIRED")
        end
    end
end

function VisitService:sweep()
    self:_sweep()
    return true
end

function VisitService:_get(visitId)
    self:_sweep()
    local session = self._sessions[visitId]
    if type(session) ~= "table" or session.state == "ended" then return nil end
    return session
end

local function parseRequest(ownerId, visitorId, options, visitorSession, permission)
    if type(ownerId) == "table" then
        local request = ownerId
        return request.ownerId, request.visitorId or request.targetUserId,
            request, request.permission or request.visibility or "friends"
    end
    if type(options) == "table" then
        return ownerId, visitorId, options, options.permission or options.visibility or "friends"
    end
    return ownerId, visitorId, {
        hostSession = options,
        visitorSession = visitorSession,
        permission = permission,
    }, permission or "friends"
end

function VisitService:requestVisit(ownerId, visitorId, options, visitorSession, permission)
    ownerId, visitorId, options, permission = parseRequest(ownerId, visitorId, options, visitorSession, permission)
    options = if type(options) == "table" then options else {}
    if not self:_enabled() then return self:_fallback("UNAVAILABLE") end
    local allowed, reason = VisitPolicy.canVisit(ownerId, visitorId, permission, self._flags)
    if not allowed then return self:_fallback(reason) end
    local hostSession = options.hostSession or options.ownerSession
    local guestSession = options.visitorSession or options.guestSession
    if hostSession ~= nil and not validSessionId(hostSession) then return self:_fallback("INVALID_INPUT") end
    if guestSession ~= nil and not validSessionId(guestSession) then return self:_fallback("INVALID_INPUT") end
    local requestId = options.requestId
    if requestId ~= nil and (not validSessionId(requestId)) then return self:_fallback("INVALID_INPUT") end
    self:_sweep()
    if requestId and self._requests[requestId] then
        local existing = self._sessions[self._requests[requestId]]
        if existing and existing.state ~= "ended" then return true, copySession(existing), "REPLAY" end
        return self:_fallback("CONFLICT")
    end
    for _, existing in self._sessions do
        if existing.state ~= "ended" and existing.ownerId == ownerId and existing.visitorId == visitorId then
            if requestId then self._requests[requestId] = existing.visitId end
            return true, copySession(existing), "REPLAY"
        end
    end
    local visitorCount = 0
    for _, existing in self._sessions do
        if existing.state ~= "ended" and existing.ownerId == ownerId then visitorCount += 1 end
    end
    if visitorCount >= self._maxVisitors then return self:_fallback("UNAVAILABLE") end
    local now = self:_now()
    local session = {
        visitId = self:_newId(),
        ownerId = ownerId,
        visitorId = visitorId,
        hostSession = hostSession or "owner:" .. tostring(ownerId),
        visitorSession = guestSession or "visitor:" .. tostring(visitorId),
        capability = options.capability or "view",
        permission = permission,
        state = "pending",
        createdAt = now,
        expiresAt = now + self._ttl,
        projection = nil,
        requestId = requestId,
    }
    if not VisitPolicy.authorizeMutation(session.capability) then return self:_fallback("NOT_AUTHORIZED") end
    self._sessions[session.visitId] = session
    if requestId then self._requests[requestId] = session.visitId end
    return true, copySession(session)
end

function VisitService:approve(visitId, actor, profileOrProjection)
    if not self:_enabled() then return self:_fallback("UNAVAILABLE") end
    if type(visitId) == "table" then
        local request = visitId
        profileOrProjection = request.profile or request.projection or actor
        actor = request.actor or request.ownerId
        visitId = request.visitId or request.id
    end
    local session = self:_get(visitId)
    if not session then return self:_fallback("NOT_AUTHORIZED") end
    local actorId, actorSession = actorParts(actor)
    if actorId ~= session.ownerId and actorSession ~= session.hostSession then return self:_fallback("NOT_AUTHORIZED") end
    if session.state ~= "pending" then return self:_fallback("CONFLICT") end
    local projection = profileOrProjection
    if type(projection) == "table" and type(projection.cat) == "table" then
        projection = VisitPolicy.projection(projection)
    elseif type(projection) == "table" then
        projection = VisitPolicy.sanitize(projection)
    end
    if projection == nil then return self:_fallback("INVALID_INPUT") end
    session.projection = projection
    session.state = "active"
    session.approvedAt = self:_now()
    session.expiresAt = session.approvedAt + self._ttl
    return true, copySession(session)
end

local function resolveSession(service, first, second)
    if type(first) == "table" then
        return first.visitId or first.id, first.actor or first.ownerId or second
    end
    if service._sessions[first] then return first, second end
    if service._sessions[second] then return second, first end
    return first, second
end

function VisitService:revoke(first, second)
    if not self:_enabled() then return self:_fallback("UNAVAILABLE") end
    local visitId, actor = resolveSession(self, first, second)
    local session = self:_get(visitId)
    if not session then return self:_fallback("NOT_AUTHORIZED") end
    local actorId, actorSession = actorParts(actor)
    if actorId ~= session.ownerId and actorSession ~= session.hostSession then return self:_fallback("NOT_AUTHORIZED") end
    self:_finish(session, "REVOKED")
    return true, {mode = "solo", reason = "REVOKED", visitId = session.visitId}
end

function VisitService:leave(first, second)
    if not self:_enabled() then return self:_fallback("UNAVAILABLE") end
    local visitId, actor = resolveSession(self, first, second)
    local session = self:_get(visitId)
    if not session then return self:_fallback("NOT_AUTHORIZED") end
    local actorId, actorSession = actorParts(actor)
    local isParticipant = actorId == session.ownerId or actorId == session.visitorId
        or actorSession == session.hostSession or actorSession == session.visitorSession
    if not isParticipant then return self:_fallback("NOT_AUTHORIZED") end
    self:_finish(session, "LEFT")
    return true, {mode = "solo", reason = "LEFT", visitId = session.visitId}
end

function VisitService:disconnect(sessionId)
    if not self:_enabled() then return true, 0, {mode = "solo", reason = "UNAVAILABLE"} end
    if not validSessionId(sessionId) then return self:_fallback("INVALID_INPUT") end
    self:_sweep()
    local count = 0
    for _, session in self._sessions do
        if session.state ~= "ended" and (session.hostSession == sessionId or session.visitorSession == sessionId) then
            self:_finish(session, "DISCONNECTED")
            count += 1
        end
    end
    return true, count, {mode = "solo", reason = "DISCONNECTED"}
end

function VisitService:get(visitId, actor)
    if not self:_enabled() then return nil, "UNAVAILABLE" end
    local session = self:_get(visitId)
    if not session then return nil, "NOT_AUTHORIZED" end
    if actor ~= nil then
        local actorId, actorSession = actorParts(actor)
        if actorId ~= session.ownerId and actorId ~= session.visitorId and actorSession ~= session.hostSession and actorSession ~= session.visitorSession then
            return nil, "NOT_AUTHORIZED"
        end
    end
    return copySession(session)
end

function VisitService:projection(visitId, actor)
    local session, reason = self:get(visitId, actor)
    if not session then return nil, reason end
    return session.projection
end

VisitService.active = VisitService.get
VisitService.request = VisitService.requestVisit
VisitService.approveVisit = VisitService.approve
VisitService.revokeVisit = VisitService.revoke

function VisitService:canAct(visitId, actor, capability)
    local session, reason = self:get(visitId, actor)
    if not session then return false, reason end
    if capability ~= "view" and capability ~= "predefined_reaction" then return false, "NOT_AUTHORIZED" end
    if capability == "predefined_reaction" and session.capability ~= capability then return false, "NOT_AUTHORIZED" end
    return true
end

function VisitService:handle(session, input)
    if type(session) ~= "table" or type(input) ~= "table" then return false, "INVALID_INPUT" end
    local action = input.action or input.operation
    local actor = session.userId or session.playerId or input.actor
    if action == "request" then return self:requestVisit(input.ownerId, actor, input) end
    if action == "approve" then return self:approve(input.visitId, actor, input.profile or input.projection) end
    if action == "revoke" then return self:revoke(input.visitId, actor) end
    if action == "leave" then return self:leave(input.visitId, actor) end
    return false, "NOT_AUTHORIZED"
end

return VisitService
