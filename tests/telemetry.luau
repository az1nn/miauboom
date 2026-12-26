local Telemetry = require("../src/server/Telemetry")
local RobloxAnalytics = require("../src/server/RobloxAnalytics")
local Rules = require("../src/shared/Rules")
local Save = require("../src/server/Save")

local function scheduler()
    local jobs = {}
    local function defer(job) table.insert(jobs, job) end
    local function run()
        local job = table.remove(jobs, 1)
        assert(job, "no worker scheduled")
        job()
    end
    return jobs, defer, run
end

local keys = {
    CustomField01 = {Name = "CustomField01"},
    CustomField02 = {Name = "CustomField02"},
    CustomField03 = {Name = "CustomField03"},
}
local service, player, calls = {}, {}, {}
function service:LogCustomEvent(subject, event, measurement, fields)
    assert(subject == player)
    table.insert(calls, {event = event, measurement = measurement, fields = fields})
end
local sink = assert(RobloxAnalytics.sink(service, player, 21, keys))
assert(not RobloxAnalytics.sink(service, player, "untrusted_build", keys))
local jobs, defer, run = scheduler()
local now = 100
local t = Telemetry.new(sink, function() return now end, defer)
assert(not t:care(1))
assert(t:ready() and not t:ready())
assert(not t:care(0) and not t:care(7) and not t:care(0 / 0) and not t:care("name"))
now += 3
assert(t:care(1) and t:care(2))
assert(not t:emit("session_ready", {UserId = "private"}))
assert(not t:emit("first_care", {elapsed_seconds = 3}))
assert(t:emit("care_completed", {care_kind = "play", name = "private", UserId = "private", inventory = {"private"}}))
assert(not t:emit("care_completed", {care_kind = "free text"}))
assert(not t:emit("unknown_event", {}))
assert(not t:emit("save_result", false))
assert(t:saveResult("ok") and not t:saveResult("private") and not t:saveResult({}))
assert(t:boom("boom_started", nil) and not t:boom("boom_completed", "private"))
assert(t:visit("coop", "full"))
assert(#calls == 0 and #jobs == 1)
run()
assert(t:pending() == 0 and #calls == 8)
assert(calls[1].event == "session_ready" and calls[2].event == "first_care" and calls[2].measurement == 3)
assert(calls[3].fields.CustomField02 == "food" and calls[4].fields.CustomField02 == "water")
assert(calls[5].fields.CustomField02 == "play" and calls[6].fields.CustomField02 == "ok")
assert(calls[7].fields.CustomField02 == "default" and calls[8].fields.CustomField02 == "coop:full")
for _, entry in calls do
    assert(entry.fields.CustomField01 == "1" and entry.fields.CustomField03 == "21")
    for key in entry.fields do
        assert(key == "CustomField01" or key == "CustomField02" or key == "CustomField03")
    end
end
-- Direct adapter calls are also subject to the same allowlist.
assert(not sink("care_completed", setmetatable({}, {__index = function() error("do not inspect") end})))
assert(not sink("first_care", {elapsed_seconds = 3600.1}))
assert(sink("first_care", {elapsed_seconds = 3600, name = "private"}))
assert(calls[#calls].measurement == 3600 and calls[#calls].fields.CustomField02 == nil)

local disabled = Telemetry.new(nil, function() return now end)
assert(not disabled:ready() and not disabled:care(1) and disabled:pending() == 0)
local failedScheduling = true
local stalled = Telemetry.new(sink, function() return now end, function(job)
    if failedScheduling then error("scheduler unavailable") end
    defer(job)
end)
assert(stalled:ready() and stalled:pending() == 1 and #jobs == 0)
failedScheduling = false
assert(stalled:flush())
run()
assert(stalled:pending() == 0)

local broken = true
local attempts, delivered = 0, 0
local queued = Telemetry.new(function(_, properties)
    assert(properties.schema_version == 1)
    attempts += 1
    if broken then coroutine.yield() error("native API unavailable") end
    delivered += 1
end, function() return now end, defer)
assert(queued:ready())
local worker = coroutine.create(table.remove(jobs, 1))
assert(coroutine.resume(worker) and attempts == 1 and coroutine.status(worker) == "suspended")

-- Simulate an accepted action and actual save while the analytics worker is suspended.
local store = {}
function store:GetAsync(key) return self[key] end
function store:UpdateAsync(key, transform)
    self[key] = transform(self[key])
    return self[key]
end
local session = assert(Save.open(store, "test", Rules.new, Rules.migrate))
assert(Rules.apply(session.profile, "care", 1))
assert(queued:care(1))
assert(Save.write(session, "test-write", session.profile))
assert(queued:saveResult("ok") and store.test.data.cat.poop)
assert(#jobs == 0 and attempts == 1)
assert(coroutine.resume(worker) and coroutine.status(worker) == "dead" and queued:pending() == 4)
for _ = 1, 66 do queued:emit("tutorial_step", {step = "ready"}) end
assert(queued:stats().queued == 64 and queued:stats().dropped == 6 and #jobs == 1)
broken = false
run()
assert(queued:pending() == 0 and delivered == 64)
assert(queued:care(2))
run()
assert(delivered == 65)

local diagnosed = Telemetry.new(sink, function() return now end, defer)
assert(diagnosed:ready() and diagnosed:rejected("INVALID_INPUT"))
now += 0.1
assert(not diagnosed:rejected("INVALID_INPUT") and diagnosed:rejected("NOT_AUTHORIZED"))
now += 60
assert(not diagnosed:rejected("INVALID_INPUT") and not diagnosed:rejected("private"))
run()
print("PASS: deferred analytics, native allowlist, queue/recovery, rejection suppression and gameplay/save isolation")