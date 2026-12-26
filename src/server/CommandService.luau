-- Roblox-free command boundary. Main.server.luau adapts RemoteEvent/Players to this service.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Protocol = require(if shared then shared:WaitForChild("Protocol") else "../shared/Protocol")
local Transport = require(if shared then shared:WaitForChild("Transport") else "../shared/Transport")

local CommandService = {}
CommandService.__index = CommandService

local reasonByMessage = {
    ["Ação inválida."] = "INVALID_INPUT",
    ["Escolha um filhote."] = "INVALID_PHASE",
    ["Essa escolha já foi feita."] = "CONFLICT",
    ["Faltam moedas. Cuide do gatinho!"] = "INSUFFICIENT_FUNDS",
    ["Você já tem esse item."] = "CONFLICT",
    ["Sem pontos ou atributo no máximo."] = "NOT_ELIGIBLE",
    ["O chão já está limpo."] = "NOT_ELIGIBLE",
    ["Essa necessidade já está satisfeita."] = "NOT_ELIGIBLE",
    ["Limpe a sujeira primeiro."] = "NOT_ELIGIBLE",
    ["Hora de dormir!"] = "NOT_ELIGIBLE",
}

local function now(self)
    return self._clock()
end

local function fallbackRequestId(service, envelope)
    if type(envelope) == "table" and type(envelope.requestId) == "string" then
        return envelope.requestId
    end
    service._legacySequence += 1
    return "legacy-" .. tostring(service._legacySequence)
end

local function reasonFor(value)
    if type(value) == "string" and Protocol.reasons[value] then return value end
    if type(value) == "string" and reasonByMessage[value] then return reasonByMessage[value] end
    return "NOT_ELIGIBLE"
end

function CommandService.new(deps)
    deps = deps or {}
    assert(type(deps.rules) == "table" and type(deps.rules.apply) == "function", "rules required")
    return setmetatable({
        _rules = deps.rules,
        _inventory = deps.inventory,
        _visits = deps.visits,
        _receipts = deps.receipts,
        _clock = if type(deps.clock) == "function" then deps.clock else os.clock,
        _telemetry = deps.telemetry,
        _snapshot = if type(deps.snapshot) == "function" then deps.snapshot else function(profile) return profile end,
        _minInterval = if type(deps.minInterval) == "number" then deps.minInterval else 0.18,
        _legacySequence = 0,
    }, CommandService)
end

function CommandService:_parse(envelope, value, generation)
    if type(envelope) == "table" then
        if envelope.protocolVersion == Protocol.protocolVersion then
            return Protocol.parse(envelope)
        end
        return Transport.parse(envelope)
    end
    local command = Transport.parse(envelope, value, generation)
    if not command then return nil, "INVALID_INPUT" end
    command.requestId = fallbackRequestId(self, envelope)
    command.protocolVersion = Protocol.protocolVersion
    return command, command.requestId
end

function CommandService:_response(command, status, reason, session, snapshot)
    local generation = if session and session.profile and session.profile.cat then session.profile.cat.generation else nil
    local revision = if session then session.commandRevision or session.revision or 0 else nil
    if status == "OK" then
        local response = Protocol.ok(command.requestId, generation, revision, snapshot)
        return response or Protocol.ok(command.requestId, generation, revision, nil)
    end
    local response = Protocol.error(command.requestId, reason or "INVALID_INPUT", generation, revision, snapshot)
    return response or Protocol.error(command.requestId, reason or "INVALID_INPUT", generation, revision, nil)
end

function CommandService:_dispatch(session, command)
    local profile = session.profile
    local action = command.action
    local input = command.input
    if action == "sync" then return true, "OK" end
    if action == "visit" and self._visits and type(self._visits.handle) == "function" then
        return self._visits:handle(session, input)
    end
    if action == "place" and self._inventory and type(self._inventory.place) == "function" then
        return self._inventory.place(profile, input.slot, input.itemId, command.expectedRevision, command.requestId)
    end
    return self._rules.apply(profile, action, input, command.requestId)
end

function CommandService:handle(session, envelope, value, generation)
    if type(session) ~= "table" or type(session.profile) ~= "table" then return nil, "UNAVAILABLE" end
    local command, parseReason = self:_parse(envelope, value, generation)
    local requestId = command and command.requestId or fallbackRequestId(self, envelope)
    if not command then
        return Protocol.error(requestId, reasonFor(parseReason), session.profile.cat and session.profile.cat.generation, session.revision or 0)
    end
    session.requests = session.requests or {}
    session.responses = session.responses or {}
    if session.responses[requestId] then return session.responses[requestId] end
    local current = now(self)
    if session.lastCommandAt and current - session.lastCommandAt < self._minInterval then
        local response = self:_response(command, "REJECTED", "RATE_LIMITED", session)
        session.responses[requestId] = response
        return response
    end
    session.lastCommandAt = current
    if Protocol.seen(session, requestId) then
        return session.responses[requestId] or self:_response(command, "REJECTED", "CONFLICT", session)
    end
    local cat = session.profile.cat
    if command.generation ~= nil and command.generation ~= cat.generation then
        local response = self:_response(command, "REJECTED", "STALE_GENERATION", session)
        session.responses[requestId] = response
        return response
    end
    local currentRevision = session.commandRevision or session.revision or 0
    if command.expectedRevision ~= nil and command.expectedRevision ~= currentRevision then
        local response = self:_response(command, "REJECTED", "STALE_REVISION", session)
        session.responses[requestId] = response
        return response
    end
    if cat.phase == "choose" and command.action ~= "pick" and command.action ~= "sync" then
        local response = self:_response(command, "REJECTED", "INVALID_PHASE", session)
        session.responses[requestId] = response
        return response
    end
    local ok, result = self:_dispatch(session, command)
    if ok then
        if command.action ~= "sync" then
            local nextRevision = (session.commandRevision or session.revision or 0) + 1
            session.commandRevision = nextRevision
            session.revision = nextRevision
        end
        local response = self:_response(command, "OK", nil, session, self._snapshot(session.profile))
        session.responses[requestId] = response
        return response
    end
    local response = self:_response(command, "REJECTED", reasonFor(result), session)
    session.responses[requestId] = response
    if self._telemetry and type(self._telemetry.rejected) == "function" then
        self._telemetry:rejected(reasonFor(result))
    end
    return response
end

return CommandService