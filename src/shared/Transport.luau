local Protocol = require(if script then script.Parent.Protocol else "./Protocol")
local Transport = {}

-- This module remains the v0.1 adapter used by the existing RemoteEvent callers.
Transport.protocolVersion = Protocol.protocolVersion
Transport.maxRequestId = Protocol.maxRequestId
Transport.actions = Protocol.actions
Transport.reasons = Protocol.reasons
Transport.statuses = Protocol.statuses

local legacyFields = {
    protocolVersion = true,
    requestId = true,
    action = true,
    command = true,
    input = true,
    value = true,
    generation = true,
    expectedRevision = true,
}

local function parseLegacyEnvelope(envelope)
    for key in envelope do
        if type(key) ~= "string" or not legacyFields[key] then
            return nil, "INVALID_INPUT"
        end
    end
    local protocolVersion = envelope.protocolVersion
    if protocolVersion ~= nil and protocolVersion ~= 1 and protocolVersion ~= Protocol.protocolVersion then
        return nil, "INVALID_INPUT"
    end
    local action = envelope.action or envelope.command
    if envelope.action ~= nil and envelope.command ~= nil and envelope.action ~= envelope.command then
        return nil, "INVALID_INPUT"
    end
    local input = if envelope.input ~= nil then envelope.input else envelope.value
    if envelope.input ~= nil and envelope.value ~= nil and envelope.input ~= envelope.value then
        return nil, "INVALID_INPUT"
    end
    if protocolVersion == Protocol.protocolVersion then
        return Protocol.parse({
            protocolVersion = protocolVersion,
            requestId = envelope.requestId,
            action = action,
            generation = envelope.generation,
            expectedRevision = envelope.expectedRevision,
            input = input,
        })
    end
    if type(envelope.requestId) ~= "string" or #envelope.requestId < 1 or #envelope.requestId > Transport.maxRequestId then
        return nil, "INVALID_INPUT"
    end
    local command, reason = Protocol.fromLegacy(action, input, envelope.generation)
    if not command then
        return nil, reason
    end
    command.requestId = envelope.requestId
    command.expectedRevision = envelope.expectedRevision
    if command.expectedRevision ~= nil and (not Protocol.isFinite(command.expectedRevision) or command.expectedRevision % 1 ~= 0 or command.expectedRevision < 0 or command.expectedRevision > 1000000000) then
        return nil, "INVALID_INPUT"
    end
    return command, command.requestId
end

function Transport.parse(action, value, generation)
    if type(action) == "table" then
        return parseLegacyEnvelope(action)
    end
    local command, reason = Protocol.fromLegacy(action, value, generation)
    if not command then
        return nil, reason
    end
    return {
        action = command.action,
        input = command.input,
        generation = command.generation,
        expectedRevision = command.expectedRevision,
    }, nil
end

function Transport.seen(session, requestId)
    return Protocol.seen(session, requestId)
end

function Transport.invalidate(session, requestId)
    return Protocol.invalidate(session, requestId)
end

return Transport
