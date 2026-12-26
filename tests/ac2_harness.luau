-- Deterministic rehearsal for MB-012-AC2. It proves session isolation and choose
-- persistence locally; real Studio/DataStore evidence is still required for PASS.
local Save = require("../src/server/Save")
local Rules = require("../src/shared/Rules")
local CommandService = require("../src/server/CommandService")

local store = {}
function store:GetAsync(key) return self[key] end
function store:UpdateAsync(key, transform)
    local nextValue = transform(self[key])
    if nextValue then self[key] = nextValue end
    return nextValue
end

local function open(key)
    return assert(Save.open(store, key, Rules.new, Rules.migrate))
end

local function service()
    return CommandService.new({rules = Rules, minInterval = 0, clock = function() return 1 end, snapshot = function(p)
        return {coins = p.coins, cat = {generation = p.cat.generation, xp = p.cat.xp, phase = p.cat.phase, boomId = p.cat.boomId, boomOptions = p.cat.boomOptions}}
    end})
end

local a = open("a")
local b = open("b")
a.profile.cat.xp = 119
local command = service()
local boom = command:handle(a, {protocolVersion = 2, requestId = "a-care", action = "care", generation = 1, expectedRevision = 0, input = 1})
assert(boom.status == "OK" and a.profile.cat.phase == "choose")
local boomId = a.profile.cat.boomId
local options = {a.profile.cat.boomOptions[1].optionId, a.profile.cat.boomOptions[2].optionId}
assert(Save.write(a, "a-token", a.profile))
assert(b.profile.coins == 0 and b.profile.cat.generation == 1)

local reconnected = open("a")
assert(reconnected.profile.cat.phase == "choose" and reconnected.profile.cat.boomId == boomId)
assert(reconnected.profile.cat.boomOptions[1].optionId == options[1] and reconnected.profile.cat.boomOptions[2].optionId == options[2])
local picked = command:handle(reconnected, {protocolVersion = 2, requestId = "a-pick", action = "pick", generation = 1, expectedRevision = reconnected.revision, input = options[1]})
assert(picked.status == "OK" and reconnected.profile.cat.generation == 2)
local stale = command:handle(reconnected, {protocolVersion = 2, requestId = "a-stale", action = "pick", generation = 1, expectedRevision = 0, input = options[2]})
assert(stale.status == "REJECTED" and (stale.reasonCode == "STALE_GENERATION" or stale.reasonCode == "STALE_REVISION"))
print("PASS: AC2 local rehearsal isolates A/B and preserves BOOM through reconnect; Studio/DataStore evidence still external")