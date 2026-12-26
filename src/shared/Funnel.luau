-- Offline aggregate model. Callers supply ephemeral session and participant
-- tokens; neither is returned in reports or sent to analytics.
local Funnel = {}
Funnel.__index = Funnel
Funnel.schemaVersion = 1
Funnel.minimumSessions = 30
Funnel.day = 24 * 60 * 60
Funnel.events = table.freeze({
    session_ready = true, first_care = true, care_completed = true, growth_stage = true,
    boom_started = true, boom_completed = true, heir_selected = true, tutorial_step = true,
    save_result = true, purchase_confirmed = true, visit_completed = true, command_rejected = true,
})

local CARE_KINDS = {food = 1, water = 2, play = 3, sleep = 4, clean_pee = 5, clean_poop = 6}
local ACTIVITY = {session_ready = true, first_care = true, care_completed = true, growth_stage = true,
    boom_started = true, boom_completed = true, heir_selected = true, visit_completed = true}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function token(value)
    return type(value) == "string" and #value > 0 and #value <= 128 and not value:find("%c")
end

local function cohortKey(value)
    if value == nil then return "default" end
    if type(value) ~= "string" or #value > 64 or not value:match("^[%w._-]+$") then return nil end
    return value
end

local function nowOf(self, value)
    if value == nil then value = self._clock() end
    return if finite(value) then value else nil
end

function Funnel.new(clock, minimumSessions)
    assert(type(clock) == "function", "clock required")
    local minimum = if finite(minimumSessions) and minimumSessions >= 1 then math.floor(minimumSessions) else Funnel.minimumSessions
    return setmetatable({_clock = clock, _minimum = minimum, _sessions = {}, _participants = {}}, Funnel)
end

-- Mark only an eligible first play as new. Reconnects have new session tokens,
-- the same participant token, and are never another new-player denominator.
function Funnel:start(sessionId, participantId, cohort, startedAt, newEligible)
    local group = cohortKey(cohort)
    local time = nowOf(self, startedAt)
    if not token(sessionId) or not token(participantId) or not group or not time or type(newEligible) ~= "boolean" then return false end
    local person = self._participants[participantId]
    local existing = self._sessions[sessionId]
    if existing then return existing.person == person and existing.cohort == group and existing.newEligible == newEligible end
    if person then
        if newEligible or time < person.startedAt then return false end
    else
        person = {startedAt = time, sessions = {}}
        self._participants[participantId] = person
    end
    local session = {person = person, newEligible = newEligible, cohort = group, startedAt = time, lastAt = time,
        events = {}, careKinds = {}}
    self._sessions[sessionId] = session
    table.insert(person.sessions, session)
    if newEligible then person.entry = session end
    return true
end

local function inSession(session, time)
    return session and time and time >= session.startedAt and (not session.finishedAt or time <= session.finishedAt)
end

function Funnel:finish(sessionId, at)
    local session = self._sessions[sessionId]
    local time = nowOf(self, at)
    if not inSession(session, time) or time < session.lastAt or session.finishedAt then return false end
    session.finishedAt = time
    return true
end

local function markActivity(session, time)
    local person = session.person
    if not person.entry then return end
    local day = math.floor((time - person.entry.startedAt) / Funnel.day)
    if day == 1 then person.d1 = true end
    if day == 7 then person.d7 = true end
end

function Funnel:activity(sessionId, at)
    local session = self._sessions[sessionId]
    local time = nowOf(self, at)
    if not inSession(session, time) then return false end
    session.lastAt = math.max(session.lastAt, time)
    markActivity(session, time)
    return true
end

function Funnel:record(sessionId, event, at, properties)
    local session = self._sessions[sessionId]
    local time = nowOf(self, at)
    if not inSession(session, time) or type(event) ~= "string" or not Funnel.events[event] then return false end
    local seen = session.events[event]
    if event == "care_completed" then
        local rawKind = if type(properties) == "table" then rawget(properties, "care_kind") else nil
        local kind = if type(rawKind) == "string" then CARE_KINDS[rawKind] else nil
        if not kind or session.careKinds[kind] ~= nil then return false end
        session.careKinds[kind] = time
    elseif seen ~= nil then
        return false
    end
    if seen == nil then session.events[event] = time end
    session.lastAt = math.max(session.lastAt, time)
    if ACTIVITY[event] then markActivity(session, time) end
    return true
