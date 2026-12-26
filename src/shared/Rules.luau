local shared = if script then script.Parent else nil
local Growth = require(if shared then shared.GrowthConfig else "./GrowthConfig")
local Family = require(if shared then shared.Family else "./Family")
local Personality = require(if shared then shared.PersonalityCatalog else "./PersonalityCatalog")
local Inventory = require(if shared then shared.Inventory else "./Inventory")
local FTUE = require(if shared then shared.FTUE else "./FTUE")
local CareConfig = require(if shared then shared.CareConfig else "./CareConfig")
local SkillCatalog = require(if shared then shared.SkillCatalog else "./SkillCatalog")

local R = {}
R.traits = {"Força", "Sorte", "Carinho"}
R.statKeys = {"strength", "luck", "affection", "agility", "intelligence"}
R.items = {"Arranhador", "Guizo dourado", "Almofada"}
R.itemIds = {"scratcher", "golden_bell", "cushion"}
R.actions = {"Comida", "Água", "Brincar", "Dormir", "Limpar xixi", "Limpar cocô"}
R.goal = Growth.maxXp
R.skills = {"Ronronar", "Caçador", "Que soneca!"}
R.effects = {"Brincar gasta 10 a menos de energia", "Limpezas rendem +3 moedas", "Dormir dá +3 crescimento"}

local function copyArray(values)
    local result = {}
    for i, value in ipairs(values or {}) do result[i] = value end
    return result
end

local function valid(i, n)
    return type(i) == "number" and i == i and i ~= math.huge and i ~= -math.huge and i >= 1 and i <= n and i % 1 == 0
end

