local Commands = require("../src/server/CommandService")
local NameService = require("../src/server/NameService")
local Inventory = require("../src/shared/Inventory")
local Rules = require("../src/shared/Rules")
local Telemetry = require("../src/server/Telemetry")

local now = 0
local clock = function() return now end
local first = {profile = Rules.migrate(Rules.new("one"), "one"), revision = 0}
local second = {profile = Rules.migrate(Rules.new("two"), "two"), revision = 0}
local events = {}
first.telemetry = Telemetry.new(function(name, props)
    table.insert(events, {name, props})
end, clock, function(job) job() end)
first.telemetry:ready()
local names = NameService.new(function(_, name)
    if name == "Tudo bloqueado" then return "####" end
    if name == "Indisponível" then error("TextService unavailable") end
    return "Miau seguro"
end, function(session) return session == first or session == second end, clock, false)
local commands = Commands.new({rules = Rules, inventory = Inventory, names = names, clock = clock, minInterval = 0})
local function request(session, id, action, input, generation, revision)
    return commands:handle(session, {
        protocolVersion = 2, requestId = id, action = action, input = input,
        generation = generation or session.profile.cat.generation,
        expectedRevision = revision or session.commandRevision or 0,
    })
end

assert(request(first, "name-hostile", "name", "Tudo bloqueado").reasonCode == "UNAVAILABLE")
now += 3
assert(request(first, "name-outage", "name", "Indisponível").reasonCode == "UNAVAILABLE")
assert(first.profile.cat.filteredName == nil and first.profile.cat.name == "Mimo")
now += 3
assert(request(first, "name", "name", "Meu gatinho").status == "OK")
assert(first.profile.cat.filteredName == "Miau seguro" and second.profile.cat.name == "Mimo")

local careRevision = first.commandRevision
local care = request(first, "care", "care", 1)
assert(care.status == "OK" and first.profile.coins > 0 and first.profile.cat.xp > 0)
local coins, xp = first.profile.coins, first.profile.cat.xp
assert(request(first, "care", "care", 1, 1, careRevision).replay)
assert(request(first, "care-fast", "care", 1).reasonCode == "RATE_LIMITED")
now += 1
assert(request(first, "care-saturated", "care", 1).status == "REJECTED")
assert(first.profile.coins == coins and first.profile.cat.xp == xp and second.profile.coins == 0)
local cares = 0
for _, event in events do if event[1] == "care_completed" then cares += 1 end end
assert(cares == 1)

first.profile.coins = 100
assert(request(first, "buy", "buy", "scratcher").status == "OK")
coins = first.profile.coins
assert(coins < 100 and first.profile.inventory.owned.scratcher and not second.profile.inventory.owned.scratcher)
assert(request(first, "buy-again", "buy", "scratcher").status == "REJECTED" and first.profile.coins == coins)
local layoutRevision = first.profile.inventory.layoutRevision
assert(request(first, "place", "place", {slot = "toy", itemId = "scratcher", layoutRevision = layoutRevision}).status == "OK")
assert(request(first, "reset-stale", "place", {slot = "reset", layoutRevision = layoutRevision}).reasonCode == "STALE_REVISION")
assert(first.profile.inventory.layout.toy == "scratcher")

first.profile.cat.xp = 119
assert(request(first, "boom", "care", 2).status == "OK")
local cat = first.profile.cat
local selection = {boomId = cat.boomId, optionId = cat.boomOptions[1].optionId}
assert(request(first, "care-during-choose", "care", 3).reasonCode == "INVALID_PHASE")
assert(request(first, "tutorial-skip", "tutorial", "skip").status == "OK" and first.profile.ftue.dismissed)
assert(request(first, "without-motion", "preferences", {reducedMotion = true, soundEnabled = false}).status == "OK")
assert(request(first, "pick", "pick", selection).status == "OK")
assert(first.profile.cat.generation == 2 and first.profile.inventory.layout.toy == "scratcher")
assert(request(first, "stale-pick", "pick", selection, 1).reasonCode == "STALE_GENERATION")
assert(request(first, "tutorial-reopen", "tutorial", "reopen").status == "OK" and not first.profile.ftue.dismissed)
assert(first.profile.preferences.reducedMotion and not first.profile.preferences.soundEnabled and second.profile.cat.generation == 1)

local asyncNames = NameService.new(function(_, _)
    coroutine.yield()
    return "Nome atrasado"
end, function() return true end, clock, false)
local pending = coroutine.create(function()
    local ok, reason = asyncNames:rename(second, "Nome pendente")
    assert(not ok and reason == "STALE_GENERATION")
end)
assert(coroutine.resume(pending))
second.profile.cat = Rules.new("new").cat
assert(coroutine.resume(pending))
assert(second.profile.cat.filteredName == nil)

local failed = {profile = Rules.migrate(Rules.new("failed"), "failed"), revision = 0}
local criticalEvents = {}
failed.telemetry = Telemetry.new(function(name) table.insert(criticalEvents, name) end, clock, function(job) job() end)
failed.telemetry:ready()
failed.profile.cat.xp = 119
local failingCommands = Commands.new({rules = Rules, clock = clock, persist = function(session)
    session.failed = true
    return false, "CONFLICT"
end})
local notConfirmed = failingCommands:handle(failed, {
    protocolVersion = 2, requestId = "boom-write-failed", action = "care", input = 2,
    generation = 1, expectedRevision = 0,
})
assert(notConfirmed.status == "REJECTED" and notConfirmed.reasonCode == "CONFLICT" and failed.revision == 0)
assert(not failingCommands:handle(failed, "sync"))
for _, name in criticalEvents do assert(name ~= "care_completed" and name ~= "boom_started") end

print("PASS: owner isolation, filtering, exactly-once commands, stale layout/choice, FTUE and durable confirmation")
