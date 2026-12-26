local Rules = require("../src/shared/Rules")
local Village = require("../src/server/VisitService")

local function session(index, suffix, profile)
    return {userId = -index, sessionId = "session-" .. index .. (suffix or ""), profile = profile or Rules.new()}
end

local function harness(options)
    options = options or {}
    local key, now = 0, 10
    local state = {allowed = true, events = {}, updates = {}, slots = {}, locations = {}}
    local world = {}
    function world:assign(actor, slot)
        if state.assignError then error("world unavailable") end
        assert(not state.slots[slot])
        state.slots[slot], state.locations[actor] = actor, slot
        return true
    end
    function world:release(actor, slot)
        if state.slots[slot] == actor then state.slots[slot] = nil end
        state.locations[actor] = nil
        return true
    end
    function world:visit(actor, slot)
        state.locations[actor] = slot
        if state.visitError then error("placement unavailable") end
        return true
    end
    function world:returnHome(actor, slot)
        state.locations[actor] = slot
        return true
    end
    local service = Village.new({
        flags = {visits = options.enabled ~= false}, ttl = options.ttl, capacity = options.capacity,
        clock = function() return now end,
        newHandle = function() return "opaque" end, -- same entropy proves that handle generations are never reused
        canInteract = function(owner, visitor)
            if state.policyError then error("native policy unavailable") end
            if state.policy then return state.policy(owner, visitor) end
            return state.allowed
        end,
        send = function(actor, event) table.insert(state.events, {actor = actor, event = event}) end,
        onReward = function(actor, role) table.insert(state.updates, {actor = actor, role = role}) end,
        world = world,
    })
    function state.advance(delta) now += delta end
    function state.intent(actor, operation, values, requestId)
        local input = values or {}
        input.operation = operation
        key += 1
        return service:handle(actor, input, requestId or "test-request-" .. key)
    end
    function state.result(...)
        local ok, result = state.intent(...)
        assert(ok, tostring(result))
        return result
    end
    function state.denied(actor, operation, values, reason, requestId)
        local ok, returned, solo = state.intent(actor, operation, values, requestId)
        assert(not ok and returned == reason, tostring(returned))
        return solo
    end
    function state.target(actor, owner)
        for _, plot in state.result(actor, "list").plots do
            if state.slots[plot.slot] == owner then return plot.targetHandle end
        end
        return nil
    end
    function state.open(owner, visitor)
        local target = assert(state.target(visitor, owner))
        local pending = state.result(visitor, "request", {targetHandle = target})
        return state.result(owner, "approve", {visitId = pending.visit.visitId}).visit.visitId
    end
    return service, state
end

