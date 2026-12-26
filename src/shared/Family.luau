local Family = {}

local nextFamily = 0
local function finiteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function hash(text)
    local value = 17
    for i = 1, #text do value = (value * 31 + string.byte(text, i)) % 2147483647 end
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
        lineageSummary = {total = 0, selected = 0, notSelected = 0},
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

local function option(family, boomId, index, cat, seed)
    local optionSeed = hash(tostring(seed) .. ":" .. index)
    local bonus = (optionSeed % 3) + 1
    local skills = {"Ronronar", "Caçador", "Que soneca!"}
    local personality = ({"playful", "sleepy", "curious", "affectionate", "mischievous"})[(optionSeed % 5) + 1]
    local coat = ((cat.coat or 1) + index - 1) % 3 + 1
    return {
        optionId = boomId .. ":option-" .. index,
        catId = boomId .. ":heir-" .. index,
        parentId = cat.catId,
        generation = cat.generation + 1,
        coat = coat,
        traits = {coat = coat, eyes = (optionSeed % 3) + 1, tail = ((optionSeed + index) % 3) + 1},
        personalityId = personality,
        statBonus = bonus,
        skillGrant = skills[bonus],
        fromBoomId = boomId,
        outcome = "pending",
    }
end

function Family.materializeBoom(family, cat, snapshot)
    assert(type(family) == "table" and type(cat) == "table", "family and cat required")
    if type(cat.boomRecord) == "table" and cat.boomRecord.status == "pending" then
        return cat.boomRecord
    end
    family.nextBoom = (family.nextBoom or 0) + 1
    local boomId = family.familyId .. ":boom-" .. family.nextBoom
    local catalogVersion = 1
    local seed = hash(boomId .. ":" .. catalogVersion)
    local record = {
        boomId = boomId,
        generation = cat.generation,
        stage = "giant",
        coat = cat.coat,
        personalityId = cat.personalityId,
        snapshot = snapshot or {},
        catalogVersion = catalogVersion,
        seed = seed,
        status = "pending",
        selectedOptionId = nil,
        selectedAt = nil,
        options = {option(family, boomId, 1, cat, seed), option(family, boomId, 2, cat, seed)},
    }
    cat.boomId = boomId
    cat.boomOptions = record.options
    cat.boomRecord = record
    return record
end

function Family.choose(family, record, optionId, selectedAt)
    if type(record) ~= "table" or type(optionId) ~= "string" or type(record.boomId) ~= "string" then return false, "INVALID_INPUT" end
    if record.status == "selected" then
        return record.selectedOptionId == optionId, if record.selectedOptionId == optionId then "ALREADY_SELECTED" else "CONFLICT"
    end
    if record.status ~= "pending" or type(record.options) ~= "table" or #record.options ~= 2 then return false, "CONFLICT" end
    local selected
    for _, candidate in record.options do
        if candidate.optionId == optionId then selected = candidate else candidate.outcome = "not_selected" end
    end
    if not selected then return false, "INVALID_OPTION" end
    selected.outcome = "selected"
    record.selectedOptionId = optionId
    record.selectedCatId = selected.catId
    record.selectedAt = selectedAt
    record.status = "selected"
    family.lineage = family.lineage or {}
    local exists = false
    for _, entry in family.lineage do if entry.boomId == record.boomId then exists = true break end end
    if not exists then
        table.insert(family.lineage, {
            boomId = record.boomId,
            generation = record.generation,
            predecessorCatId = selected.parentId,
            selectedOptionId = optionId,
            options = record.options,
            catalogVersion = record.catalogVersion,
            seed = record.seed,
        })
        family.lineageSummary = family.lineageSummary or {total = 0, selected = 0, notSelected = 0}
        family.lineageSummary.total += 1
        family.lineageSummary.selected += 1
        family.lineageSummary.notSelected += 1
    end
    while #family.lineage > 50 do table.remove(family.lineage, 1) end
    return true, selected
end

function Family.list(profile, cursor, limit)
    local lineage = profile and profile.family and profile.family.lineage or {}
    local start = if type(cursor) == "number" and cursor >= 1 then cursor else 1
    local count = if type(limit) == "number" and limit >= 1 then math.min(limit, 50) else 20
    local result = {}
    for index = start, math.min(#lineage, start + count - 1) do table.insert(result, lineage[index]) end
    local nextCursor = start + #result
    return result, if nextCursor <= #lineage then nextCursor else nil
end

function Family.project(profile)
    local family = profile and profile.family
    local cat = profile and profile.cat
    if type(family) ~= "table" or type(cat) ~= "table" then return nil end
    return {
        generation = cat.generation,
        coat = cat.coat,
        personalityId = cat.personalityId,
        layout = profile.inventory and profile.inventory.layout or nil,
        displayName = if type(cat.filteredName) == "string" then cat.filteredName else nil,
    }
end

function Family.validate(record)
    if type(record) ~= "table" or type(record.boomId) ~= "string" or type(record.seed) ~= "number" or type(record.options) ~= "table" or #record.options ~= 2 then return false end
    local ids = {}
    for _, item in record.options do
        if type(item.optionId) ~= "string" or ids[item.optionId] or not finiteNumber(item.generation) then return false end
        ids[item.optionId] = true
    end
    return record.status == "pending" or record.status == "selected"
end

return Family