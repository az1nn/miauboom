local Telemetry = require("../src/server/Telemetry")
local Funnel = require("../src/shared/Funnel")

local now = 100
local calls = {}
local telemetry = Telemetry.new(function(event, properties)
    table.insert(calls, {event = event, properties = properties})
end, function() return now end)

assert(telemetry:ready())
assert(telemetry:care(1))
assert(telemetry:emit("care_completed", {care_kind = "food", UserId = 7, text = "private"}))
assert(telemetry:emit("care_completed", {care_kind = "water", UserId = 7, chat = "secret"}))
for _, entry in calls do
    for key in entry.properties do
        assert(key == "schema_version" or key == "elapsed_seconds" or key == "care_kind")
    end
end
assert(calls[#calls].properties.care_kind == "water")
assert(not telemetry:emit("care_completed", {care_kind = "free text"}))
assert(not telemetry:emit("unknown_event", {}))

local broken = true
local queued = Telemetry.new(function()
    if broken then error("sink unavailable") end
end, function() return now end)
assert(not queued:ready())
for _ = 1, 70 do queued:emit("tutorial_step", {step = "ready"}) end
local queueStats = queued:stats()
assert(queueStats.queued == 64)
assert(queueStats.dropped == 7)
broken = false
assert(queued:flush())
assert(queued:pending() == 0)

local rejectNow = 200
local rejected = Telemetry.new(function(event, properties)
    table.insert(calls, {event = event, properties = properties})
end, function() return rejectNow end)
assert(rejected:ready())
assert(rejected:rejected("INVALID_INPUT"))
rejectNow += 0.1
assert(not rejected:rejected("INVALID_INPUT"))
assert(rejected:rejected("NOT_AUTHORIZED"))
rejectNow += 0.2
assert(rejected:rejected("INVALID_INPUT"))
assert(not rejected:rejected("not an error"))

local start = 1_000_000
local funnel = Funnel.new(function() return start end)
assert(funnel:start("one", "v1", start))
assert(funnel:start("one", "v1", start))
assert(funnel:record("one", "session_ready", start))
assert(not funnel:record("one", "session_ready", start))
assert(funnel:activity("one", start + Funnel.day))
local small = funnel:report("v1", start + Funnel.day * 7)
assert(small.status == "N/A")
assert(small.denominator == 1)
assert(small.d1 == "N/A" and small.d7 == "N/A")

for i = 2, 30 do
    local id = "session-" .. i
    assert(funnel:start(id, "v1", start))
    assert(funnel:record(id, "session_ready", start))
    assert(funnel:activity(id, start + Funnel.day))
    if i % 2 == 0 then assert(funnel:activity(id, start + Funnel.day * 7)) end
end
assert(funnel:start("other", "v2", start))
local report = funnel:report("v1", start + Funnel.day * 7)
assert(report.status == "OK")
assert(report.denominator == 30)
assert(report.session_denominator == 31)
assert(report.cohort_denominator == 30)
assert(report.d1_sessions == 30)
assert(report.d7_sessions == 15)
assert(report.d1 == 1)
assert(report.d7 == 0.5)
assert(report.event_rates.session_ready == 1)
local all = funnel:report(nil, start + Funnel.day * 7)
assert(all.denominator == 31 and all.cohort_denominator == 31)

print("PASS: telemetry privacy, bounded queue, sink failure, rejection suppression, funnel cohorts and D1/D7 N/A")
