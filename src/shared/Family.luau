local Family = {}

local nextFamily = 0
local function finiteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function hash(text)
    local value = 17
    for i = 1, #text do
        value = (value * 31 + string.byte(text, i)) % 2147483647
    end
    return value
end

function Family.new(familyId)
    if type(familyId) ~= "string" or familyId == "" then
        nextFamily += 1
        familyId = "family-" .. nextFamily
    end
    return {
        familyId = familyId,
        nextCat = 0,
        nextBoom = 0,
        lineage = {},
        discoveredTraitIds = {},
        activeCatId = nil,
        schemaVersion = 1,
    }
end

function Family.newCat(family, generation, parentId, data)
    assert(type(family) == "table" and type(family.familyId) == "string", "family required")
    family.nextCat = (family.nextCat or 0) + 1
    local cat = data or {}
    cat.catId = cat.catId or (family.familyId .. ":cat-" .. family.nextCat)
    cat.generation = generation or 1
    cat.parentId = parentId
    family.activeCatId = cat.catId
    return cat
end

local function option(family, boomId, index, cat)
    local seed = hash(boomId .. ":" .. index)
    local bonus = (seed % 3) + 1
    local skills = {"Ronronar", "Caçador", "Que soneca!"}
    local personality = ({"playful", "sleepy", "curious", "affectionate", "mischievous"})[(seed % 5) + 1]
    return {
        optionId = boomId .. ":option-" .. index,
        catId = boomId .. ":heir-" .. index,
        parentId = cat.catId,
        generation = cat.generation + 1,
        coat = ((cat.coat or 1) + index - 1) % 3 + 1,
        traits = {coat = ((cat.coat or 1) + index - 1) % 3 + 1, eyes = (seed % 3) + 1, tail = ((seed + index) % 3) + 1},
        personalityId = personality,
        statBonus = bonus,
        skillGrant = skills[bonus],
        fromBoomId = boomId,
    }
end

function Family.materializeBoom(family, cat, snapshot)
    assert(type(family) == "table" and type(cat) == "table", "family and cat required")
    family.nextBoom = (family.nextBoom or 0) + 1
    local boomId = family.familyId .. ":boom-" .. family.nextBoom
    local record = {
        boomId = boomId,
        generation = cat.generation,
        stage = "giant",
        coat = cat.coat,
        personalityId = cat.personalityId,
        snapshot = snapshot or {},
        catalogVersion = 1,
        selectedOptionId = nil,
        options = {option(family, boomId, 1, cat), option(family, boomId, 2, cat)},
    }
    cat.boomId = boomId
    cat.boomOptions = record.options
    return record
end

function Family.choose(family, record, optionId)
    if type(record) ~= "table" or type(optionId) ~= "string" then
        return false, "INVALID_INPUT"
    end
    if record.selectedOptionId then
        return record.selectedOptionId == optionId, if record.selectedOptionId == optionId then "ALREADY_SELECTED" else "CONFLICT"
    end
    local selected
    for _, candidate in record.options or {} do
        if candidate.optionId == optionId then
            selected = candidate
            break
        end
    end
    if not selected then
        return false, "INVALID_OPTION"
    end
    record.selectedOptionId = optionId
    record.selectedCatId = selected.catId
    table.insert(family.lineage, {
        boomId = record.boomId,
        generation = record.generation,
        selectedOptionId = optionId,
        options = record.options,
    })
    while #family.lineage > 50 do
        table.remove(family.lineage, 1)
    end
    return true, selected
end

function Family.project(profile)
    local family = profile and profile.family
    local cat = profile and profile.cat
    if type(family) ~= "table" or type(cat) ~= "table" then
        return nil
    end
    return {
        generation = cat.generation,
        coat = cat.coat,
        personalityId = cat.personalityId,
        layout = profile.inventory and profile.inventory.layout or nil,
        displayName = if type(cat.filteredName) == "string" then cat.filteredName else nil,
    }
end

function Family.validate(record)
    if type(record) ~= "table" or type(record.boomId) ~= "string" or type(record.options) ~= "table" or #record.options ~= 2 then
        return false
    end
    local ids = {}
    for _, item in record.options do
        if type(item.optionId) ~= "string" or ids[item.optionId] or not finiteNumber(item.generation) then
            return false
        end
        ids[item.optionId] = true
    end
    return true
end

return Family