-- AC1/2/3/4/6: consent, least disclosure, authorization boundaries, fixed reactions and physical placement.
local service, h = harness()
local owner, visitor, outsider = session(1), session(2), session(3)
local home = owner.profile
home.coins = 999
home.cat.xp, home.cat.stage, home.cat.coat, home.cat.personalityId = 89, "adult", 2, "curious"
home.cat.name, home.cat.filteredName = "unfiltered", "owner-only-filter"
home.cat.traits = {coat = 2, eyes = 3, tail = 1, secret = 2}
home.inventory.owned = {scratcher = true, golden_bell = true}
home.inventory.layout = {toy = "scratcher", bed = "golden_bell", wall = "cushion", secret = "cushion"}
local ownerJoined, ownerPlot = service:join(owner)
local visitorJoined, visitorPlot = service:join(visitor)
assert(ownerJoined and visitorJoined and service:join(outsider) and ownerPlot.plotHandle ~= visitorPlot.plotHandle)
assert(h.locations[owner] ~= h.locations[visitor] and #h.result(visitor, "list").plots == 0)
assert(h.result(owner, "optIn", {enabled = true}).optedIn)
local target = assert(h.target(visitor, owner))
assert(target ~= ownerPlot.plotHandle and target ~= owner.sessionId)
h.allowed = false
assert(#h.result(outsider, "list").plots == 0)
assert(h.denied(outsider, "request", {targetHandle = target}, "NOT_AUTHORIZED").mode == "solo")
h.allowed = true
local pending = h.result(visitor, "request", {targetHandle = target}, "req-once")
local visitId = pending.visit.visitId
assert(pending.visit.state == "pending" and pending.visit.role == "visitor" and pending.projection == nil)
assert(h.events[#h.events].actor == owner and h.events[#h.events].event.visit.role == "owner")
h.denied(visitor, "request", {targetHandle = target}, "CONFLICT", "req-once")
assert(h.result(visitor, "request", {targetHandle = target}).visit.visitId == visitId)
h.denied(visitor, "view", {visitId = visitId}, "NOT_AUTHORIZED")
h.denied(visitor, "approve", {visitId = visitId}, "NOT_AUTHORIZED")
h.denied(outsider, "approve", {visitId = visitId}, "NOT_AUTHORIZED")
h.denied(table.clone(owner), "approve", {visitId = visitId}, "UNAVAILABLE")
h.denied(owner, "approve", {visitId = visitId, profile = visitor.profile}, "INVALID_INPUT")
assert(h.result(owner, "approve", {visitId = visitId}).visit.state == "active")
assert(h.locations[visitor] == ownerPlot.slot and h.locations[outsider] ~= ownerPlot.slot)
h.denied(outsider, "view", {visitId = visitId}, "NOT_AUTHORIZED")
local view = h.result(visitor, "view", {visitId = visitId}, "project-once")
local projection = view.projection
local allowedKeys = {projectionVersion = true, generation = true, catAppearance = true, generationSummary = true,
    layout = true, capabilities = true, allowBoomEffects = true}
for key in projection do assert(allowedKeys[key], key) end
assert(projection.generation == 1 and projection.generationSummary.stage == "adult" and projection.allowBoomEffects == false)
assert(projection.catAppearance.coat == 2 and projection.catAppearance.personalityId == "curious")
assert(projection.catAppearance.traits.eyes == 3 and projection.catAppearance.traits.secret == nil)
assert(projection.layout.toy == "scratcher" and projection.layout.bed == nil and projection.layout.wall == nil and projection.layout.secret == nil)
projection.layout.toy = "wrong"
assert(home.inventory.layout.toy == "scratcher")
for _, operation in {"care", "buy", "place", "pick", "boom"} do
    h.denied(visitor, operation, {visitId = visitId}, "INVALID_INPUT")
end
h.denied(visitor, "react", {visitId = visitId, reaction = "wave", text = "not allowed"}, "INVALID_INPUT")
h.denied(visitor, "react", {visitId = visitId, reaction = "made up"}, "INVALID_INPUT")
assert(h.result(visitor, "react", {visitId = visitId, reaction = "wave"}).reaction == "wave")
assert(h.events[#h.events].actor == owner and h.events[#h.events].event.reaction == "wave")
h.denied(visitor, "react", {visitId = visitId, reaction = "heart"}, "RATE_LIMITED")
assert(home.coins == 999 and visitor.profile.coins == 0 and home.cat.xp == 89)
h.denied(visitor, "revoke", {visitId = visitId}, "NOT_AUTHORIZED")
assert(h.result(owner, "revoke", {visitId = visitId}, "revoke-once").visit.state == "ended")
local leaveNotice = h.events[#h.events]
assert(leaveNotice.actor == visitor and leaveNotice.event.mode == "solo" and leaveNotice.event.reason == "REVOKED")
assert(h.locations[visitor] == visitorPlot.slot and h.locations[owner] == ownerPlot.slot)
assert(h.result(owner, "revoke", {visitId = visitId}, "revoke-once").visit.state == "ended")
h.denied(visitor, "view", {visitId = visitId}, "CONFLICT", "project-once")
h.denied(visitor, "view", {visitId = visitId}, "NOT_AUTHORIZED")
assert(h.result(owner, "optIn", {enabled = false}).mode == "solo")
assert(h.result(owner, "optIn", {enabled = true}).optedIn)
h.denied(visitor, "request", {targetHandle = target}, "NOT_AUTHORIZED")

-- AC3: guest leave, disconnect, rejoin, moderation failure, pending and active TTL.
local life, l = harness({ttl = 5})
local host, guest = session(11), session(12)
assert(life:join(host) and life:join(guest))
l.result(host, "optIn", {enabled = true})
local hostTarget = assert(l.target(guest, host))
local first = l.open(host, guest)
assert(l.result(guest, "leave", {visitId = first}, "left").mode == "solo")
assert(l.result(guest, "leave", {visitId = first}, "left").visit.state == "ended")
local second = l.open(host, guest)
assert(life:leave(host))
assert(l.events[#l.events].actor == guest and l.events[#l.events].event.reason == "DISCONNECTED")
l.denied(guest, "view", {visitId = second}, "NOT_AUTHORIZED")
local rehost = session(11, "-rejoin", host.profile)
assert(life:join(rehost))
l.result(rehost, "optIn", {enabled = true})
l.denied(guest, "request", {targetHandle = hostTarget}, "NOT_AUTHORIZED")
local third = l.open(rehost, guest)
l.policyError = true
l.denied(guest, "view", {visitId = third}, "NOT_AUTHORIZED")
assert(l.events[#l.events].actor == guest and l.events[#l.events].event.mode == "solo")
l.policyError = false
local fourth = l.open(rehost, guest)
l.advance(5)
life:sweep()
assert(l.events[#l.events].actor == guest and l.events[#l.events].event.reason == "EXPIRED")
l.denied(guest, "view", {visitId = fourth}, "NOT_AUTHORIZED")
local rehostTarget = assert(l.target(guest, rehost))
local oldPending = l.result(guest, "request", {targetHandle = rehostTarget}).visit.visitId
l.advance(5)
l.denied(rehost, "approve", {visitId = oldPending}, "NOT_AUTHORIZED")
local fifth = l.open(rehost, guest)
assert(life:leave(guest) and l.events[#l.events].actor == rehost)
assert(#l.result(rehost, "list").visits == 0)
assert(rehost.profile.coins == 0 and guest.profile.coins == 0 and fifth ~= oldPending)

-- AC3: a policy response that yielded cannot approve after the host opted out,
-- or authorize a replacement session with the same user identity.
local race, r = harness()
local raceHost, raceGuest = session(21), session(22)
assert(race:join(raceHost) and race:join(raceGuest))
r.result(raceHost, "optIn", {enabled = true})
local raceTarget = assert(r.target(raceGuest, raceHost))
local raceVisit = r.result(raceGuest, "request", {targetHandle = raceTarget}).visit.visitId
r.policy = function() coroutine.yield(); return true end
local approving = coroutine.create(function() r.denied(raceHost, "approve", {visitId = raceVisit}, "NOT_AUTHORIZED") end)
assert(coroutine.resume(approving))
assert(coroutine.status(approving) == "suspended")
r.result(raceHost, "optIn", {enabled = false})
assert(coroutine.resume(approving))
local raceReplacement = session(22, "-next", raceGuest.profile)
r.result(raceHost, "optIn", {enabled = true})
r.policy = nil
raceTarget = assert(r.target(raceGuest, raceHost))
r.policy = function() coroutine.yield(); return true end
local requesting = coroutine.create(function() r.denied(raceGuest, "request", {targetHandle = raceTarget}, "NOT_AUTHORIZED") end)
assert(coroutine.resume(requesting))
assert(coroutine.status(requesting) == "suspended")
assert(race:leave(raceGuest) and race:join(raceReplacement))
assert(coroutine.resume(requesting))
r.policy = nil
assert(#r.result(raceHost, "list").visits == 0)

-- AC4/5/8: rewards use current profiles and generations, persist their per-role
-- cap with each cat, and do not substitute for ordinary owner care/BOOM.
local reward, g = harness()
local receiver, helper, secondHelper = session(31), session(32), session(33)
local receiverProfile, helperProfile = receiver.profile, helper.profile
receiverProfile.cat.xp = 113.75
assert(reward:join(receiver) and reward:join(helper) and reward:join(secondHelper))
g.result(receiver, "optIn", {enabled = true})
local ready = g.open(receiver, helper)
local forThird = g.open(receiver, secondHelper)
g.denied(receiver, "help", {visitId = ready}, "NOT_AUTHORIZED")
g.denied(secondHelper, "help", {visitId = ready}, "NOT_AUTHORIZED")
receiver.committing = true
g.denied(helper, "help", {visitId = ready}, "UNAVAILABLE")
receiver.committing = false
local priorHelperXp = helperProfile.cat.xp
local granted = g.result(helper, "help", {visitId = ready}, "help-once")
assert(granted.reward.helperCoins == 1 and granted.reward.ownerCoins == nil and granted.reward.ownerGrowth == nil)
assert(receiverProfile.cat.xp == 114 and receiverProfile.cat.phase == "care" and receiverProfile.cat.boomId == nil)
assert(receiverProfile.coins == 1 and helperProfile.coins == 1 and helperProfile.cat.xp == priorHelperXp)
assert(g.updates[1].actor == receiver and g.updates[1].role == "owner")
assert(g.updates[2].actor == helper and g.updates[2].role == "visitor")
g.denied(helper, "help", {visitId = ready}, "CONFLICT", "help-once")
g.denied(helper, "help", {visitId = ready}, "NOT_ELIGIBLE")
g.denied(secondHelper, "help", {visitId = forThird}, "NOT_ELIGIBLE")
assert(reward:leave(helper))
local helperAgain = session(32, "-rejoin", helperProfile)
assert(reward:join(helperAgain))
g.result(secondHelper, "optIn", {enabled = true})
local toDifferentHome = g.open(secondHelper, helperAgain)
g.denied(helperAgain, "help", {visitId = toDifferentHome}, "NOT_ELIGIBLE")
assert(secondHelper.profile.coins == 0 and secondHelper.profile.cat.xp == 0)
assert(reward:leave(receiver))
local receiverAgain = session(31, "-rejoin", receiverProfile)
assert(reward:join(receiverAgain))
g.result(receiverAgain, "optIn", {enabled = true})
local toSameHome = g.open(receiverAgain, secondHelper)
g.denied(secondHelper, "help", {visitId = toSameHome}, "NOT_ELIGIBLE")
assert(receiverProfile.coins == 1 and helperProfile.coins == 1 and #g.updates == 2)
assert(Rules.apply(receiverProfile, "care", 1) and receiverProfile.cat.phase == "choose")
assert(secondHelper.profile.coins == 0 and secondHelper.profile.cat.phase == "care" and helperProfile.coins == 1)
g.denied(secondHelper, "help", {visitId = toSameHome}, "INVALID_PHASE")
receiverProfile.cat.generation += 1
g.denied(secondHelper, "view", {visitId = toSameHome}, "NOT_AUTHORIZED")
local capped, c = harness()
local full, fresh = session(34), session(35)
full.profile.cat.xp = 114
assert(capped:join(full) and capped:join(fresh))
c.result(full, "optIn", {enabled = true})
local capVisit = c.open(full, fresh)
c.denied(fresh, "help", {visitId = capVisit}, "NOT_ELIGIBLE")
assert(full.profile.cat.xp == 114 and full.profile.coins == 0 and fresh.profile.coins == 0)
full.profile.cat.xp = 29
assert(c.result(fresh, "help", {visitId = capVisit}).reward.helperCoins == 1)
assert(full.profile.cat.stage == "young" and full.profile.cat.points == 1 and full.profile.cat.phase == "care")

-- AC4: a fresh owner BOOM emits one isolated cue to an active, currently
-- permitted observer who opted in, not to pending, muted-by-preference or blocked sessions.
local cues, b = harness()
local booming, watching, default, reduced, blocked, unwelcome = session(41), session(42), session(43), session(44), session(45), session(46)
for _, actor in {booming, watching, default, reduced, blocked, unwelcome} do assert(cues:join(actor)) end
booming.profile.cat.xp = 114
reduced.profile.preferences = {reducedMotion = true}
b.result(booming, "optIn", {enabled = true})
assert(b.result(watching, "effects", {enabled = true}).effectsEnabled)
assert(not b.result(reduced, "effects", {enabled = true}).effectsEnabled)
assert(b.result(blocked, "effects", {enabled = true}).effectsEnabled)
b.result(unwelcome, "effects", {enabled = true})
local watchingVisit = b.open(booming, watching)
local defaultVisit = b.open(booming, default)
b.open(booming, reduced)
b.open(booming, blocked)
b.result(unwelcome, "request", {targetHandle = assert(b.target(unwelcome, booming))})
assert(b.result(watching, "view", {visitId = watchingVisit}).projection.allowBoomEffects)
assert(not b.result(default, "view", {visitId = defaultVisit}).projection.allowBoomEffects)
assert(not b.result(default, "list").effectsEnabled)
cues:ownerBoom(booming) -- no actual BOOM yet
assert(Rules.apply(booming.profile, "care", 1) and booming.profile.cat.phase == "choose")
local ownerCoins = booming.profile.coins
local watchPosition, reducedPosition, defaultPosition = b.locations[watching], b.locations[reduced], b.locations[default]
b.policy = function(_, guestActor) return guestActor ~= blocked end
cues:ownerBoom(booming)
cues:ownerBoom(booming) -- a repeated commit notification cannot repeat the effect
local cueCount = 0
for _, notification in b.events do
    local event = notification.event
    if event.operation == "boom" then
        cueCount += 1
        assert(notification.actor == watching and event.visit.visitId == watchingVisit and event.projection == nil)
    end
end
assert(cueCount == 1 and booming.profile.coins == ownerCoins)
assert(b.locations[watching] == watchPosition and b.locations[reduced] == reducedPosition and b.locations[default] == defaultPosition)
for _, actor in {watching, default, reduced, blocked, unwelcome} do
    assert(actor.profile.cat.phase == "care" and actor.profile.cat.xp == 0 and actor.profile.coins == 0)
end

-- AC7: flags off, bounded residency and placement failure degrade without rewards.
local disabled, d = harness({enabled = false})
local soloActor = session(50)
local canJoin, why, alone = disabled:join(soloActor)
assert(not canJoin and why == "UNAVAILABLE" and alone.mode == "solo" and next(d.locations) == nil)
assert(d.denied(soloActor, "list", nil, "UNAVAILABLE").mode == "solo")
soloActor.profile.cat.needs[1] = 0
assert(Rules.apply(soloActor.profile, "care", 1) and soloActor.profile.cat.xp > 0)
local small, f = harness({capacity = 2})
local one, two, three = session(51), session(52), session(53)
f.assignError = true
assert(not small:join(one) and next(f.slots) == nil)
f.assignError = false
assert(small:join(one) and small:join(two) and not small:join(three))
f.result(one, "optIn", {enabled = true})
local oneTarget = assert(f.target(two, one))
local waiting = f.result(two, "request", {targetHandle = oneTarget}).visit.visitId
f.visitError = true
assert(f.denied(one, "approve", {visitId = waiting}, "UNAVAILABLE").mode == "solo")
assert(f.locations[two] == 2 and #f.result(two, "list").visits == 0)
assert(one.profile.coins == 0 and two.profile.coins == 0)
assert(small:leave(one) and small:join(three) and f.locations[three] == 1)
f.denied(two, "request", {targetHandle = oneTarget}, "NOT_AUTHORIZED")

local bounded, spam = harness()
local resident = session(54)
assert(bounded:join(resident))
for _ = 1, 24 do spam.result(resident, "list") end
spam.denied(resident, "list", nil, "RATE_LIMITED")
assert(spam.result(resident, "optIn", {enabled = false}).mode == "solo")
spam.advance(10)
assert(spam.result(resident, "list").mode == "village")

print("PASS: MB-010 village consent, private projection, lifecycle, bounded rewards, BOOM cue and solo fallback")
return true
