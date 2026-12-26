local shared = if script then script.Parent else nil
local Growth = require(if shared then shared.GrowthConfig else "./GrowthConfig")
local Family = require(if shared then shared.Family else "./Family")
local Personality = require(if shared then shared.PersonalityCatalog else "./PersonalityCatalog")
local Inventory = require(if shared then shared.Inventory else "./Inventory")
local FTUE = require(if shared then shared.FTUE else "./FTUE")
local CareConfig = require(if shared then shared.CareConfig else "./CareConfig")
local Skills = require(if shared then shared.SkillCatalog else "./SkillCatalog")
local Effects = require(if shared then shared.EffectResolver else "./EffectResolver")
local Traits = require(if shared then shared.TraitCatalog else "./TraitCatalog")

local R = {}
R.traits = Skills.statNames
R.statKeys = Skills.statIds
R.items = {"Arranhador", "Guizo dourado", "Almofada"}
R.itemIds = {"scratcher", "golden_bell", "cushion"}
R.actions = {"Comida", "Água", "Brincar", "Dormir", "Limpar xixi", "Limpar cocô"}
R.goal = Growth.maxXp
R.skills = {"Ronronar", "Caçador", "Que soneca!"}
R.effects = {"Brincar gasta 10 a menos de energia", "Limpezas rendem +3 moedas", "Dormir dá +3 crescimento"}

local function valid(index, count)
    return type(index) == "number" and index % 1 == 0 and index >= 1 and index <= count
end

