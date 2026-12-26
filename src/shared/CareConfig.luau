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
CareConfig.diversityCap = 3

function CareConfig.decay(affection)
    local value = if type(affection) == "number" then affection else 1
    return math.max(CareConfig.minDecay, 9 - value)
end

function CareConfig.reward(index, luck, skillBonus)
    if type(index) ~= "number" or index < 1 or index > 6 then return 0 end
    return CareConfig.rewardBase + (if type(luck) == "number" then luck else 1) + (if type(skillBonus) == "number" then skillBonus else 0)
end

function CareConfig.growth(index, strength, skillBonus)
    if type(index) ~= "number" or index < 1 or index > 6 then return 0 end
    return CareConfig.growthBase + (if type(strength) == "number" then strength else 1) + (if type(skillBonus) == "number" then skillBonus else 0)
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