local function statIndex(i)
    if valid(i, #R.statKeys) then return i end
    if type(i) == "string" then
        for index, key in ipairs(R.statKeys) do
            if key == i then return index end
        end
    end
    return nil
end

local function bonus(stats, i)
    if stats[i] < 10 then stats[i] = stats[i] + 1 end
end

local function kitten(generation, stats, coat, catId, parentId, personalityId)
    return {
        name = "Mimo",
        filteredName = nil,
        catId = catId,
        parentId = parentId,
        generation = generation,
        stats = stats,
        semanticStats = {strength = stats[1], luck = stats[2], affection = stats[3], agility = 1, intelligence = 1},
        coat = coat,
        traits = {coat = coat, eyes = 1, tail = 1},
        personalityId = Personality.normalize(personalityId),
        xp = 0,
        stage = "kitten",
        needs = {55, 55, 55, 55},
        pee = false,
        poop = false,
        phase = "care",
        points = 0,
        skills = {true, false, false},
        gifts = {},
        lastActionByKind = {},
        boomId = nil,
        boomOptions = nil,
    }
end

local function ensure(p)
    p.coins = if type(p.coins) == "number" and p.coins >= 0 then p.coins else 0
    p.owned = p.owned or {}
    p.family = p.family or Family.new()
    p.family.lineage = p.family.lineage or {}
    p.family.nextCat = p.family.nextCat or 0
    p.family.nextBoom = p.family.nextBoom or 0
    p.inventory = p.inventory or {version = Inventory.version, owned = {}, layout = {}, effectsApplied = {}}
    p.ftue = p.ftue or FTUE.new()
    p.preferences = p.preferences or {reducedMotion = false, soundEnabled = true}
    p.lastActionByKind = p.lastActionByKind or {}
    Inventory.migrate(p)
    if type(p.cat) ~= "table" then
        p.cat = kitten(1, {1, 1, 1}, 1)
    end
    p.cat.stats = p.cat.stats or {1, 1, 1}
    p.cat.semanticStats = SkillCatalog.normalizeStats(p.cat.semanticStats or p.cat.stats)
    for index, key in ipairs(R.statKeys) do p.cat.stats[index] = p.cat.semanticStats[key] end
    p.cat.skills = p.cat.skills or {true, false, false}
    p.cat.skillIds = SkillCatalog.normalizeSkills(p.cat.skillIds or p.cat.skills)
    p.cat.needs = p.cat.needs or {55, 55, 55, 55}
    p.cat.personalityId = Personality.normalize(p.cat.personalityId)
    p.cat.stage = Growth.stage(p.cat.xp or 0)
    if not p.cat.catId then
        p.cat = Family.newCat(p.family, p.cat.generation or 1, p.cat.parentId, p.cat)
    else
        p.family.activeCatId = p.cat.catId
    end
    return p
end

function R.new()
    local p = {coins = 0, owned = {}, family = Family.new(), ftue = FTUE.new()}
    local cat = kitten(1, {1, 1, 1}, 1)
    p.cat = Family.newCat(p.family, 1, nil, cat)
    p.inventory = {version = Inventory.version, owned = {}, layout = {}, effectsApplied = {}}
    return p
end

function R.stage(xp)
    return Growth.stage(xp)
end

function R.migrate(p)
    ensure(p)
    for i = 1, 3 do
        local key = tostring(i)
        local itemId = Inventory.legacy[key]
        if p.owned[key] and itemId then
            p.inventory.owned[itemId] = true
            p.inventory.effectsApplied[itemId] = true
        end
    end
    p.schemaVersion = 1
    return p
end

function R.tick(p)
    ensure(p)
    local c = p.cat
    if c.phase == "care" then
        for i, value in ipairs(c.needs) do
            c.needs[i] = math.max(0, value - CareConfig.decay((c.semanticStats and c.semanticStats.affection) or c.stats[3] or 1))
        end
    end
    c.stage = Growth.stage(c.xp or 0)
end

local function resolvePick(c, input)
    if valid(input, 2) then return input, c.gifts[input] end
    if type(input) == "string" and c.boomOptions then
        for index, option in ipairs(c.boomOptions) do
            if option.optionId == input then return index, c.gifts[index] end
        end
    end
    return nil
end

local function startBoom(p, c, before)
    c.phase = "choose"
    c.gifts = {1 + c.generation % 3, 1 + (c.generation + 1) % 3}
    local record = Family.materializeBoom(p.family, c, {
        generation = c.generation,
        stage = c.stage,
        coat = c.coat,
        personalityId = c.personalityId,
        careCount = c.careCount or 0,
    })
    c.boomId = record.boomId
    c.boomOptions = record.options
    c.boomRecord = record
    return record
end

function R.apply(p, action, i, requestId)
    ensure(p)
    local c = p.cat
    if c.phase == "choose" then
        if action ~= "pick" then return false, "Escolha um filhote." end
        local index, gift = resolvePick(c, i)
        if not index or not gift then return false, "Escolha um filhote." end
        if c.boomRecord and c.boomRecord.selectedOptionId then return false, "Essa escolha já foi feita." end
        local selected = c.boomOptions and c.boomOptions[index]
        if c.boomRecord and selected then
            local accepted = Family.choose(p.family, c.boomRecord, selected.optionId)
            if not accepted then return false, "Essa escolha já foi feita." end
        end
        local stats = copyArray(c.stats)
        bonus(stats, gift)
        local points = math.min(c.points or 0, 3)
        local nextCat = kitten(c.generation + 1, stats, (c.coat + index - 1) % 3 + 1, selected and selected.catId, c.catId, selected and selected.personalityId)
        nextCat.points = points
        nextCat.skills = copyArray(c.skills)
        nextCat.skills[gift] = true
        if selected and selected.traits then nextCat.traits = table.clone(selected.traits) end
        p.cat = Family.newCat(p.family, nextCat.generation, c.catId, nextCat)
        p.boomHistory = p.boomHistory or {}
        table.insert(p.boomHistory, {boomId = c.boomId, selected = index, generation = c.generation})
        FTUE.advance(p.ftue, "pick")
        while #p.boomHistory > 50 do table.remove(p.boomHistory, 1) end
        return true, "Casa nova! Dê um nome ao filhote."
    end

    local index = statIndex(i)
    if action == "buy" then
        local buyIndex = if valid(i, 3) then i else nil
        local itemId = if buyIndex then R.itemIds[buyIndex] else if type(i) == "table" then i.itemId else i
        buyIndex = buyIndex or (if type(itemId) == "string" then table.find(R.itemIds, itemId) else nil)
        if not buyIndex or not itemId then return false, "Ação inválida." end
        if c.stats[buyIndex] >= 10 then return false, "Atributo no máximo." end
        local bought, itemOrReason = Inventory.buy(p, itemId, requestId)
        if not bought then
            if itemOrReason == "ALREADY_OWNED" then return false, "Você já tem esse item." end
            if itemOrReason == "INSUFFICIENT_FUNDS" then return false, "Faltam moedas. Cuide do gatinho!" end
            return false, itemOrReason
        end
        p.owned[tostring(buyIndex)] = true
        bonus(c.stats, buyIndex)
        c.semanticStats[R.statKeys[buyIndex]] = c.stats[buyIndex]
        return true, R.items[buyIndex] .. " adquirido! +1 " .. R.traits[buyIndex]
    end
    if action == "train" and index then
        if c.points < 1 or c.stats[index] >= 10 then return false, "Sem pontos ou atributo no máximo." end
        c.points -= 1
        bonus(c.stats, index)
        c.semanticStats[R.statKeys[index]] = c.stats[index]
        return true, "+1 " .. R.traits[index]
    end
    if action == "affection" then
        c.lastActionByKind = c.lastActionByKind or {}
        c.lastActionByKind.affection = (c.lastActionByKind.affection or 0) + 1
        return true, "Carinho recebido."
    end
    if action ~= "care" or not CareConfig.valid(i) then return false, "Ação inválida." end
    if i <= 4 then
        if c.needs[i] > 75 then return false, "Essa necessidade já está satisfeita." end
        if (i == 1 and c.poop) or (i == 2 and c.pee) then return false, "Limpe a sujeira primeiro." end
        if i == 3 and c.needs[4] < 20 then return false, "Hora de dormir!" end
        c.needs[i] = math.min(100, c.needs[i] + 45)
        if i == 1 then c.poop = true end
        if i == 2 then c.pee = true end
        if i == 3 then c.needs[4] = math.max(0, c.needs[4] - (if c.skills[1] then 10 else 20)) end
    elseif i == 5 and c.pee then
        c.pee = false
    elseif i == 6 and c.poop then
        c.poop = false
    else
        return false, "O chão já está limpo."
    end
    c.careCount = (c.careCount or 0) + 1
    FTUE.advance(p.ftue, "care")
    local reward = CareConfig.reward(i, c.stats[2], if i >= 5 and c.skills[2] then 3 else 0)
    p.coins += reward
    local before = c.xp
    local growth = CareConfig.growth(i, c.stats[1], if i == 4 and c.skills[3] then 3 else 0)
    c.xp = math.min(R.goal, c.xp + growth)
    c.stage = Growth.stage(c.xp)
    for _, transition in ipairs(Growth.transitions(before, c.xp)) do
        if transition.kind == "stage" and transition.xp > 0 then
            c.points = math.min(3, (c.points or 0) + 1)
        end
    end
    if c.xp >= R.goal then
        startBoom(p, c, before)
        FTUE.advance(p.ftue, "boom")
        return true, "BOOM! A casa voou. Escolha quem continua."
    end
    return true, "+" .. reward .. " moedas  •  +" .. (c.xp - before) .. " crescimento"
end

return R
