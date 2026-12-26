local Catalog = {}

Catalog.version = 1
Catalog.maxStat = 10
Catalog.minStat = 1
Catalog.maxBankedPoints = 3
Catalog.statIds = {"strength", "luck", "affection", "agility", "intelligence"}
Catalog.statNames = {"Força", "Sorte", "Carinho", "Agilidade", "Inteligência"}
Catalog.statPresentation = {
    strength = {label = "stat.strength", effect = "stat.strength.effect"},
    luck = {label = "stat.luck", effect = "stat.luck.effect"},
    affection = {label = "stat.affection", effect = "stat.affection.effect"},
    agility = {label = "stat.agility", effect = "stat.agility.effect"},
    intelligence = {label = "stat.intelligence", effect = "stat.intelligence.effect"},
}

-- IDs are storage keys.  Display names and localization keys are deliberately
-- separate so changing Portuguese copy never changes a saved skill.
Catalog.ids = {"purr", "hunter", "napper"}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function clamp(value, minimum, maximum)
    if not finite(value) then return minimum end
    value = math.floor(value)
    return math.max(minimum, math.min(maximum, value))
end

local function requirement(kind, data)
    local result = {kind = kind}
    for key, value in data or {} do result[key] = value end
    return result
end

local function effect(effectId, kind, action, amount, cap)
    return {
        effectId = effectId,
        id = effectId,
        kind = kind,
        action = action,
        amount = amount,
        cap = cap,
    }
end

Catalog.entries = {
    purr = {
        id = "purr",
        name = "Ronronar",
        displayName = "Ronronar",
        localizationKey = "skill.purr",
        effectLocalizationKey = "skill.purr.effect",
        presentationId = "purr",
        paid = false,
        essentialCare = false,
        -- The founder owns this skill.  It is not a purchase and it never
        -- gates a care action.
        requirements = {requirement("founder", {founder = true})},
        effects = {effect("play_energy_discount", "energy_discount", "play", 10, 10)},
    },
    hunter = {
        id = "hunter",
        name = "Caçador",
        displayName = "Caçador",
        localizationKey = "skill.hunter",
        effectLocalizationKey = "skill.hunter.effect",
        presentationId = "hunter",
        paid = false,
        essentialCare = false,
        -- This reward is visible on the server-materialized left option.
        requirements = {requirement("boom_option", {optionIndex = 1, minGeneration = 1})},
        effects = {effect("clean_reward_bonus", "reward_bonus", "clean", 3, 3)},
    },
    napper = {
        id = "napper",
        name = "Que soneca!",
        displayName = "Que soneca!",
        localizationKey = "skill.napper",
        effectLocalizationKey = "skill.napper.effect",
        presentationId = "napper",
        paid = false,
        essentialCare = false,
        requirements = {requirement("boom_option", {optionIndex = 2, minGeneration = 1})},
        effects = {effect("sleep_growth_bonus", "growth_bonus", "sleep", 3, 3)},
    },
}

-- Existing saves used labels and a boolean array.  These aliases are input
-- compatibility only; canonical output always uses the IDs above.
Catalog.aliases = {
    ronronar = "purr",
    ["Ronronar"] = "purr",
    cacador = "hunter",
    ["Caçador"] = "hunter",
    que_soneca = "napper",
    ["Que soneca!"] = "napper",
    sleepy = "napper",
}
Catalog.byLegacyIndex = {[1] = "purr", [2] = "hunter", [3] = "napper"}
for _, id in ipairs(Catalog.ids) do
    local definition = Catalog.entries[id]
    definition.unlockCondition = definition.requirements[1]
    definition.effectIds = {}
    for _, configured in ipairs(definition.effects) do
        table.insert(definition.effectIds, configured.effectId)
    end
end

Catalog.catalog = Catalog.entries
Catalog.definitions = Catalog.entries

function Catalog.normalize(id)
    if type(id) ~= "string" then return nil end
    if Catalog.entries[id] then return id end
    return Catalog.aliases[id]
end

function Catalog.get(id)
    local canonical = Catalog.normalize(id)
    return canonical and Catalog.entries[canonical] or nil
end

function Catalog.isValid(id)
    return Catalog.normalize(id) ~= nil
end

function Catalog.copyIds(values)
    local result = {}
    for _, id in ipairs(values or {}) do
        local canonical = Catalog.normalize(id)
        if canonical then table.insert(result, canonical) end
    end
    return result
end

-- Return a canonical set from either the old [boolean, ...] shape, a map, or
-- a list of stable IDs.  Unknown IDs are ignored rather than becoming owned.
function Catalog.normalizeSkills(skills)
    local result = {}
    if type(skills) ~= "table" then return result end
    for key, value in pairs(skills) do
        local canonical
        if type(key) == "number" and value == true then
            canonical = Catalog.byLegacyIndex[key]
        elseif type(key) == "string" and value == true then
            canonical = Catalog.normalize(key)
        elseif type(value) == "string" then
            canonical = Catalog.normalize(value)
        end
        if canonical then result[canonical] = true end
    end
    return result
end

function Catalog.hasSkill(skills, skillId)
    local canonical = Catalog.normalize(skillId)
    if not canonical or type(skills) ~= "table" then return false end
    if skills[canonical] == true or skills[skillId] == true then return true end
    for index, id in pairs(Catalog.byLegacyIndex) do
        if id == canonical and skills[index] == true then return true end
    end
    return false
end

-- The semantic stat map is the migration boundary used by the server.  The
-- first three values preserve the legacy array; Agility and Intelligence start
-- at one unless a v2 map already contains them.
function Catalog.normalizeStats(stats)
    local result = {}
    for _, id in ipairs(Catalog.statIds) do result[id] = Catalog.minStat end
    if type(stats) ~= "table" then return result end
    for index, id in ipairs(Catalog.statIds) do
        local value = stats[id]
        if value == nil then value = stats[index] end
        if finite(value) then result[id] = clamp(value, Catalog.minStat, Catalog.maxStat) end
    end
    return result
end

function Catalog.capStat(value)
    return clamp(value, Catalog.minStat, Catalog.maxStat)
end

function Catalog.capBankedPoints(value)
    return clamp(value, 0, Catalog.maxBankedPoints)
end

-- Check a server-produced unlock context.  A client-supplied skill name is not
-- enough: BOOM option grants require an authoritative choose context.
function Catalog.canUnlock(skillId, context)
    local canonical = Catalog.normalize(skillId)
    if not canonical or type(context) ~= "table" then return false end
    local definition = Catalog.entries[canonical]
    if Catalog.hasSkill(context.skills or context.skillIds, canonical) then return true end
    for _, rule in ipairs(definition.requirements) do
        if rule.kind == "founder" then
            if context.founder == true or context.isFounder == true then return true end
        elseif rule.kind == "boom_option" then
            if context.authoritative == true
                and (context.phase == "choose" or context.phase == "boom")
                and type(context.optionIndex) == "number"
                and context.optionIndex == rule.optionIndex
                and (context.generation == nil or (finite(context.generation) and context.generation >= rule.minGeneration))
            then
                return true
            end
        elseif rule.kind == "objective" then
            local progress = context.objectives or context.actionCounts or {}
            local count = if type(progress) == "table" then progress[rule.objectiveId or rule.action] else nil
            if finite(count) and count >= (rule.count or 1) then return true end
        end
    end
    return false
end

Catalog.isUnlockValid = Catalog.canUnlock

return Catalog
