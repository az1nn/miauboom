local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Inventory = require(if shared then shared:WaitForChild("Inventory") else "../shared/Inventory")
local Skill = require(if shared then shared:WaitForChild("SkillCatalog") else "../shared/SkillCatalog")
local Traits = require(if shared then shared:WaitForChild("TraitCatalog") else "../shared/TraitCatalog")
local Personality = require(if shared then shared:WaitForChild("PersonalityCatalog") else "../shared/PersonalityCatalog")
local Localization = require(if shared then shared:WaitForChild("Localization") else "../shared/Localization")
local Care = require(if script then script.Parent:WaitForChild("Care") else "./Care")

local View = {}
View.actionIcons = {"comida", "agua", "brincar", "dormir", "xixi", "coco"}
View.statNames = {"Força", "Sorte", "Carinho", "Agilidade", "Inteligência"}
View.statDetails = {
    "O cuidado rende mais crescimento.",
    "O cuidado rende mais moedas; Sorte 8 facilita descobertas.",
    "As necessidades diminuem mais devagar.",
    "Brincar gasta menos energia.",
    "Inteligência 5 pede um cuidado a menos nas descobertas.",
}
View.slotNames = {bed = "Cama", toy = "Brinquedo", feeding = "Comedouro", wall = "Parede", floor = "Piso", extra = "Extra"}
View.itemNames = {scratcher = "Arranhador", golden_bell = "Guizo dourado", cushion = "Almofada"}
View.skillDetails = {
    purr = {effect = "Brincar gasta 10 a menos de energia.", unlock = "Habilidade do gato fundador."},
    hunter = {effect = "Cada limpeza rende +3 moedas.", unlock = "Encontre um filhote com Caçador no BOOM."},
    napper = {effect = "Dormir dá +3 de crescimento.", unlock = "Encontre um filhote com Que soneca! no BOOM."},
}
local englishStats = {"Strength", "Luck", "Affection", "Agility", "Intelligence"}
local englishStatDetails = {
    "Care gives more growth.", "Care gives more coins; Luck 8 makes discoveries easier.",
    "Needs decrease more slowly.", "Playing uses less energy.", "Intelligence 5 reduces the number of care types needed for discoveries.",
}
local englishSkills = {
    purr = {name = "Purr", effect = "Playing uses 10 less energy.", unlock = "The founding cat already knows this skill."},
    hunter = {name = "Hunter", effect = "Cleaning gives +3 coins.", unlock = "Find a kitten with Hunter during a BOOM."},
    napper = {name = "Sleepyhead", effect = "Sleeping gives +3 growth.", unlock = "Find a kitten with Sleepyhead during a BOOM."},
}
local personalityNames = {neutral = "Tranquilo", playful = "Brincalhão", sleepy = "Dorminhoco", curious = "Curioso", affectionate = "Carinhoso", mischievous = "Bagunceiro"}
local preferences = {care = "cuidados", play = "brincar", rest = "descansar", explore = "explorar", affection = "carinho"}
local traitNames = {
    ["coat.orange"] = "Laranja", ["coat.gray"] = "Cinza", ["coat.cream"] = "Creme",
    ["eyes.green"] = "Verdes", ["eyes.blue"] = "Azuis", ["eyes.amber"] = "Âmbar",
    ["tail.long"] = "Longa", ["tail.curled"] = "Enrolada", ["tail.fluffy"] = "Fofa",
}
local careHints = {"Que tal um lanchinho?", "Que tal beber água?", "Vamos brincar?", "Hora de descansar um pouco!"}
local careNames = {"Comida", "Água", "Brincar", "Dormir", "Xixi", "Cocô", "Carinho"}

function View.personality(id)
    local definition = Personality.get(id)
    return personalityNames[definition.id], preferences[definition.preference]
end

function View.stat(index, locale)
    if locale == "en" then return englishStats[index], englishStatDetails[index] end
    return View.statNames[index], View.statDetails[index]
end

function View.skill(id, locale)
    local definition = Skill.get(id)
    if not definition then return nil end
    if locale == "en" then
        local localized = englishSkills[definition.id]
        return localized.name, localized.effect, localized.unlock
    end
    local detail = View.skillDetails[definition.id]
    return definition.name, detail.effect, detail.unlock
end

function View.traitName(locus, id)
    return traitNames[Traits.normalize(locus, id)]
end

function View.appearance(value)
    local traits = value.traitIds or value.traits or value
    return View.traitName("coat", traits.coat or value.coat) .. " · Olhos " .. View.traitName("eyes", traits.eyes)
        .. " · Cauda " .. View.traitName("tail", traits.tail)
end

function View.careIntent(cat, index)
    if cat.phase ~= "care" then return nil, "Escolha um filhote para voltar a cuidar." end
    if index == nil then return "affection" end
    local ready, reason = Care.status(cat, index)
    if not ready then return nil, reason end
    return "care", index
end

function View.careLabel(index)
    return careNames[index or 7]
end

