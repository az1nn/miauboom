local Transport = {}

Transport.protocolVersion = 1
Transport.maxRequestId = 80
Transport.actions = {sync = true, name = true, care = true, train = true, buy = true, pick = true, place = true, visit = true, react = true}
Transport.reasons = {INVALID_INPUT = true, STALE_GENERATION = true, INVALID_PHASE = true, NOT_ELIGIBLE = true, NOT_AUTHORIZED = true, INSUFFICIENT_FUNDS = true, RATE_LIMITED = true, UNAVAILABLE = true, CONFLICT = true}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Transport.parse(action, value, generation)
    local requestId
    if type(action) == "table" then
        local envelope = action
        if envelope.protocolVersion ~= nil and envelope.protocolVersion ~= Transport.protocolVersion then return nil, "INVALID_INPUT" end
        requestId = envelope.requestId
        action = envelope.action or envelope.command
        value = envelope.input or envelope.value
        generation = envelope.generation
        if type(requestId) ~= "string" or #requestId < 1 or #requestId > Transport.maxRequestId then return nil, "INVALID_INPUT" end
    end
    if type(action) ~= "string" or not Transport.actions[action] then return nil, "INVALID_INPUT" end
    if generation ~= nil and (not finite(generation) or generation % 1 ~= 0) then return nil, "INVALID_INPUT" end
    return {action = action, input = value, generation = generation}, requestId
end

function Transport.seen(session, requestId)
    if type(requestId) ~= "string" then return false end
    session.requests = session.requests or {}
    if session.requests[requestId] then return true end
    session.requests[requestId] = true
    return false
end

function Transport.invalidate(session, requestId)
    if session.requests then session.requests[requestId] = nil end
end

return Transport
