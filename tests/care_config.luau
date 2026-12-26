local CareConfig = require("../src/shared/CareConfig")
local Rules = require("../src/shared/Rules")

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
assert(profile.cat.lastActionByKind.affection == 2)
local before = profile.cat.needs[1]
Rules.tick(profile)
assert(profile.cat.needs[1] == before - 8)
print("PASS: care config, decay bounds, preferences and non-farming affection")