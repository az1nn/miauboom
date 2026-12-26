local Protocol = {}

Protocol.protocolVersion = 2
Protocol.maxRequestId = 80
Protocol.maxStringLength = 256
Protocol.maxSnapshotDepth = 8
Protocol.maxSnapshotEntries = 256

Protocol.actions = {
    sync = true,
    name = true,
    care = true,
    train = true,
    buy = true,
    pick = true,
    place = true,
    visit = true,
    affection = true,
    tutorial = true,
    preferences = true,
    premium = true,
}

Protocol.statuses = {OK = true, REJECTED = true}
Protocol.status = Protocol.statuses
Protocol.reasons = {
    OK = true,
    INVALID_INPUT = true,
    STALE_GENERATION = true,
    STALE_REVISION = true,
    INVALID_PHASE = true,
    NOT_ELIGIBLE = true,
    NOT_AUTHORIZED = true,
    INSUFFICIENT_FUNDS = true,
    NOT_OWNED = true,
    RATE_LIMITED = true,
    UNAVAILABLE = true,
    CONFLICT = true,
}
Protocol.reasonCodes = Protocol.reasons

local envelopeFields = {
    protocolVersion = true,
    requestId = true,
    action = true,
    generation = true,
    expectedRevision = true,
    input = true,
}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function integer(value, minimum, maximum)
    return finite(value)
        and value % 1 == 0
        and (minimum == nil or value >= minimum)
        and (maximum == nil or value <= maximum)
end

local function validString(value, maximum, allowEmpty)
    if type(value) ~= "string" or #value > (maximum or Protocol.maxStringLength) then
        return false
    end
    if not allowEmpty and #value == 0 then
        return false
    end
    for index = 1, #value do
        local byte = string.byte(value, index)
        if byte < 32 or byte == 127 then
            return false
        end
    end
    return true
end

local function validRequestId(value)
    return validString(value, Protocol.maxRequestId, false)
end

local function onlyFields(value, fields)
    for key in value do
        if type(key) ~= "string" or not fields[key] then
            return false
        end
    end
    return true
end

-- Checks a snapshot/payload for values that can safely cross a RemoteEvent.
local function safePayload(value, depth, count)
    local valueType = type(value)
    if value == nil or valueType == "boolean" then
        return true, count
    end
    if valueType == "number" then
        return finite(value), count
    end
    if valueType == "string" then
        return validString(value, Protocol.maxStringLength, true), count
    end
    if valueType ~= "table" or depth >= Protocol.maxSnapshotDepth then
        return false, count
    end
    count = count or 0
    for key, child in value do
        local keyType = type(key)
        if keyType ~= "string" and keyType ~= "number" then
            return false, count
        end
        if keyType == "string" and #key > 64 then
            return false, count
        end
        if keyType == "number" and not integer(key, 1) then
            return false, count
        end
        count += 1
        if count > Protocol.maxSnapshotEntries then
            return false, count
        end
        local ok
        ok, count = safePayload(child, depth + 1, count)
        if not ok then
            return false, count
        end
    end
    return true, count
end

local visitFields = {
    list = {},
    optIn = {enabled = true},
    effects = {enabled = true},
    request = {targetHandle = true},
    approve = {visitId = true},
    revoke = {visitId = true},
    leave = {visitId = true},
    view = {visitId = true},
    help = {visitId = true},
    react = {visitId = true, reaction = true},
}
for _, fields in visitFields do fields.operation = true end

local reactions = {wave = true, heart = true, cheer = true}
local function validateInput(action, input)
    if action == "sync" or action == "affection" then
        return input == nil
    elseif action == "name" then
        return validString(input, 64, false)
    elseif action == "care" then
        return integer(input, 1, 6)
    elseif action == "train" then
        return (integer(input, 1, 5) or validString(input, 32, false))
    elseif action == "buy" then
        if integer(input, 1, 3) or validString(input, 64, false) then
            return true
        end
        if type(input) ~= "table" or not onlyFields(input, {itemId = true, purchaseId = true}) then
            return false
        end
        if not validString(input.itemId, 64, false) then
            return false
        end
        return input.purchaseId == nil or validString(input.purchaseId, Protocol.maxRequestId, false)
    elseif action == "pick" then
        return integer(input, 1, 2) or validString(input, 80, false)
            or (type(input) == "table" and onlyFields(input, {boomId = true, optionId = true})
                and validString(input.boomId, 80, false) and validString(input.optionId, 80, false))
    elseif action == "place" then
        if type(input) ~= "table" or not onlyFields(input, {slot = true, itemId = true, layoutRevision = true}) then
            return false
        end
        return integer(input.layoutRevision, 0, 1000000000) and validString(input.slot, 16, false)
            and (if input.slot == "reset" then input.itemId == nil else validString(input.itemId, 64, false))
    elseif action == "visit" then
        if type(input) ~= "table" or type(input.operation) ~= "string" then return false end
        local fields = visitFields[input.operation]
        if not fields or not onlyFields(input, fields) then return false end
        if input.operation == "list" then return true end
        if input.operation == "optIn" or input.operation == "effects" then return type(input.enabled) == "boolean" end
        if input.operation == "request" then return validString(input.targetHandle, 80, false) end
        return validString(input.visitId, 80, false)
            and (input.operation ~= "react" or reactions[input.reaction] == true)
    elseif action == "preferences" then
        return type(input) == "table" and next(input) ~= nil and onlyFields(input, {reducedMotion = true, soundEnabled = true})
            and (input.reducedMotion == nil or type(input.reducedMotion) == "boolean")
            and (input.soundEnabled == nil or type(input.soundEnabled) == "boolean")
    elseif action == "tutorial" then
        return input == "skip" or input == "reopen"
    elseif action == "premium" then
        return type(input) == "table" and onlyFields(input, {operation = true, itemId = true})
            and ((input.operation == "list" and input.itemId == nil)
                or ((input.operation == "prompt" or input.operation == "equip") and validString(input.itemId, 64, false)))
    end
    return false
