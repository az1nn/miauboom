-- Server-side, allowlisted and best-effort telemetry. Gameplay never depends on it.
local Telemetry = {}
Telemetry.__index = Telemetry

Telemetry.schemaVersion = 1
Telemetry.queueLimit = 64
Telemetry.events = {
    session_ready = true, first_care = true, care_completed = true, growth_stage = true,
    boom_started = true, boom_completed = true, heir_selected = true, tutorial_step = true,
    save_result = true, purchase_confirmed = true, visit_completed = true, command_rejected = true,
}

local CARE = {"food", "water", "play", "sleep", "clean_pee", "clean_poop"}
local CARE_BY_KIND = {}
for _, value in CARE do CARE_BY_KIND[value] = true end

local STAGES = {kitten = true, young = true, adult = true, giant = true, boom = true}
local VARIANTS = {default = true, full = true, skipped = true, reduced_motion = true}
local TUTORIAL_STEPS = {
    ready = true, first_care = true, growth = true, boom = true,
    choose = true, explore = true, skip = true, reopen = true,
}
local SAVE_RESULTS = {ok = true, conflict = true, unavailable = true}
local REJECT_REASONS = {
    INVALID_INPUT = true, STALE_GENERATION = true, STALE_REVISION = true,
    INVALID_PHASE = true, NOT_ELIGIBLE = true, NOT_AUTHORIZED = true,
    INSUFFICIENT_FUNDS = true, NOT_OWNED = true, RATE_LIMITED = true,
    UNAVAILABLE = true, CONFLICT = true,
}
local VISIT_SOURCES = {hub = true, solo = true, coop = true, completed = true}

function Telemetry.new(sink, clock)
    assert(type(sink) == "function", "sink required")
    assert(type(clock) == "function", "clock required")
    return setmetatable({
        _sink = sink, _clock = clock, _ready = false, _firstCare = false,
        _startedAt = 0, _queue = {}, _dropped = 0, _rejectedAt = {},
        -- Public counters are useful to a health dashboard and contain no player data.
        queueSize = 0, dropCount = 0,
    }, Telemetry)
end

local function finiteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function clean(name, properties)
    local result = {schema_version = Telemetry.schemaVersion}
    local value = properties or {}
    if type(value) ~= "table" then return nil end

    if name == "first_care" then
        if not finiteNumber(value.elapsed_seconds) then return nil end
        local elapsed = math.floor(value.elapsed_seconds)
        if elapsed < 0 or elapsed > 3600 then return nil end
        result.elapsed_seconds = elapsed
    elseif name == "care_completed" then
        if not CARE_BY_KIND[value.care_kind] then return nil end
        result.care_kind = value.care_kind
    elseif name == "growth_stage" then
        if not STAGES[value.stage] then return nil end
        result.stage = value.stage
    elseif name == "boom_started" or name == "boom_completed" then
        if not VARIANTS[value.variant] then return nil end
        result.variant = value.variant
    elseif name == "tutorial_step" then
        if not TUTORIAL_STEPS[value.step] then return nil end
        result.step = value.step
    elseif name == "save_result" then
        if not SAVE_RESULTS[value.result] then return nil end
        result.result = value.result
    elseif name == "command_rejected" then
        if not REJECT_REASONS[value.reason] then return nil end
        result.reason = value.reason
    elseif name == "visit_completed" then
        if value.source ~= nil then
            if not VISIT_SOURCES[value.source] then return nil end
            result.source = value.source
        end
        if value.variant ~= nil then
            if not VARIANTS[value.variant] then return nil end
            result.variant = value.variant
        end
    elseif name ~= "session_ready" and name ~= "heir_selected" and name ~= "purchase_confirmed" then
        return nil
    end

    return result
end

function Telemetry:_flush()
    while #self._queue > 0 do
        local item = self._queue[1]
        local ok, accepted = pcall(self._sink, item.name, item.properties)
        if not ok or accepted == false then break end
        table.remove(self._queue, 1)
    end
    self.queueSize = #self._queue
    return self.queueSize == 0
end

function Telemetry:flush()
    return self:_flush()
end

function Telemetry:pending()
    return #self._queue
end

function Telemetry:stats()
    return {queued = #self._queue, dropped = self._dropped}
end

function Telemetry:emit(name, properties)
    if not Telemetry.events[name] then return false end
    local cleaned = clean(name, properties)
    if not cleaned then return false end
    if #self._queue >= Telemetry.queueLimit then
        self._dropped += 1
        self.dropCount = self._dropped
        return false
    end
    table.insert(self._queue, {name = name, properties = cleaned})
    self:_flush()
    return #self._queue == 0
end

function Telemetry:ready()
    if self._ready then return false end
    self._ready = true
    self._startedAt = self._clock()
    return self:emit("session_ready", {})
end

function Telemetry:care(index)
    if not self._ready or type(index) ~= "number" or not finiteNumber(index) or index < 1 or index > #CARE or index % 1 ~= 0 then return false end
    local firstOk = true
    if not self._firstCare then
        self._firstCare = true
        local elapsed = self._clock() - self._startedAt
        if not finiteNumber(elapsed) then elapsed = 0 end
        elapsed = math.floor(math.clamp(elapsed, 0, 3600))
        firstOk = self:emit("first_care", {elapsed_seconds = elapsed})
    end
    local careOk = self:emit("care_completed", {care_kind = CARE[index]})
    return firstOk and careOk
end

function Telemetry:stage(stage)
    if not self._ready or type(stage) ~= "string" then return false end
    return self:emit("growth_stage", {stage = stage})
end

function Telemetry:boom(name, variant)
    if not self._ready or (name ~= "boom_started" and name ~= "boom_completed") then return false end
    return self:emit(name, {variant = if VARIANTS[variant] then variant else "default"})
end

function Telemetry:heir()
    return self._ready and self:emit("heir_selected", {}) or false
end

function Telemetry:tutorial(step)
    if not self._ready or type(step) ~= "string" then return false end
    return self:emit("tutorial_step", {step = step})
end

function Telemetry:saveResult(result)
    if type(result) ~= "string" or not SAVE_RESULTS[result] then return false end
    return self:emit("save_result", {result = result})
end

function Telemetry:rejected(reason)
    if not self._ready or type(reason) ~= "string" or not REJECT_REASONS[reason] then return false end
    local now = self._clock()
    local previous = self._rejectedAt[reason]
    if previous ~= nil and finiteNumber(now) and now - previous < 0.25 then return false end
    self._rejectedAt[reason] = if finiteNumber(now) then now else 0
    return self:emit("command_rejected", {reason = reason})
end

function Telemetry:purchase()
    return self._ready and self:emit("purchase_confirmed", {}) or false
end

function Telemetry:visit(source, variant)
    if not self._ready then return false end
    local properties = {}
    if source ~= nil then properties.source = source end
    if variant ~= nil then properties.variant = variant end
    return self:emit("visit_completed", properties)
end

return Telemetry
