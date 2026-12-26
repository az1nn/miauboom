local Catalog = require("../src/shared/SkillCatalog")
local Effects = require("../src/shared/EffectResolver")

assert(Catalog.version == 1 and #Catalog.ids == 3)
assert(Catalog.ids[1] == "purr" and Catalog.ids[2] == "hunter" and Catalog.ids[3] == "napper")

-- Legacy [strength, luck, affection] values survive migration while the two
-- semantic additions start at one.  Re-running the pure conversion is stable.
local legacyStats = {2, 5, 7}
local stats = Catalog.normalizeStats(legacyStats)
assert(stats.strength == 2 and stats.luck == 5 and stats.affection == 7)
assert(stats.agility == 1 and stats.intelligence == 1)
local repeated = Catalog.normalizeStats(stats)
for _, key in ipairs(Catalog.statIds) do assert(repeated[key] == stats[key]) end
assert(Catalog.normalizeStats({strength = 11, luck = 0}).strength == 10)
assert(Catalog.normalizeStats({strength = 11, luck = 0}).luck == 1)

-- Unspent points are carried by the family, but the transfer is bounded.
assert(Catalog.capBankedPoints(0) == 0)
assert(Catalog.capBankedPoints(2) == 2)
assert(Catalog.capBankedPoints(3) == 3)
assert(Catalog.capBankedPoints(99) == Catalog.maxBankedPoints)
assert(Catalog.capBankedPoints(-4) == 0)

for _, id in ipairs(Catalog.ids) do
    local skill = assert(Catalog.get(id))
    assert(skill.id == id and skill.paid == false and skill.essentialCare == false)
    assert(type(skill.unlockCondition) == "table" and #skill.effectIds == 1)
    assert(#skill.effects == 1 and type(skill.effects[1].effectId) == "string")
end
assert(Catalog.normalize("Ronronar") == "purr")
assert(Catalog.normalize("Caçador") == "hunter")
assert(Catalog.normalize("Que soneca!") == "napper")
assert(Catalog.normalizeSkills({true, true, false}).purr)
assert(Catalog.normalizeSkills({true, true, false}).hunter)
assert(not Catalog.normalizeSkills({true, true, false}).napper)

-- Unlocks need a server-produced context.  A forged client label or an
-- unauthoritative BOOM option cannot release a skill.
assert(Catalog.canUnlock("purr", {founder = true}))
assert(not Catalog.canUnlock("hunter", {optionIndex = 1, phase = "choose"}))
assert(Catalog.canUnlock("hunter", {authoritative = true, optionIndex = 1, phase = "choose", generation = 1}))
assert(Catalog.canUnlock("napper", {authoritative = true, optionIndex = 2, phase = "boom", generation = 4}))
assert(not Catalog.canUnlock("unknown", {founder = true}))

-- Effects are deterministic, additive, and never mutate the caller's input.
local context = {skillIds = {"purr", "hunter", "hunter"}, action = "play", energyCost = 20, reward = 4, growth = 5}
local first = Effects.compute(context)
local second = Effects.compute(context)
assert(first.energyCost == 10 and first.reward == 4 and first.growth == 5)
assert(first.energyDiscount == 10 and #first.applied == 1)
assert(first.energyCost == second.energyCost and first.reward == second.reward and first.growth == second.growth)
assert(context.energyCost == 20 and context.reward == 4 and #context.skillIds == 3)

local clean = Effects.compute({skills = {"hunter"}, action = "clean_pee", reward = 4, growth = 5})
assert(clean.reward == 7 and clean.growth == 5 and clean.energyCost == 0)
local duplicateClean = Effects.compute({skills = {"hunter", "Caçador"}, action = "clean_poop", reward = 4})
assert(duplicateClean.reward == 7 and duplicateClean.rewardBonus == 3)
local sleep = Effects.compute({skillIds = {"napper"}, action = "sleep", reward = 4, growth = 5})
assert(sleep.reward == 4 and sleep.growth == 8 and sleep.growthBonus == 3)

-- Malformed or extreme bases clamp safely; effects never make energy negative
-- and never exceed their configured additive caps.
local bounded = Effects.compute({skills = {"purr", "hunter", "napper"}, action = "play", energyCost = -50, reward = math.huge, growth = 0 / 0})
assert(bounded.energyCost == 0 and bounded.reward == 0 and bounded.growth == 0)
assert(bounded.energyDiscount <= Effects.maxEnergyDiscount)
assert(bounded.rewardBonus <= Effects.maxRewardBonus and bounded.growthBonus <= Effects.maxGrowthBonus)
assert(bounded.eligible and bounded.essentialCare)

print("PASS: skill IDs, legacy stat normalization, point cap, unlock authority, replay and bounded effects")
