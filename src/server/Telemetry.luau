-- Server-side, allowlisted and best-effort telemetry. Gameplay never depends on it.
local Telemetry = {}
Telemetry.__index = Telemetry

Telemetry.schemaVersion = 1
Telemetry.events = {
    session_ready = true, first_care = true, care_completed = true, growth_stage = true,
    boom_started = true, boom_completed = true, heir_selected = true, tutorial_step = true,
    save_result = true, purchase_confirmed = true, visit_completed = true, command_rejected = true,
}
local CARE = {"food", "water", "play", "sleep", "clean_pee", "clean_poop"}
local SAVE_RESULTS = {ok = true, conflict = true, unavailable = true}
local REJECT_REASONS = {INVALID_INPUT = true, STALE_GENERATION = true, INVALID_PHASE = true, NOT_ELIGIBLE = true, RATE_LIMITED = true, UNAVAILABLE = true}

function Telemetry.new(sink, clock)
    assert(type(sink) == "function", "sink required")
    assert(type(clock) == "function", "clock required")
    return setmetatable({
        _sink = sink, _clock = clock, _ready = false, _firstCare = false,
        _startedAt = 0, _seen = {}, _rejectedAt = 0,
    }, Telemetry)
end

local function clean(properties)
    local result = {schema_version = Telemetry.schemaVersion}
    for key, value in pairs(properties or {}) do
        if type(key) == "string" and (key == "care_kind" or key == "elapsed_seconds" or key == "result" or key == "stage" or key == "step" or key == "reason" or key == "source" or key == "variant") then
            if type(value) == "string" or type(value) == "number" then result[key] = value end
        end
    end
    return result
end

local function emit(self, name, properties)
    if not Telemetry.events[name] then return false end
    local ok = pcall(self._sink, name, clean(properties))
    return ok
end

function Telemetry:ready()
    if self._ready then return false end
    self._ready = true
    self._startedAt = self._clock()
    return emit(self, "session_ready", {})
end

function Telemetry:care(index)
    if not self._ready or type(index) ~= "number" or index ~= index or index < 1 or index > #CARE or index % 1 ~= 0 then return false end
    local firstOk = true
    if not self._firstCare then
        self._firstCare = true
        local elapsed = self._clock() - self._startedAt
        if elapsed ~= elapsed then elapsed = 0 end
        elapsed = math.floor(math.clamp(elapsed, 0, 3600))
        firstOk = emit(self, "first_care", {elapsed_seconds = elapsed})
    end
    local careOk = emit(self, "care_completed", {care_kind = CARE[index]})
    return firstOk and careOk
end

function Telemetry:stage(stage)
    if not self._ready or type(stage) ~= "string" then return false end
    return emit(self, "growth_stage", {stage = stage})
end

function Telemetry:boom(name, variant)
    if not self._ready or (name ~= "boom_started" and name ~= "boom_completed") then return false end
    return emit(self, name, {variant = if type(variant) == "string" then variant else "default"})
end

function Telemetry:heir()
    return self._ready and emit(self, "heir_selected", {}) or false
end

function Telemetry:tutorial(step)
    if not self._ready or type(step) ~= "string" then return false end
    return emit(self, "tutorial_step", {step = step})
end

function Telemetry:saveResult(result)
    if type(result) ~= "string" or not SAVE_RESULTS[result] then return false end
    return emit(self, "save_result", {result = result})
end

function Telemetry:rejected(reason)
    if not self._ready or type(reason) ~= "string" or not REJECT_REASONS[reason] then return false end
    local now = self._clock()
    if now - self._rejectedAt < 0.25 then return false end
    self._rejectedAt = now
    return emit(self, "command_rejected", {reason = reason})
end

function Telemetry:purchase()
    return self._ready and emit(self, "purchase_confirmed", {}) or false
end

return Telemetry
