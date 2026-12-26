-- Pure aggregate funnel calculations. Session keys are ephemeral and never leave this module.
local Funnel = {}
Funnel.__index = Funnel

Funnel.schemaVersion = 1
Funnel.minimumSessions = 30
Funnel.day = 24 * 60 * 60
Funnel.events = {
    session_ready = true, first_care = true, care_completed = true,
    growth_stage = true, boom_started = true, boom_completed = true,
    heir_selected = true, tutorial_step = true, save_result = true,
    purchase_confirmed = true, visit_completed = true, command_rejected = true,
}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function sessionKey(value)
    if type(value) == "string" then
        if #value == 0 or #value > 128 or value:find("%c") then return nil end
        return "s:" .. value
    end
    if finite(value) then return "n:" .. tostring(value) end
    return nil
end

local function cohortKey(value)
    if value == nil then return "default" end
    if type(value) ~= "string" or #value == 0 or #value > 64 or value:find("%c") then return nil end
    return value
end

local function nowOf(self, value)
    if value == nil then value = self._clock() end
    if not finite(value) then return nil end
    return value
end

function Funnel.new(clock, minimumSessions)
    if clock == nil then clock = os.time end
    assert(type(clock) == "function", "clock required")
    local minimum = if finite(minimumSessions) and minimumSessions >= 1 then math.floor(minimumSessions) else Funnel.minimumSessions
    return setmetatable({
        _clock = clock,
        _minimum = minimum,
        _sessions = {},
    }, Funnel)
end

function Funnel:start(sessionId, cohort, startedAt)
    local key = sessionKey(sessionId)
    local group = cohortKey(cohort)
    local time = nowOf(self, startedAt)
    if not key or not group or not time then return false end
    local existing = self._sessions[key]
    if existing then
        -- Reconnects are one session, not a second denominator. Registration is idempotent.
        return existing.cohort == group
    end
    self._sessions[key] = {
        cohort = group,
        startedAt = time,
        events = {},
        activity = {},
    }
    return true
end

Funnel.begin = Funnel.start

function Funnel:record(sessionId, event, at)
    local key = sessionKey(sessionId)
    local session = key and self._sessions[key]
    local time = nowOf(self, at)
    if not session or not Funnel.events[event] or not time or time < session.startedAt then return false end
    if session.events[event] then return false end
    session.events[event] = true
    session.activity[time] = true
    return true
end

Funnel.event = Funnel.record
Funnel.observe = Funnel.record

function Funnel:activity(sessionId, at)
    local key = sessionKey(sessionId)
    local session = key and self._sessions[key]
    local time = nowOf(self, at)
    if not session or not time or time < session.startedAt then return false end
    session.activity[time] = true
    return true
end

local function inWindow(session, from, to)
    for timestamp in session.activity do
        if timestamp >= session.startedAt + from and timestamp < session.startedAt + to then return true end
    end
    return false
end

local function ratio(count, denominator, available)
    if not available then return "N/A" end
    return count / denominator
end

function Funnel:denominators(cohort)
    local group = cohortKey(cohort)
    if not group then return nil end
    local total, selected = 0, 0
    for _, session in self._sessions do
        total += 1
        if cohort == nil or session.cohort == group then selected += 1 end
    end
    return {sessions = total, cohort = selected}
end

function Funnel:report(cohort, at)
    local group = cohortKey(cohort)
    local time = nowOf(self, at)
    if not group or not time then return nil end

    local selected = {}
    local all = 0
    for _, session in self._sessions do
        all += 1
        if cohort == nil or session.cohort == group then table.insert(selected, session) end
    end

    local denominator = #selected
    local available = denominator >= self._minimum
    local d1, d7 = 0, 0
    local eventCounts = {}
    for event in Funnel.events do eventCounts[event] = 0 end
    for _, session in selected do
        if inWindow(session, Funnel.day, Funnel.day * 2) then d1 += 1 end
        if inWindow(session, Funnel.day * 7, Funnel.day * 8) then d7 += 1 end
        for event in session.events do eventCounts[event] += 1 end
    end

    local rates = {}
    for event, count in eventCounts do rates[event] = ratio(count, denominator, available) end
    return {
        schema_version = Funnel.schemaVersion,
        cohort = if cohort == nil then "all" else group,
        available = available,
        status = if available then "OK" else "N/A",
        minimum_sessions = self._minimum,
        denominator = denominator,
        session_denominator = all,
        cohort_denominator = denominator,
        d1_sessions = d1,
        d7_sessions = d7,
        d1 = ratio(d1, denominator, available),
        d7 = ratio(d7, denominator, available),
        retention = {
            d1 = ratio(d1, denominator, available),
            d7 = ratio(d7, denominator, available),
        },
        windows = {
            d1 = {from = Funnel.day, to = Funnel.day * 2},
            d7 = {from = Funnel.day * 7, to = Funnel.day * 8},
        },
        events = eventCounts,
        event_rates = rates,
    }
end

Funnel.snapshot = Funnel.report

return Funnel
