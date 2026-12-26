local shared = if script then script.Parent else nil
local Lineage = require(if shared then shared.Lineage else "./Lineage")
local Skills = require(if shared then shared.SkillCatalog else "./SkillCatalog")
local Traits = require(if shared then shared.TraitCatalog else "./TraitCatalog")

local Family = {}
local nextFamily = 0

function Family.new(familyId)
    if type(familyId) ~= "string" or familyId == "" then
        nextFamily += 1
        familyId = "family-" .. nextFamily
    end
    local family = Lineage.new()
    family.familyId = familyId
    family.nextCat = 0
    family.nextBoom = 0
    family.schemaVersion = 1
    return family
end

function Family.newCat(family, generation, parentId, cat)
    family.nextCat += 1
    cat.catId = cat.catId or (family.familyId .. ":cat-" .. family.nextCat)
    cat.generation = generation
    cat.parentId = parentId
    family.activeCatId = cat.catId
    return cat
end

local function bind(cat, record)
    cat.boomId = record.boomId
    cat.boomOptions = record.options
    cat.boomRecord = record
    return record
end

function Family.materializeBoom(family, cat, snapshot)
    if cat.boomRecord then return cat.boomRecord end
    family.nextBoom += 1
    local boomId = family.familyId .. ":boom-" .. family.nextBoom
    local record = Lineage.materialize(boomId, cat, nil, family.discoveredTraitIds)
    record.snapshot = snapshot
    return bind(cat, record)
end

function Family.restoreBoom(family, cat, snapshot)
    local record = cat.boomRecord
    if record and record.options and record.options[1] and record.options[1].skillId then
        -- A storage round trip can deserialize duplicate views as independent tables.
        return bind(cat, record)
    end
    for index = 1, 2 do
        if not Skills.ids[cat.gifts[index]] then return nil end
    end
    if not record then
        local boomId = cat.boomId
        if not boomId then
            -- Legacy gifts were already visible; use the old visuals and gains,
            -- not the modern option generator or a new random draw.
            family.nextBoom += 1
            boomId = family.familyId .. ":boom-" .. family.nextBoom
        end
        record = {
            boomId = boomId, generation = cat.generation, status = "pending",
            catalogVersion = 1, seed = Lineage.seed(boomId, 1), options = cat.boomOptions or {},
        }
    end
    for index = 1, 2 do
        local option = record.options[index]
        if not option then
            local coat = (cat.coat + index - 1) % 3 + 1
            option = {
                optionId = record.boomId .. ":option-" .. index, catId = record.boomId .. ":heir-" .. index,
                fromBoomId = record.boomId, generation = cat.generation + 1, parentId = cat.catId,
                coat = coat, traits = Traits.resolve({coat = coat}), outcome = "pending",
                personalityId = cat.personalityId,
            }
            record.options[index] = option
        end
        local bonus = cat.gifts[index] -- the v1 choice screen displayed this gift, not the generated metadata
        option.statBonus = bonus
        option.skillId = Skills.ids[bonus]
        option.skillGrant = Skills.get(option.skillId).name
    end
    record.snapshot = record.snapshot or snapshot
    return bind(cat, record)
end

function Family.choose(family, record, optionId, selectedAt)
    if not Lineage.validate(record) then return false, "INVALID_INPUT" end
    if record.status == "selected" then
        return record.selectedOptionId == optionId, if record.selectedOptionId == optionId then "ALREADY_SELECTED" else "CONFLICT"
    end
    if record.options[1].parentId ~= family.activeCatId then return false, "CONFLICT" end
    local ok, reason, entry = Lineage.commit(family, record, optionId, selectedAt)
    if not ok or reason == "ALREADY_SELECTED" then return ok, reason end
    record.options = entry.options
    record.status = "selected"
    record.selectedOptionId = optionId
    record.selectedCatId = entry.selectedCatId
    record.selectedAt = selectedAt
    return true, if record.options[1].optionId == optionId then record.options[1] else record.options[2]
end

Family.list = Lineage.list
Family.validate = Lineage.validate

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

return Family
