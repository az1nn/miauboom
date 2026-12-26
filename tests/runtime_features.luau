local Flags = require("../src/shared/FeatureFlags")
local Runtime = require("../src/shared/RuntimeFeatures")

local production = Runtime.resolve(Flags, false)
assert(production.visits == false and production.cozyAssets == false and production.premiumCosmetics == false)

local studio = Runtime.resolve(Flags, true)
assert(studio.visits == true and studio.cozyAssets == true and studio.premiumCosmetics == false)
assert(Flags.visits == false and Flags.cozyAssets == false)

local custom = Runtime.resolve({visits = false, cozyAssets = false, premiumCosmetics = true, ignored = "value"}, true)
assert(custom.visits and custom.cozyAssets and custom.premiumCosmetics and custom.ignored == nil)
print("PASS: production flags stay gated while Studio rehearses social and Cozy paths")