end

Protocol.isFinite = finite
Protocol.isRequestId = validRequestId

function Protocol.validate(command)
    if type(command) ~= "table" or not onlyFields(command, envelopeFields) then
        return false, "INVALID_INPUT"
    end
    if command.protocolVersion ~= Protocol.protocolVersion then
        return false, "INVALID_INPUT"
    end
    if not validRequestId(command.requestId) then
        return false, "INVALID_INPUT"
    end
    if type(command.action) ~= "string" or not Protocol.actions[command.action] then
        return false, "INVALID_INPUT"
    end
    if command.generation ~= nil and not integer(command.generation, 0, 1000000000) then
        return false, "INVALID_INPUT"
    end
    if command.expectedRevision ~= nil and not integer(command.expectedRevision, 0, 1000000000) then
        return false, "INVALID_INPUT"
    end
    if not validateInput(command.action, command.input) then
        return false, "INVALID_INPUT"
    end
    if command.action == "pick" and type(command.input) ~= "table" then
        return false, "INVALID_INPUT"
    end
    local ok = safePayload(command.input, 0)
    if not ok then
        return false, "INVALID_INPUT"
    end
    return true
end

function Protocol.parse(envelope)
    if type(envelope) ~= "table" then
        return nil, "INVALID_INPUT"
    end
    local ok, reason = Protocol.validate(envelope)
    if not ok then
        return nil, reason
    end
    local command = {
        protocolVersion = Protocol.protocolVersion,
        requestId = envelope.requestId,
        action = envelope.action,
        generation = envelope.generation,
        expectedRevision = envelope.expectedRevision,
        input = envelope.input,
    }
    return command, command.requestId
end

Protocol.validateEnvelope = Protocol.validate
Protocol.parseCommand = Protocol.parse

function Protocol.fromLegacy(action, input, generation)
    local requestId = nil
    if type(action) == "table" then
        return nil, "INVALID_INPUT"
    end
    if type(action) ~= "string" or not Protocol.actions[action] then
        return nil, "INVALID_INPUT"
    end
    if generation ~= nil and not integer(generation, 0, 1000000000) then
        return nil, "INVALID_INPUT"
    end
    if not validateInput(action, input) then
        return nil, "INVALID_INPUT"
    end
    return {
        protocolVersion = Protocol.protocolVersion,
        requestId = requestId,
        action = action,
        generation = generation,
        input = input,
    }
end

function Protocol.response(requestId, status, reasonCode, generation, revision, snapshot)
    if not validRequestId(requestId) then
        return nil, "INVALID_INPUT"
    end
    if type(status) ~= "string" or not Protocol.statuses[status] then
        return nil, "INVALID_INPUT"
    end
    if reasonCode ~= nil and (type(reasonCode) ~= "string" or not Protocol.reasons[reasonCode]) then
        return nil, "INVALID_INPUT"
    end
    if status == "OK" and reasonCode ~= nil then
        return nil, "INVALID_INPUT"
    end
    if status == "REJECTED" and reasonCode == nil then
        return nil, "INVALID_INPUT"
    end
    if generation ~= nil and not integer(generation, 0, 1000000000) then
        return nil, "INVALID_INPUT"
    end
    if revision ~= nil and not integer(revision, 0, 1000000000) then
        return nil, "INVALID_INPUT"
    end
    if snapshot ~= nil and not safePayload(snapshot, 0) then
        return nil, "INVALID_INPUT"
    end
    local result = {
        requestId = requestId,
        status = status,
        reasonCode = reasonCode,
        generation = generation,
        revision = revision,
        snapshot = snapshot,
    }
    return result
end

Protocol.makeResponse = Protocol.response
Protocol.respond = Protocol.response

function Protocol.ok(requestId, generation, revision, snapshot)
    return Protocol.response(requestId, "OK", nil, generation, revision, snapshot)
end

function Protocol.error(requestId, reasonCode, generation, revision, snapshot)
    return Protocol.response(requestId, "REJECTED", reasonCode, generation, revision, snapshot)
end

function Protocol.seen(session, requestId)
    if type(session) ~= "table" or not validRequestId(requestId) then
        return false
    end
    session.requests = session.requests or {}
    if session.requests[requestId] then
        return true
    end
    session.requests[requestId] = true
    return false
end

function Protocol.invalidate(session, requestId)
    if type(session) == "table" and type(session.requests) == "table" then
        session.requests[requestId] = nil
    end
end

return Protocol
