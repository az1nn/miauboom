-- Server-side, allowlisted and best-effort telemetry. Gameplay never depends on it.
local Telemetry = {}
Telemetry.__index = Telemetry

Telemetry.schemaVersion = 1
Telemetry.queueLimit = 64
Telemetry.events = table.freeze({
    session_ready = true, first_care = true, care_completed = true, growth_stage = true,
    boom_started = true, boom_completed = true, heir_selected = true, tutorial_step = true,
    save_result = true, purchase_confirmed = true, visit_completed = true, command_rejected = true,
})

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

-- A configured sink is always drained by a deferred worker, never by a command/save.
function Telemetry.new(sink, clock, defer)
    assert(sink == nil or (type(sink) == "function" and type(defer) == "function"), "sink requires a deferred scheduler")
    assert(type(clock) == "function", "clock required")
    return setmetatable({
        _sink = sink, _clock = clock, _defer = defer, _ready = false, _firstCare = false,
        _startedAt = 0, _queue = {}, _head = 1, _rejected = {}, _once = {},
        queueSize = 0, dropCount = 0,
    }, Telemetry)
end

local function finiteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local ENUM_FIELDS = {
    care_completed = {key = "care_kind", values = CARE_BY_KIND},
    growth_stage = {key = "stage", values = STAGES},
    boom_started = {key = "variant", values = VARIANTS},
    boom_completed = {key = "variant", values = VARIANTS},
    tutorial_step = {key = "step", values = TUTORIAL_STEPS},
    save_result = {key = "result", values = SAVE_RESULTS},
    command_rejected = {key = "reason", values = REJECT_REASONS},
}
local EMPTY = {}

function Telemetry.sanitize(name, properties)
    if type(name) ~= "string" or not Telemetry.events[name] then return nil end
    local value = if properties == nil then EMPTY else properties
    if type(value) ~= "table" then return nil end
    local result = {schema_version = Telemetry.schemaVersion}
    local field = ENUM_FIELDS[name]
    if field then
        local member = rawget(value, field.key)
        if type(member) ~= "string" or not field.values[member] then return nil end
        result[field.key] = member
    elseif name == "first_care" then
        local elapsed = rawget(value, "elapsed_seconds")
        if not finiteNumber(elapsed) or elapsed < 0 or elapsed > 3600 then return nil end
        result.elapsed_seconds = math.floor(elapsed)
    elseif name == "visit_completed" then
        local source, variant = rawget(value, "source"), rawget(value, "variant")
        if source ~= nil and (type(source) ~= "string" or not VISIT_SOURCES[source]) then return nil end
        if variant ~= nil and (type(variant) ~= "string" or not VARIANTS[variant]) then return nil end
        result.source, result.variant = source, variant
    end
    return result
end

function Telemetry:_drain()
    while self.queueSize > 0 do
        local item = self._queue[self._head]
        local ok, accepted = pcall(self._sink, item.name, item.properties)
        if not ok or accepted == false then break end
        self._queue[self._head] = nil
        self._head = self._head % Telemetry.queueLimit + 1
        self.queueSize -= 1
    end
    self._scheduled = false
end

function Telemetry:flush()
    if self.queueSize == 0 or self._scheduled then return true end
    self._scheduled = true
    local ok = pcall(self._defer, function() self:_drain() end)
    if not ok then self._scheduled = false end
    return ok
end

function Telemetry:pending()
    return self.queueSize
end

function Telemetry:stats()
    return {queued = self.queueSize, dropped = self.dropCount}
end

function Telemetry:emit(name, properties)
    if not self._sink or type(name) ~= "string" or self._once[name] then return false end
    local cleaned = Telemetry.sanitize(name, properties)
    if not cleaned then return false end
    if self.queueSize >= Telemetry.queueLimit then
        self.dropCount += 1
        self:flush()
        return false
    end
    if name == "session_ready" or name == "first_care" then self._once[name] = true end
    local index = (self._head + self.queueSize - 1) % Telemetry.queueLimit + 1
    self._queue[index] = {name = name, properties = table.freeze(cleaned)}
    self.queueSize += 1
    self:flush()
    return true
end

local function now(self)
    local ok, value = pcall(self._clock)
    return if ok and finiteNumber(value) then value else 0
end

function Telemetry:ready()
    if self._ready then return false end
    self._ready = true
    self._startedAt = now(self)
    return self:emit("session_ready")
end

function Telemetry:care(index)
    if not self._ready or type(index) ~= "number" or not finiteNumber(index) or index < 1 or index > #CARE or index % 1 ~= 0 then return false end
    local firstOk = true
    if not self._firstCare then
        self._firstCare = true
        local elapsed = now(self) - self._startedAt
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
    return self:emit(name, {variant = if variant == nil then "default" else variant})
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
    if not self._ready or type(reason) ~= "string" or not REJECT_REASONS[reason] or self._rejected[reason] then return false end
    -- Sample presence once per code/session: repeated invalid traffic must not
    -- crowd legitimate gameplay out of the native AnalyticsService rate limit.
    if not self:emit("command_rejected", {reason = reason}) then return false end
    self._rejected[reason] = true
    return true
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