function View.careCaption(cat, index)
    if index == 7 then return "Carinho · Aperte 7 ou toque no gatinho." end
    local ready, reason = Care.status(cat, index)
    local label = careNames[index]
    if index <= 4 then
        label ..= " · " .. cat.needs[index] .. "%"
        if ready then reason = if cat.needs[index] <= 25 then "Precisa agora" else "Disponível" end
    end
    return label .. " · " .. reason
end

function View.careHint(cat)
    if cat.pee then return "Tem xixi para limpar." end
    if cat.poop then return "Tem cocô para limpar." end
    local index, lowest = nil, 26
    for i, need in ipairs(cat.needs) do
        if need < lowest then index, lowest = i, need end
    end
    return if index then careHints[index] else "Toque nos objetos para cuidar ou no gatinho para fazer carinho."
end

function View.tutorial(controller, cat, locale)
    if not controller or controller:isDismissed() then return nil end
    local step = if cat.phase == "choose" then "choose" else controller:step()
    if step == "ready" then
        return if locale == "en" then "Touch a bowl or your kitten to begin." else "Toque no pote ou no gatinho para começar."
    end
    if step == "explore" then
        return if locale == "en" then "Explore Home or see your cat family in Album." else "Explore a Casa ou veja sua família no Álbum."
    end
    return Localization.get("ftue." .. step, locale)
end

function View.hasOptions(cat)
    local options = cat.boomOptions
    return type(cat.boomId) == "string" and type(options) == "table" and #options == 2
        and type(options[1]) == "table" and type(options[2]) == "table"
        and type(options[1].optionId) == "string" and type(options[2].optionId) == "string"
        and options[1].optionId ~= options[2].optionId
end

function View.choiceHint()
    return "Toque em um filhote para conhecer suas diferenças. O outro fica no álbum.\nAté "
        .. Skill.maxBankedPoints .. " pontos passam para o herdeiro."
end

function View.boom(cat, previous, shownKey, reducedMotion)
    if cat.phase ~= "choose" or type(cat.boomId) ~= "string" then return nil, false end
    local key = tostring(cat.generation) .. ":" .. cat.boomId
    local play = key ~= shownKey and not reducedMotion and previous ~= nil
        and previous.generation == cat.generation and previous.phase == "care"
    return key, play
end

function View.option(cat, option, index, locale)
    local trait = option.statBonus or (cat.gifts and cat.gifts[index])
    local before = trait and (cat.semanticStats and cat.semanticStats[Skill.statIds[trait]] or cat.stats[trait])
    local skill, effect = View.skill(option.skillId or option.skillGrant, locale)
    local stat = View.stat(trait, locale)
    return {
        appearance = View.appearance(option),
        personality = View.personality(option.personalityId),
        stat = if not before then "Atributos herdados" elseif before >= Skill.maxStat
            then stat .. (if locale == "en" then " at maximum" else " no máximo") else "+1 " .. stat,
        skill = if skill then skill .. " · " .. effect else "Habilidades herdadas",
        input = {boomId = cat.boomId, optionId = option.optionId},
    }
end

-- Preview owns a detached layout only. The revision captured here must travel
-- back unchanged when applying the preview, so a newer layout cannot be lost.
function View.preview(profile, slot, itemId)
    local inventory = profile.inventory
    if slot == "reset" then
        return {layout = {}, input = {slot = slot, layoutRevision = inventory.layoutRevision or 0}}
    end
    local ok, preview = Inventory.preview(profile, slot, itemId)
    if not ok then
        if preview ~= "NOT_OWNED" then return nil, preview end
        local item = Inventory.get(itemId)
        if not item or not item.allowedSlots[slot] then return nil, "INVALID_SLOT" end
        local layout = table.clone(inventory.layout)
        layout[slot] = itemId
        preview = {layout = layout, layoutRevision = inventory.layoutRevision}
    end
    return {
        layout = preview.layout,
        input = {slot = slot, itemId = itemId, layoutRevision = preview.layoutRevision},
    }
end

function View.previewCurrent(preview, profile)
    return preview.input.layoutRevision == (profile.inventory.layoutRevision or 0) and profile.cat.phase == "care"
end

function View.discovery(profile)
    local mask = profile.cat.careKinds or 0
    local used = 0
    for i = 1, 6 do
        if bit32.btest(mask, bit32.lshift(1, i - 1)) then used += 1 end
    end
    local stats = profile.cat.semanticStats or Skill.normalizeStats(profile.cat.stats)
    local needed = Traits.requiredKinds(stats.luck, stats.intelligence)
    local rewards, complete = {}, true
    for _, locus in ipairs(Traits.loci) do
        for _, id in Traits.list(locus) do
            if Traits.get(locus, id).unlockObjectiveId == Traits.objective.id then
                rewards[#rewards + 1] = View.traitName(locus, id)
                if not profile.family.discoveredTraitIds[id] then complete = false end
            end
        end
    end
    return math.min(used, needed), needed, complete, rewards
end

return View
