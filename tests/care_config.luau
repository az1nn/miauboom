local CareConfig = require("../src/shared/CareConfig")
local Rules = require("../src/shared/Rules")
local Save = require("../src/server/Save")

assert(CareConfig.tickSeconds == 5)
assert(CareConfig.decay(1) == 8 and CareConfig.decay(10) == 3)
assert(CareConfig.valid(1) and CareConfig.valid(6) and not CareConfig.valid(0) and not CareConfig.valid(7))
assert(CareConfig.reward(1, 2, 0) == 6)
assert(CareConfig.growth(4, 2, 3) == 10)
assert(CareConfig.validatePreferences({reducedMotion = true, soundEnabled = false}))
assert(not CareConfig.validatePreferences({reducedMotion = "yes"}))
local profile = Rules.new()
local coins, xp = profile.coins, profile.cat.xp
assert(Rules.apply(profile, "affection") and profile.coins == coins and profile.cat.xp == xp)
assert(Rules.apply(profile, "affection") and profile.coins == coins and profile.cat.xp == xp)
assert(not Rules.apply(profile, "affection", {coins = 1000}))
local before = profile.cat.needs[1]
Rules.tick(profile)
assert(profile.cat.needs[1] == before - 8)
for _ = 1, 30 do Rules.tick(profile) end
for _, need in profile.cat.needs do assert(need == 0) end
assert(Rules.apply(profile, "care", 1))
assert(not Rules.apply(profile, "care", 1) and Rules.apply(profile, "care", 4))
assert(Rules.apply(profile, "care", 6) and Rules.apply(profile, "care", 2, "once"))
local beforeCoins, beforeXP = profile.coins, profile.cat.xp
for _ = 1, 12 do Rules.tick(profile) end
assert(Rules.apply(profile, "care", 5))
beforeCoins += CareConfig.reward(5, 1)
beforeXP += CareConfig.growth(5, 1)
assert(not Rules.apply(profile, "care", 2, "once"))
assert(profile.coins == beforeCoins and profile.cat.xp == beforeXP)
local savedNeeds = table.clone(profile.cat.needs)
local store = {record = {version = Save.version, token = "care-save", updatedAt = 100, revision = 1, data = profile}}
function store:GetAsync() return self.record end
function store:UpdateAsync() error("reconnect should not write") end
local reloaded = assert(Save.open(store, "care", Rules.new, Rules.migrate)).profile
for index, value in ipairs(savedNeeds) do assert(reloaded.cat.needs[index] == value) end
assert(reloaded.cat.xp == beforeXP and not Rules.apply(reloaded, "care", 2, "once"))

local diverse = Rules.new()
local earned
for _, action in ipairs({1, 2, 3, 4, 5, 6}) do
    local ok, message = Rules.apply(diverse, "care", action, "round-one-" .. action)
    assert(ok)
    earned = message
end
assert(diverse.coins == 30 + CareConfig.diversityCap and string.find(earned, "variar", 1, true))
for _ = 1, 6 do Rules.tick(diverse) end
for _, action in ipairs({1, 2, 3, 4, 5, 6}) do assert(Rules.apply(diverse, "care", action)) end
assert(diverse.coins == 60 + CareConfig.diversityCap)

local repetitive = Rules.new()
for _ = 1, 3 do
    for _ = 1, 4 do Rules.tick(repetitive) end
    assert(Rules.apply(repetitive, "care", 1))
    assert(Rules.apply(repetitive, "care", 6))
end
assert(repetitive.coins == 30)
assert(next(repetitive.family.discoveredTraitIds) == nil)
for _ = 1, 4 do Rules.tick(repetitive) end
for _, action in ipairs({1, 2, 4, 3, 5, 6}) do assert(Rules.apply(repetitive, "care", action)) end
assert(repetitive.coins == 60 + CareConfig.diversityCap)
print("PASS: active tick, need caps, same-generation replay, and bounded variety")