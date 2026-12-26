local CommandService = require("../src/server/CommandService")
local Rules = {
    apply = function(profile, action, input)
        if action ~= "care" then return false, "INVALID_INPUT" end
        profile.coins += input
        return true, "accepted"
    end,
}
local clock = 0
local service = CommandService.new({
    rules = Rules,
    clock = function() return clock end,
    minInterval = 0,
    snapshot = function(profile) return {coins = profile.coins} end,
})
local a = {profile = {coins = 0, cat = {generation = 1, phase = "care"}}, revision = 0}
local b = {profile = {coins = 0, cat = {generation = 1, phase = "care"}}, revision = 0}
local first = service:handle(a, {protocolVersion = 2, requestId = "a-1", action = "care", generation = 1, expectedRevision = 0, input = 2})
assert(first.status == "OK" and a.profile.coins == 2 and b.profile.coins == 0 and a.revision == 1)
local replay = service:handle(a, {protocolVersion = 2, requestId = "a-1", action = "care", generation = 1, expectedRevision = 0, input = 2})
assert(replay.status == "OK" and replay.snapshot.coins == 2 and a.profile.coins == 2)
local staleGeneration = service:handle(a, {protocolVersion = 2, requestId = "a-2", action = "care", generation = 2, expectedRevision = 1, input = 2})
assert(staleGeneration.reasonCode == "STALE_GENERATION")
local staleRevision = service:handle(a, {protocolVersion = 2, requestId = "a-3", action = "care", generation = 1, expectedRevision = 0, input = 2})
assert(staleRevision.reasonCode == "STALE_REVISION")
local legacy = service:handle(b, "care", 3, 1)
assert(legacy.status == "OK" and b.profile.coins == 3)
local malformed = service:handle(b, {protocolVersion = 2, requestId = "bad", action = "care", input = 1 / 0})
assert(malformed.status == "REJECTED" and malformed.reasonCode == "INVALID_INPUT")
print("PASS: command boundary isolation, generation/revision guards and idempotent replay")