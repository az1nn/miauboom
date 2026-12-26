local CareConfig = {}

CareConfig.version = 1
CareConfig.tickSeconds = 5
CareConfig.minDecay = 3
CareConfig.maxNeed = 100
CareConfig.affectionAction = "affection"
CareConfig.actions = {"food", "water", "play", "sleep", "clean_pee", "clean_poop"}
CareConfig.cooldowns = {food = 0.5, water = 0.5, play = 0.5, sleep = 0.5, clean_pee = 0.25, clean_poop = 0.25, affection = 0.25}
CareConfig.rewardBase = 4
CareConfig.growthBase = 5
CareConfig.diversityWindow = 6
CareConfig.diversityKinds = 4
CareConfig.diversityCap = 3
CareConfig.satisfiedAbove = 75
CareConfig.satisfactionGain = 45
CareConfig.playMinimumRest = 20
CareConfig.playEnergyCost = 20

local function stat(value)
    if type(value) ~= "number" or value ~= value then return 1 end
    return math.clamp(math.floor(value), 1, 10)
end

local function bonus(value)
    if type(value) ~= "number" or value ~= value then return 0 end
    return math.clamp(math.floor(value), 0, 3)
end

function CareConfig.decay(affection)
    return math.max(CareConfig.minDecay, 9 - stat(affection))
end

function CareConfig.reward(index, luck, skillBonus)
    if not CareConfig.valid(index) then return 0 end
    return CareConfig.rewardBase + stat(luck) + bonus(skillBonus)
end

function CareConfig.growth(index, strength, skillBonus)
    if not CareConfig.valid(index) then return 0 end
    return CareConfig.growthBase + stat(strength) + bonus(skillBonus)
end

function CareConfig.kind(index)
    return CareConfig.actions[index]
end

function CareConfig.valid(index)
    return type(index) == "number" and index % 1 == 0 and index >= 1 and index <= #CareConfig.actions
end

function CareConfig.validatePreferences(preferences)
    return type(preferences) == "table"
        and (preferences.reducedMotion == nil or type(preferences.reducedMotion) == "boolean")
        and (preferences.soundEnabled == nil or type(preferences.soundEnabled) == "boolean")
end

return CareConfig