local function statIndex(input)
    if valid(input, #R.statKeys) then return input end
    if type(input) == "string" then return table.find(R.statKeys, input) end
    return nil
end

local function syncStats(cat)
    local stats = table.create(#R.statKeys)
    for index, key in ipairs(R.statKeys) do stats[index] = cat.semanticStats[key] end
    cat.stats = stats
end

local function syncSkills(cat)
    local skills = table.create(#Skills.ids)
    for index, id in ipairs(Skills.ids) do skills[index] = cat.skillIds[id] == true end
    cat.skills = skills
end

local function bonus(cat, index)
    local key = R.statKeys[index]
    local before = cat.semanticStats[key]
    local after = Skills.capStat(before + 1)
    cat.semanticStats[key], cat.stats[index] = after, after
    return after ~= before
end

local function kitten(generation, semanticStats, coat, catId, parentId, personalityId, skillIds, traits)
    local cat = {
        name = "Mimo",
        catId = catId,
        parentId = parentId,
        generation = generation,
        semanticStats = semanticStats or Skills.normalizeStats(),
        coat = coat,
        traits = traits or Traits.resolve({coat = coat}),
        personalityId = Personality.normalize(personalityId),
        xp = 0,
        stage = Growth.stage(0),
        needs = {55, 55, 55, 55},
        pee = false,
        poop = false,
        phase = "care",
        points = 0,
        skillIds = skillIds or {purr = true},
        gifts = {},
    }
    syncStats(cat)
    syncSkills(cat)
    return cat
end

function R.new(familyId)
    local p = {coins = 0, owned = {}, family = Family.new(familyId), ftue = FTUE.new(), preferences = {reducedMotion = false, soundEnabled = true}, schemaVersion = 1}
    p.cat = Family.newCat(p.family, 1, nil, kitten(1, nil, 1))
    Inventory.migrate(p)
    return p
end

R.stage = Growth.stage

local function boomSnapshot(cat)
    return {
        generation = cat.generation,
        stage = cat.stage,
        coat = cat.coat,
        traitIds = table.clone(cat.traits),
        personalityId = cat.personalityId,
        boomVariant = cat.personalityId,
        careCount = cat.careCount or 0,
    }
end

function R.migrate(p, familyId)
    local c = p.cat
    p.family = p.family or Family.new(familyId)
    local family = p.family
    family.lineage = family.lineage or {}
    family.nextCat = family.nextCat or 0
    family.nextBoom = family.nextBoom or 0
    family.discoveredTraitIds = family.discoveredTraitIds or {}
    local count = #family.lineage
    local summary = family.lineageSummary or {total = count, selected = count, notSelected = count}
    summary.dropped = summary.dropped or math.max(0, summary.total - count)
    family.lineageSummary = summary

    p.ftue = p.ftue or FTUE.new()
    p.preferences = p.preferences or {reducedMotion = false, soundEnabled = true}
    Inventory.migrate(p)
    c.semanticStats = Skills.normalizeStats(c.semanticStats or c.stats)
    syncStats(c)
    c.skillIds = Skills.normalizeSkills(c.skillIds or c.skills or {purr = true})
    syncSkills(c)
    c.needs = c.needs or {55, 55, 55, 55}
    c.points = Skills.capBankedPoints(c.points)
    c.coat = if valid(c.coat, 3) then c.coat else 1
    c.traits = c.traits or Traits.resolve({coat = c.coat})
    c.personalityId = Personality.normalize(c.personalityId)
    c.stage = Growth.stage(c.xp)
    if not c.catId then Family.newCat(family, c.generation, c.parentId, c) else family.activeCatId = c.catId end
    if c.phase == "choose" then
        local record = Family.restoreBoom(family, c, boomSnapshot(c))
        if not record or not Family.validate(record) then return nil end
    end
    FTUE.reconcile(p.ftue, c)
    p.schemaVersion = 1
    return p
end

function R.tick(p)
    local c = p.cat
    if c.phase ~= "care" then return end
    local decay = CareConfig.decay(c.semanticStats.affection)
    for index, value in ipairs(c.needs) do
        c.needs[index] = math.clamp(value - decay, 0, CareConfig.maxNeed)
    end
end

local function pick(p, c, input, requestId)
    local record = c.boomRecord
    if not record or record.status ~= "pending" or c.boomId ~= record.boomId or c.generation ~= record.generation then return false, "CONFLICT" end
    local optionId
    if type(input) == "table" then
        if input.generation ~= c.generation then return false, "STALE_GENERATION" end
        if input.boomId ~= c.boomId then return false, "CONFLICT" end
        optionId = input.optionId
    elseif requestId == nil then
        optionId = if valid(input, 2) then record.options[input].optionId else input
    end
    if type(optionId) ~= "string" then return false, "INVALID_INPUT" end
    local ok, selected = Family.choose(p.family, record, optionId)
    if not ok or type(selected) ~= "table" then return false, if selected == "INVALID_OPTION" then "INVALID_INPUT" else "CONFLICT" end
    local skills = table.clone(c.skillIds)
    skills[Skills.normalize(selected.skillId or selected.skillGrant)] = true
    local traits = selected.traits or selected.traitIds
    local coat = if valid(selected.coat, 3) then selected.coat else Traits.legacyIndex("coat", traits.coat)
    local nextCat = kitten(selected.generation, table.clone(c.semanticStats), coat, selected.catId, c.catId,
        selected.personalityId, skills, table.clone(traits))
    bonus(nextCat, selected.statBonus)
    nextCat.points = Skills.capBankedPoints(c.points)
    p.cat = Family.newCat(p.family, nextCat.generation, c.catId, nextCat)
    FTUE.advance(p.ftue, "pick")
    return true, "Casa nova! Dê um nome ao filhote."
end

local function buy(p, c, input, requestId)
    if type(input) == "table" then
        for field in pairs(input) do
            if field ~= "itemId" and field ~= "purchaseId" then return false, "Ação inválida." end
        end
    end
    local index = if valid(input, #R.itemIds) then input else nil
    local itemId = if index then R.itemIds[index] else if type(input) == "table" then input.itemId else input
    local bought, item = Inventory.buy(p, itemId, requestId)
    if not bought then
        if item == "ALREADY_OWNED" then return false, "Você já tem esse item." end
        if item == "INSUFFICIENT_FUNDS" then return false, "Faltam moedas. Cuide do gatinho!" end
        return false, item
    end
    if item == "REPLAY" then return true, "REPLAY" end
    index = index or table.find(R.itemIds, itemId)
    if not index then return true, "Item adquirido!" end
    p.owned[tostring(index)] = true
    local gained = bonus(c, index)
    return true, R.items[index] .. " adquirido!" .. (if gained then " +1 " .. R.traits[index] else "")
end

local function kindCount(mask)
    local count = 0
    while mask ~= 0 do
        mask = bit32.band(mask, mask - 1)
        count += 1
    end
    return count
end

local function recordCare(p, c, index)
    local kind = bit32.lshift(1, index - 1)
    c.careCount = (c.careCount or 0) + 1
    c.careKinds = bit32.bor(c.careKinds or 0, kind)
    local stats = c.semanticStats
    Traits.recordDiscovery(p.family.discoveredTraitIds, kindCount(c.careKinds), stats.luck, stats.intelligence)
    if c.varietyAwarded then return 0 end
    c.varietyKinds = bit32.bor(c.varietyKinds or 0, kind)
    if c.careCount % CareConfig.diversityWindow ~= 0 then return 0 end
    local diverse = kindCount(c.varietyKinds) >= CareConfig.diversityKinds
    c.varietyKinds = nil
    if not diverse then return 0 end
    c.varietyAwarded = true
    return CareConfig.diversityCap
end

local function care(p, c, index)
    if not CareConfig.valid(index) then return false, "Ação inválida." end
    if index <= 4 then
        if c.needs[index] > CareConfig.satisfiedAbove then return false, "Essa necessidade já está satisfeita." end
        if (index == 1 and c.poop) or (index == 2 and c.pee) then return false, "Limpe a sujeira primeiro." end
        if index == 3 and c.needs[4] < CareConfig.playMinimumRest then return false, "Hora de dormir!" end
    elseif not (if index == 5 then c.pee else c.poop) then
        return false, "O chão já está limpo."
    end
    local stats = c.semanticStats
    local effects = Effects.compute({action = index, skillIds = c.skillIds, agility = stats.agility,
        reward = CareConfig.reward(index, stats.luck), growth = CareConfig.growth(index, stats.strength)})
    if index <= 4 then
        c.needs[index] = math.min(CareConfig.maxNeed, c.needs[index] + CareConfig.satisfactionGain)
        if index == 1 then c.poop = true end
        if index == 2 then c.pee = true end
        if index == 3 then c.needs[4] = math.max(0, c.needs[4] - effects.energyCost) end
    elseif index == 5 then
        c.pee = false
    else
        c.poop = false
    end
    FTUE.advance(p.ftue, "care")
    local variety = recordCare(p, c, index)
    local reward = effects.reward + variety
    local varietyFeedback = if variety > 0 then "  •  +" .. variety .. " por variar os cuidados" else ""
    p.coins += reward
    local before = c.xp
    c.xp = math.min(Growth.maxXp, before + effects.growth)
    c.stage = Growth.stage(c.xp)
    for _, transition in ipairs(Growth.transitions(before, c.xp)) do
        if transition.kind == "stage" then
            c.points = Skills.capBankedPoints(c.points + 1)
            FTUE.advance(p.ftue, "growth")
        end
    end
    if c.xp >= Growth.boomThreshold then
        c.phase = "choose"
        local record = Family.materializeBoom(p.family, c, boomSnapshot(c))
        c.gifts = {record.options[1].statBonus, record.options[2].statBonus}
        FTUE.reconcile(p.ftue, c)
        return true, "BOOM! A casa voou. Escolha quem continua." .. varietyFeedback
    end
    return true, "+" .. reward .. " moedas  •  +" .. (c.xp - before) .. " crescimento" .. varietyFeedback
end

function R.apply(p, action, input, requestId)
    if requestId ~= nil and (type(requestId) ~= "string" or #requestId == 0 or #requestId > 80) then return false, "INVALID_INPUT" end
    local c = p.cat
    if c.phase == "choose" then
        if action ~= "pick" then return false, "Escolha um filhote." end
        return pick(p, c, input, requestId)
    end
    if c.phase ~= "care" then return false, "INVALID_PHASE" end
    if requestId and c.progressRequests and c.progressRequests[requestId] then return false, "CONFLICT" end
    if action == "buy" then return buy(p, c, input, requestId) end
    if action == "affection" and input == nil then return true, "Carinho recebido." end
    local ok, result
    if action == "train" then
        local index = statIndex(input)
        if not index then return false, "Ação inválida." end
        if c.points < 1 or c.stats[index] >= Skills.maxStat then return false, "Sem pontos ou atributo no máximo." end
        c.points -= 1
        bonus(c, index)
        ok, result = true, "+1 " .. R.traits[index]
    elseif action == "care" then
        ok, result = care(p, c, input)
    else
        return false, "Ação inválida."
    end
    if ok and requestId then
        -- Every accepted care adds XP and every train spends a point, so the
        -- current generation bounds this replay ledger without evictions.
        c.progressRequests = c.progressRequests or {}
        c.progressRequests[requestId] = true
    end
    return ok, result
end

return R
