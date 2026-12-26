local SessionWriter = require("../src/server/SessionWriter")

local calls, waits = {}, {}
local failures = {"UNAVAILABLE", "UNAVAILABLE"}
local function write(_, token, snapshot)
    table.insert(calls, {token, snapshot})
    local failure = table.remove(failures, 1)
    if failure then return false, failure end
    return true
end
local generated = 0
local writer = SessionWriter.new({write = write}, function()
    generated += 1
    return "attempt-" .. generated
end, function(delay)
    table.insert(waits, delay)
end, function() return 1 end)
local session = {store = {}, profile = {coins = 5}}
local candidate = {coins = 10}
local ok, persisted = writer:persist(session, candidate)
assert(ok and persisted == candidate and session.profile.coins == 5)
assert(#calls == 3 and generated == 1 and waits[1] == 1 and waits[2] == 2)
for _, call in calls do assert(call[1] == "attempt-1" and call[2] == candidate) end
session.writing = true
assert(not writer:persist(session, candidate) and #calls == 3 and not session.failed)
session.writing = false
failures = {"CONFLICT"}
local conflict, reason = writer:persist(session)
assert(not conflict and reason == "CONFLICT" and session.failed and #calls == 4 and #waits == 2)
assert(not writer:persist(session) and #calls == 4 and session.profile.coins == 5)
print("PASS: durable candidate isolation, ambiguous-write retry, and conflict fail-closed")
