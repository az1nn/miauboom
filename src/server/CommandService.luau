-- Roblox-free owner command boundary. RemoteEvent never dispatches directly to game rules.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Protocol = require(if shared then shared.Protocol else "../shared/Protocol")
local Transport = require(if shared then shared.Transport else "../shared/Transport")
local Growth = require(if shared then shared.GrowthConfig else "../shared/GrowthConfig")
local CareConfig = require(if shared then shared.CareConfig else "../shared/CareConfig")
local FTUE = require(if shared then shared.FTUE else "../shared/FTUE")

local CommandService = {}
CommandService.__index = CommandService
local replyLimit = 64

local reasonByMessage = {
    ["Ação inválida."] = "INVALID_INPUT",
    ["Escolha um filhote."] = "INVALID_PHASE",
    ["Essa escolha já foi feita."] = "CONFLICT",
    ["Faltam moedas. Cuide do gatinho!"] = "INSUFFICIENT_FUNDS",
    ["Você já tem esse item."] = "CONFLICT",
    INVALID_LAYOUT = "INVALID_INPUT", INVALID_SLOT = "INVALID_INPUT", INVALID_PRODUCT = "UNAVAILABLE",
    ALREADY_OWNED = "CONFLICT", STALE_LAYOUT = "STALE_REVISION", INVALID_OPTION = "INVALID_INPUT",
}

local function reasonFor(value)
    if type(value) ~= "string" then return "NOT_ELIGIBLE" end
    return if Protocol.reasons[value] then value else reasonByMessage[value] or "NOT_ELIGIBLE"
end

local function revision(session)
    return session.commandRevision or session.revision or 0
end

function CommandService.new(deps)
    return setmetatable({
        _rules = deps.rules,
        _inventory = deps.inventory,
        _visits = deps.visits,
        _premium = deps.premium,
        _names = deps.names,
        _persist = deps.persist,
        _clock = deps.clock or os.clock,
        _telemetry = deps.telemetry,
        _snapshot = deps.snapshot,
        _minInterval = deps.minInterval or 0.18,
        _legacySequence = 0,
    }, CommandService)
end

function CommandService:_legacyId()
    self._legacySequence += 1
    return "legacy-" .. self._legacySequence
end

function CommandService:_response(session, id, status, reason, includeSnapshot)
    local generation = session.profile.cat.generation
    local snapshot = if includeSnapshot and self._snapshot then self._snapshot(session.profile) else nil
    return Protocol.response(id, status, reason, generation, revision(session), snapshot)
        or Protocol.response(id, status, reason, generation, revision(session), nil)
end

local function remember(session, id, status, reason)
    local recent = session.recentCommands
    if not recent then
        recent = {map = {}, order = {}, head = 1}
        session.recentCommands = recent
    end
    local index = recent.head
    local previous = recent.order[index]
    if previous then recent.map[previous] = nil end
    recent.order[index] = id
    recent.map[id] = {status, reason}
    recent.head = index % replyLimit + 1
end

local function isRead(command)
    local action = command.action
    return action == "sync" or (action == "visit" and (command.input.operation == "list" or command.input.operation == "view"))
        or (action == "premium" and command.input.operation == "list")
end

local function changesProfile(command)
    local action = command.action
    if action == "sync" then return false end
    if action == "visit" then return command.input.operation == "help" end
    if action == "premium" then return command.input.operation == "equip" end
    return true
end

function CommandService:_dispatch(session, command)
    local profile, action, input = session.profile, command.action, command.input
    if action == "sync" then return true end
    if action == "name" then
        if not self._names then return false, "UNAVAILABLE" end
        return self._names:rename(session, input)
    elseif action == "visit" then
        if not self._visits then return false, "UNAVAILABLE" end
        return self._visits:handle(session, input, command.requestId)
    elseif action == "premium" then
        if not self._premium then return false, "UNAVAILABLE" end
        return self._premium:handle(session.player, session, input, command.generation)
    elseif action == "place" then
        if not self._inventory then return false, "UNAVAILABLE" end
        if input.slot == "reset" then
            return self._inventory.resetLayout(profile, input.layoutRevision, command.requestId)
        end
        return self._inventory.place(profile, input.slot, input.itemId, input.layoutRevision, command.requestId)
    elseif action == "preferences" then
        for key, value in input do profile.preferences[key] = value end
        return true, "Preferências atualizadas."
    elseif action == "tutorial" then
        if input == "skip" then FTUE.dismiss(profile.ftue) else FTUE.reopen(profile.ftue) end
        return true
    elseif action == "pick" then
        local cat = profile.cat
        local boomId, optionId
        if type(input) == "table" then
            boomId, optionId = input.boomId, input.optionId
        else
            boomId = cat.boomId
            local option = if type(input) == "number" then cat.boomOptions and cat.boomOptions[input] else nil
            optionId = if option then option.optionId else input
        end
        return self._rules.apply(profile, action, {boomId = boomId, optionId = optionId, generation = command.generation}, command.requestId)
    end
    return self._rules.apply(profile, action, input, command.requestId)
end

