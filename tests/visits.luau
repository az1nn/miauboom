local VisitPolicy = require("../src/shared/VisitPolicy")
local VisitService = require("../src/server/VisitService")
local CoopActivity = require("../src/shared/CoopActivity")

local clock = 10
local flags = {visits = true}
local service = VisitService.new({flags = flags, clock = function() return clock end, ttl = 30})
local profile = {
    coins = 999,
    cat = {
        generation = 3,
        stage = "adult",
        coat = 2,
        personalityId = "curious",
        filteredName = "Mimo",
        name = "not-public",
        stats = {10, 10, 10},
    },
    inventory = {layout = {toy = "scratcher", bed = "unknown", secret = "cushion"}},
}
local ok, pending = service:requestVisit(100, 200, {
    hostSession = "host-a",
    visitorSession = "guest-b",
    permission = "friends",
    capability = "view",
    requestId = "request-1",
})
assert(ok and pending.state == "pending")
local approved, active = service:approve(pending.visitId, 100, profile)
assert(approved and active.state == "active")
local projection = assert(service:projection(pending.visitId, 200))
assert(projection.generation == 3 and projection.displayName == "Mimo")
assert(projection.coins == nil and projection.stats == nil and projection.name == nil)
assert(projection.layout.toy == "scratcher" and projection.layout.bed == nil)
assert(projection.catAppearance.traits == nil or projection.catAppearance.traits.coat == 2)
assert(service:canAct(pending.visitId, 200, "view"))
assert(not service:canAct(pending.visitId, 200, "care"))
local beforeCoins = profile.coins
local forgedCommand = service:handle({userId = 200}, {action = "care", visitId = pending.visitId})
assert(not forgedCommand and profile.coins == beforeCoins)

-- Replay is idempotent; the host alone can revoke, and leave falls back solo.
local replay, replayed = service:requestVisit(100, 200, {permission = "friends", requestId = "request-1"})
assert(replay and replayed.visitId == pending.visitId)
local denied = service:revoke(pending.visitId, 200)
assert(not denied and select(2, service:revoke(pending.visitId, 200)) == "NOT_AUTHORIZED")
local revoked, solo = service:revoke(pending.visitId, 100)
assert(revoked and solo.mode == "solo" and service:get(pending.visitId, 200) == nil)

-- Disabled visits never mutate state and explicitly return solo fallback.
local disabled = VisitService.new({flags = {visits = false}, clock = function() return clock end})
local unavailable, reason, fallback = disabled:requestVisit(100, 200, {permission = "friends"})
assert(not unavailable and reason == "UNAVAILABLE" and fallback.mode == "solo")

-- TTL and disconnect are fail-closed for both sides.
local expiring = VisitService.new({flags = flags, clock = function() return clock end, ttl = 5})
local requested, visit = expiring:requestVisit(100, 201, {hostSession = "host-a", visitorSession = "guest-c", permission = "friends"})
assert(requested)
assert(expiring:approve(visit.visitId, 100, profile))
clock += 6
assert(expiring:get(visit.visitId, 201) == nil)
local requested2, visit2 = expiring:requestVisit(100, 202, {hostSession = "host-a", visitorSession = "guest-d", permission = "friends"})
assert(requested2 and expiring:approve(visit2.visitId, 100, profile))
local disconnected, count = expiring:disconnect("guest-d")
assert(disconnected and count == 1 and expiring:get(visit2.visitId, 202) == nil)

-- Cooperative reward is per actor and action, bounded, and replay-safe.
local owner = {cat = {xp = 100}, coins = 0}
local helper = {cat = {xp = 0}, coins = 0}
local activity = assert(CoopActivity.new("activity-1", 100, 200, {startedAt = clock, maxXp = 120}))
local helped, helperReward = activity:record(200, "action-helper", owner, helper, clock)
assert(helped and helperReward.helperCoins == 1 and helper.coins == 1)
assert(activity:record(200, "action-helper", owner, helper, clock))
assert(helper.coins == 1)
local cared, ownerReward = activity:record(100, "action-owner", owner, helper, clock)
assert(cared and ownerReward.ownerGrowth == 1 and owner.cat.xp == 101)
assert(activity:record(100, "action-owner", owner, helper, clock))
assert(owner.cat.xp == 101)
local forged = activity:completeBoom(200, "boom-helper", owner, clock)
assert(not forged and select(2, activity:completeBoom(200, "boom-helper-2", owner, clock)) == "NOT_AUTHORIZED")
local completed = activity:completeBoom(100, "boom-owner", owner, clock)
assert(completed and activity.state == "completed")
assert(not activity:record(200, "after-boom", owner, helper, clock))

-- Owner growth is capped at floor(95% of max XP); no reward leaks past the cap.
local cappedOwner = {cat = {xp = 114}, coins = 0}
local capped = assert(CoopActivity.new("activity-2", 1, 2, {startedAt = clock, maxXp = 120}))
assert(capped:record(1, "cap-action", cappedOwner, {coins = 0}, clock))
assert(cappedOwner.cat.xp == 114)

print("PASS: visits opt-in, consent, projection redaction, TTL, solo fallback and bounded coop")
return true