end

local function rate(count, denominator, minimum)
    return if denominator >= minimum then count / denominator else "N/A"
end

local function firstEvent(person, name, after, by)
    local found
    for _, session in person.sessions do
        local time = session.events[name]
        if time and time >= after and time <= by and (not found or time < found) then found = time end
    end
    return found
end

function Funnel:report(cohort, at)
    local group = cohortKey(cohort)
    local time = nowOf(self, at)
    if not group or not time then return nil end
    local total, selected, participants = 0, 0, 0
    local eligible, ready, cared, booms, heirs = 0, 0, 0, 0, 0
    local bounced, finished, latency, kinds = 0, 0, 0, 0
    local d1, d7, d1Eligible, d7Eligible = 0, 0, 0, 0
    local counts, rates = {}, {}
    for event in Funnel.events do counts[event] = 0 end
    for _, person in self._participants do
        local seenInCohort = false
        for _, session in person.sessions do
            if session.startedAt <= time then
                total += 1
                if cohort == nil or session.cohort == group then
                    selected += 1
                    seenInCohort = true
                    for event, happenedAt in session.events do
                        if happenedAt <= time then counts[event] += 1 end
                    end
                end
            end
        end
        if seenInCohort then participants += 1 end
        local entry = person.entry
        if not entry or entry.startedAt > time or (cohort ~= nil and entry.cohort ~= group) then continue end
        eligible += 1
        -- Only report retention for cohorts with the entire window observed.
        local age = time - entry.startedAt
        if age >= 2 * Funnel.day then
            d1Eligible += 1
            if person.d1 then d1 += 1 end
        end
        if age >= 8 * Funnel.day then
            d7Eligible += 1
            if person.d7 then d7 += 1 end
        end
        local entered = entry.events.session_ready
        if not entered or entered > time then continue end
        ready += 1
        if entry.finishedAt and entry.finishedAt <= time then
            finished += 1
            local first = entry.events.first_care
            if not first or first < entered then bounced += 1 end
        end
        local careAt = firstEvent(person, "first_care", entered, time)
        if not careAt then continue end
        cared += 1
        latency += careAt - entered
        local boomStart = firstEvent(person, "boom_started", careAt, time)
        local boomAt = boomStart and firstEvent(person, "boom_completed", boomStart, time)
        if boomAt then
            booms += 1
            if firstEvent(person, "heir_selected", boomAt, time) then heirs += 1 end
        end
        -- Distinct accepted care kinds across the first-play journey.
        for kind = 1, 6 do
            for _, session in person.sessions do
                local kindAt = session.careKinds[kind]
                if kindAt and kindAt >= entered and kindAt <= time then kinds += 1 break end
            end
        end
    end
    for event, count in counts do rates[event] = rate(count, selected, self._minimum) end
    return {
        schema_version = Funnel.schemaVersion,
        cohort = if cohort == nil then "all" else group,
        status = if selected >= self._minimum then "OK" else "N/A",
        minimum_sessions = self._minimum,
        session_denominator = total,
        cohort_denominator = selected,
        participant_denominator = participants,
        journey_denominator = eligible,
        events = counts,
        event_rates = rates,
        journey = {
            ready = ready, first_care = cared, boom_completed = booms, heir_selected = heirs,
            closed_ready_sessions = finished, bounced = bounced,
            first_care_rate = rate(cared, ready, self._minimum),
            bounce_rate = rate(bounced, finished, self._minimum),
            first_boom_rate = rate(booms, eligible, self._minimum),
            heir_rate = rate(heirs, booms, self._minimum),
            mean_first_care_seconds = rate(latency, cared, self._minimum),
            mean_distinct_care_kinds = rate(kinds, cared, self._minimum),
        },
        retention = {
            d1 = {from = Funnel.day, to = 2 * Funnel.day, numerator = d1, denominator = d1Eligible,
                rate = rate(d1, d1Eligible, self._minimum)},
            d7 = {from = 7 * Funnel.day, to = 8 * Funnel.day, numerator = d7, denominator = d7Eligible,
                rate = rate(d7, d7Eligible, self._minimum)},
        },
    }
end

return Funnel