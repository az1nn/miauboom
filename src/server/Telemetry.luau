-- MB-002: server-only, isolated event formatter. No live sink or persistence.
-- Only call care after an authoritative R.apply success; never pass client payloads.
local Telemetry = {}
Telemetry.__index = Telemetry

local CARE = { "food", "water", "play", "sleep", "clean_pee", "clean_poop" }
local SAVE_RESULTS = { ok = true, conflict = true, unavailable = true }

function Telemetry.new(sink, clock)
    assert(type(sink) == "function", "sink required")
    assert(type(clock) == "function", "clock required")
    return setmetatable({
        _sink = sink,
        _clock = clock,
        _ready = false,
        _firstCare = false,
        _startedAt = 0,
    }, Telemetry)
end

local function emit(self, name, properties)
    properties.schema_version = 1
    -- No retries or queue: failed telemetry is dropped, never escalated into gameplay.
    local ok = pcall(self._sink, name, properties)
    return ok
end

function Telemetry:ready()
    if self._ready then return false end
    self._ready = true
    self._startedAt = self._clock()
    return emit(self, "session_ready", {})
end

function Telemetry:care(index)
    if not self._ready or type(index) ~= "number" or index ~= index
        or index < 1 or index > #CARE or index % 1 ~= 0 then
        return false
    end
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

function Telemetry:saveResult(result)
    if type(result) ~= "string" or not SAVE_RESULTS[result] then
        return false
    end
    return emit(self, "save_result", {result = result})
end

return Telemetry
