local shared = if script then script.Parent else nil
local Catalog = require(if shared then shared.SkillCatalog else "./SkillCatalog")
local CareConfig = require(if shared then shared.CareConfig else "./CareConfig")

local Resolver = {}
Resolver.version = 1
Resolver.maxSkillEnergyDiscount = 10
Resolver.maxAgilityDiscount = 5
Resolver.maxEnergyDiscount = Resolver.maxSkillEnergyDiscount + Resolver.maxAgilityDiscount
Resolver.maxRewardBonus = 3
Resolver.maxGrowthBonus = 3

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function numberOr(value, fallback)
    return if finite(value) then value else fallback
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, numberOr(value, minimum)))
end

local function actionIndex(context)
    local value = context.actionIndex or context.index
    if type(value) == "number" and value % 1 == 0 then return value end
    return nil
end

local function normalizedAction(context)
    local value = context.action or context.kind
    if type(value) == "number" then return tostring(value) end
    if type(value) ~= "string" then return nil end
    local lowered = string.lower(value)
    if lowered == "care" and actionIndex(context) then return tostring(actionIndex(context)) end
    if lowered == "brincar" then return "play" end
    if lowered == "dormir" then return "sleep" end
    if lowered == "limpar xixi" or lowered == "limpar cocô" or lowered == "limpar coco" then return "clean" end
    if lowered == "clean_pee" or lowered == "clean_poop" then return "clean" end
    return lowered
end

local function matches(action, expected)
    if expected == "play" then return action == "play" or action == "3" end
    if expected == "sleep" then return action == "sleep" or action == "nap" or action == "4" end
    if expected == "clean" then return action == "clean" or action == "5" or action == "6" end
    return action == expected
end

local function skillSet(context)
    return Catalog.normalizeSkills(context.skillIds or context.skills or context.ownedSkills or {})
end

local function baseEnergy(context, action)
    if finite(context.energyCost) then return math.max(0, context.energyCost) end
    if finite(context.baseEnergyCost) then return math.max(0, context.baseEnergyCost) end
    if finite(context.baseEnergy) then return math.max(0, context.baseEnergy) end
    return if action == "play" or action == "3" then CareConfig.playEnergyCost else 0
end

local function addApplied(result, skillId, effectId)
    table.insert(result.applied, {skillId = skillId, effectId = effectId})
end

-- Resolve all skill effects without mutating the profile or context.  Every
-- effect is additive, duplicate skill IDs are collapsed, and each output is
-- clamped to a finite gameplay bound.
function Resolver.compute(context)
    context = if type(context) == "table" then context else {}
    local action = normalizedAction(context)
    local skills = skillSet(context)
    local result = {
        action = action,
        energyCost = baseEnergy(context, action),
        reward = math.max(0, numberOr(context.reward or context.baseReward, 0)),
        growth = math.max(0, numberOr(context.growth or context.baseGrowth, 0)),
        decay = math.max(0, numberOr(context.decay or context.baseDecay, 0)),
        energyDiscount = 0,
        rewardBonus = 0,
        growthBonus = 0,
        applied = {},
        eligible = true,
        essentialCare = context.essentialCare ~= false,
    }

    local seenEffects = {}
    for skillId in pairs(skills) do
        local definition = Catalog.get(skillId)
        if definition and definition.paid == false then
            for _, configured in ipairs(definition.effects) do
                local effectId = configured.effectId
                if not seenEffects[effectId] and matches(action, configured.action) then
                    seenEffects[effectId] = true
                    local amount = math.max(0, numberOr(configured.amount, 0))
                    local cap = math.max(0, numberOr(configured.cap, amount))
                    amount = math.min(amount, cap)
                    if configured.kind == "energy_discount" then
                        result.energyDiscount = math.min(Resolver.maxSkillEnergyDiscount, result.energyDiscount + amount)
                        addApplied(result, skillId, effectId)
                    elseif configured.kind == "reward_bonus" then
                        result.rewardBonus = math.min(Resolver.maxRewardBonus, result.rewardBonus + amount)
                        addApplied(result, skillId, effectId)
                    elseif configured.kind == "growth_bonus" then
                        result.growthBonus = math.min(Resolver.maxGrowthBonus, result.growthBonus + amount)
                        addApplied(result, skillId, effectId)
                    end
                end
            end
        end
    end

    if matches(action, "play") then
        result.energyDiscount += math.min(Resolver.maxAgilityDiscount, Catalog.capStat(context.agility) - 1)
    end
    result.energyCost = math.max(0, result.energyCost - result.energyDiscount)
    result.reward = result.reward + result.rewardBonus
    result.growth = result.growth + result.growthBonus
    return result
end

Resolver.resolve = Resolver.compute
Resolver.preview = Resolver.compute
Resolver.apply = Resolver.compute

function Resolver.energyCost(context)
    return Resolver.compute(context).energyCost
end

function Resolver.reward(context)
    return Resolver.compute(context).reward
end

function Resolver.growth(context)
    return Resolver.compute(context).growth
end

return Resolver