local function emit(telemetry, session, command, previousXp, previousFtue, detail)
    if not telemetry then return end
    local profile = session.profile
    if command.action == "care" then
        telemetry:care(command.input)
        for _, transition in Growth.transitions(previousXp, profile.cat.xp) do
            if transition.kind == "boom" then
                telemetry:boom("boom_started", if profile.preferences and profile.preferences.reducedMotion then "reduced_motion" else "full")
            else
                telemetry:stage(transition.id)
            end
        end
    elseif command.action == "pick" then
        telemetry:boom("boom_completed", if profile.preferences and profile.preferences.reducedMotion then "reduced_motion" else "full")
        telemetry:heir()
    elseif command.action == "tutorial" then
        telemetry:tutorial(command.input)
    elseif command.action == "visit" and command.input.operation == "help" then
        telemetry:visit("coop")
    elseif command.action == "premium" and detail == "GRANTED" then
        telemetry:purchase()
    end
    if profile.ftue and profile.ftue.step ~= previousFtue then telemetry:tutorial(profile.ftue.step) end
end

function CommandService:handle(session, envelope, input, generation)
    if not session or not session.profile or session.failed then return nil end
    local v2 = type(envelope) == "table" and envelope.protocolVersion == Protocol.protocolVersion
    local command, invalid
    if v2 then
        command, invalid = Protocol.parse(envelope)
    else
        command, invalid = Transport.parse(envelope, input, generation)
    end
    local id = command and command.requestId or (type(envelope) == "table" and envelope.requestId)
    if not Protocol.isRequestId(id) then id = self:_legacyId() end
    local telemetry = session.telemetry or self._telemetry
    if not command then
        local reason = reasonFor(invalid or "INVALID_INPUT")
        if telemetry then telemetry:rejected(reason) end
        return self:_response(session, id, "REJECTED", reason, false)
    end
    command.requestId = id
    local readOnly = isRead(command)
    local prior = session.recentCommands and session.recentCommands.map[id]
    if prior and not readOnly then
        local reply = self:_response(session, id, prior[1], prior[2], true)
        reply.replay = true
        return reply
    end

    local function reject(reason, cache)
        if cache and not readOnly then remember(session, id, "REJECTED", reason) end
        if telemetry then telemetry:rejected(reason) end
        return self:_response(session, id, "REJECTED", reason, false)
    end

    local action = command.action
    local now = self._clock()
    if action ~= "sync" then
        if session.commandBusy or session.premiumWriting then return reject("RATE_LIMITED", false) end
        if session.lastCommandAt and now - session.lastCommandAt < self._minInterval then return reject("RATE_LIMITED", true) end
        session.lastCommandAt = now
    end
    local cat = session.profile.cat
    if not readOnly and command.generation == nil then return reject("INVALID_INPUT", true) end
    if command.generation ~= nil and command.generation ~= cat.generation then return reject("STALE_GENERATION", true) end
    if v2 and not readOnly and command.expectedRevision == nil then return reject("INVALID_INPUT", true) end
    if command.expectedRevision ~= nil and command.expectedRevision ~= revision(session) then return reject("STALE_REVISION", true) end
    if cat.phase == "choose" and action ~= "pick" and action ~= "sync" and action ~= "preferences"
        and action ~= "tutorial" and action ~= "visit" then
        return reject("INVALID_PHASE", true)
    end
    local careKind = if action == "care" then CareConfig.kind(command.input) elseif action == "affection" then "affection" else nil
    local lastCare = careKind and session.careAcceptedAt and session.careAcceptedAt[careKind]
    if lastCare and now - lastCare < CareConfig.cooldowns[careKind] then return reject("RATE_LIMITED", true) end
    local previousXp, previousPhase = cat.xp, cat.phase
    local previousFtue = session.profile.ftue and session.profile.ftue.step
    if action ~= "sync" then session.commandBusy = true end
    local ok, detail = self:_dispatch(session, command)
    if ok and detail ~= "REPLAY" and self._persist and (action == "pick" or action == "buy" or action == "place"
        or (previousPhase == "care" and session.profile.cat.phase == "choose")) then
        local durable, failure = self._persist(session)
        if not durable then ok, detail = false, failure end
    end
    if action ~= "sync" then session.commandBusy = false end
    if not ok then return reject(reasonFor(detail), true) end
    if detail == "REPLAY" then
        if not readOnly then remember(session, id, "OK", nil) end
        local response = self:_response(session, id, "OK", nil, true)
        response.replay = true
        return response
    end
    if changesProfile(command) or (action == "premium" and detail == "GRANTED") then
        local nextRevision = revision(session) + 1
        session.commandRevision, session.revision = nextRevision, nextRevision
    end
    if careKind then
        session.careAcceptedAt = session.careAcceptedAt or {}
        session.careAcceptedAt[careKind] = now
    end
    if not readOnly then remember(session, id, "OK", nil) end
    emit(telemetry, session, command, previousXp, previousFtue, detail)
    local response = self:_response(session, id, "OK", nil, true)
    if action == "visit" or action == "premium" then
        if type(detail) == "table" then response.result = detail end
    elseif type(detail) == "string" then
        response.message = detail
    end
    response.action = action
    if action == "care" then
        response.careIndex = command.input
        response.startedBoom = previousPhase == "care" and session.profile.cat.phase == "choose"
    end
    return response
end

return CommandService
