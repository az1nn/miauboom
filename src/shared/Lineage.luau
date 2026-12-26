local shared = if script then script.Parent else nil
local Catalog = require(if shared then shared.TraitCatalog else "./TraitCatalog")
local Skills = require(if shared then shared.SkillCatalog else "./SkillCatalog")
local Personality = require(if shared then shared.PersonalityCatalog else "./PersonalityCatalog")

local Lineage = {}
Lineage.maxHistory = 50
Lineage.maxEntries = Lineage.maxHistory
Lineage.catalogVersion = Catalog.catalogVersion

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function clone(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for key, item in pairs(value) do result[clone(key, seen)] = clone(item, seen) end
    return result
end

local function hash(text)
    local value = 17
    text = tostring(text)
    for index = 1, #text do
        value = (value * 31 + string.byte(text, index)) % 2147483647
    end
    return value
end

local function numericVersion(version)
    if version == nil then version = Catalog.catalogVersion end
    if not finite(version) or version < 1 or version % 1 ~= 0 then return nil end
    return version
end

-- This is the only seed derivation used by the lineage layer.  Keeping the
-- catalog version in the input makes a future catalog deterministic while the
-- persisted catalogVersion on an old BOOM keeps that BOOM immutable.
function Lineage.seed(boomId, catalogVersion)
    if type(boomId) ~= "string" or boomId == "" then return nil end
    local version = numericVersion(catalogVersion)
    if not version then return nil end
    return hash(boomId .. ":" .. version)
end

Lineage.deriveSeed = Lineage.seed
Lineage.seedFromBoomId = Lineage.seed

local function parentTraits(parent)
    if type(parent) ~= "table" then return {} end
    if type(parent.traits) == "table" then return parent.traits end
    if type(parent.traitIds) == "table" then return parent.traitIds end
    return {coat = parent.coat}
end

local function optionTraits(parent, seed, optionIndex, discovered)
    local source = parentTraits(parent)
    local inherited = Catalog.resolve(source)
    local result = {}
    for locusIndex, locus in ipairs(Catalog.loci) do
        local selected = inherited[locus]
        if optionIndex == 1 then
            -- Option one is the canonical inherited appearance.
            result[locus] = selected
        else
            -- Option two is a deterministic, visible alternative.  It never
            -- depends on a random stream and only draws from unlocked traits.
            local values = Catalog.list(locus, discovered)
            if #values > 0 then
                local pick = (hash(tostring(seed) .. ":" .. locus .. ":" .. locusIndex) % #values) + 1
                if values[pick] == selected then pick = (pick % #values) + 1 end
                result[locus] = values[pick]
            else
                result[locus] = selected
            end
        end
    end
    return result
end

local function parentGeneration(parent)
    if type(parent) == "table" and finite(parent.generation) and parent.generation >= 1 then
        return math.floor(parent.generation)
    end
    return 0
end

local function parentId(parent)
    if type(parent) == "table" and type(parent.catId) == "string" and parent.catId ~= "" then return parent.catId end
    return nil
end

-- Build both alternatives before displaying them.  The returned table is
-- detached from parent and catalog state, so reconnects cannot reroll it.
function Lineage.materialize(boomId, parent, catalogVersion, discovered)
    local version = numericVersion(catalogVersion)
    local seed = Lineage.seed(boomId, version)
    if not seed then return nil, "INVALID_BOOM" end
    local baseGeneration = parentGeneration(parent)
    local predecessor = parentId(parent)
    local result = {
        boomId = boomId,
        generation = baseGeneration,
        catalogVersion = version,
        seed = seed,
        status = "pending",
        selectedOptionId = nil,
        selectedAt = nil,
        options = {},
    }
    for index = 1, 2 do
        local traits = optionTraits(parent, seed, index, discovered)
        local optionSeed = hash(tostring(seed) .. ":option:" .. index)
        local skillId = Skills.ids[index + 1]
        local option = {
            optionId = boomId .. ":option-" .. index,
            catId = boomId .. ":heir-" .. index,
            parentId = predecessor,
            generation = baseGeneration + 1,
            coat = Catalog.legacyIndex("coat", traits.coat),
            traits = traits,
            personalityId = Personality.ids[(optionSeed % #Personality.ids) + 1],
            statBonus = 1 + (baseGeneration + index - 1) % 3,
            skillId = skillId,
            skillGrant = Skills.get(skillId).name,
            fromBoomId = boomId,
            outcome = "pending",
        }
        table.insert(result.options, option)
    end
    return result
end

Lineage.materializeBoom = Lineage.materialize
Lineage.options = Lineage.materialize

local function entriesFor(target)
    if type(target) ~= "table" then return nil, nil end
    local owner = target.family or target
    if type(owner) ~= "table" then return nil, nil end
    return owner, owner.lineage or owner.entries
end

local function summaryFor(owner, create)
    local summary = owner.lineageSummary or owner.summary
    if type(summary) ~= "table" and create then
        summary = {total = 0, selected = 0, notSelected = 0, dropped = 0}
        owner.lineageSummary = summary
    end
    return summary
end

local function findBoom(entries, boomId)
    for _, entry in ipairs(entries or {}) do
        if entry.boomId == boomId then return entry end
    end
    return nil
end

local function findPredecessor(entries, predecessor)
    if predecessor == nil then return nil end
    for _, entry in ipairs(entries or {}) do
        if entry.predecessorCatId == predecessor then return entry end
    end
    return nil
end

local function checkedOptions(record)
    if type(record) ~= "table" or type(record.boomId) ~= "string" or record.boomId == "" then return nil end
    if type(record.options) ~= "table" or #record.options ~= 2 then return nil end
    local ids, cats = {}, {}
    for index = 1, 2 do
        local raw = record.options[index]
        if type(raw) ~= "table" or type(raw.optionId) ~= "string" or raw.optionId == "" or ids[raw.optionId] then return nil end
        if type(raw.catId) ~= "string" or raw.catId == "" or cats[raw.catId] then return nil end
        if not finite(record.generation) or record.generation % 1 ~= 0 or record.generation < 0 or raw.generation ~= record.generation + 1 then return nil end
        if raw.fromBoomId ~= record.boomId or raw.parentId ~= record.options[1].parentId then return nil end
        if not finite(raw.statBonus) or raw.statBonus % 1 ~= 0 or raw.statBonus < 1 or raw.statBonus > #Skills.statIds then return nil end
        local traits = raw.traits or raw.traitIds
        if not Skills.isValid(raw.skillId or raw.skillGrant) or type(traits) ~= "table" then return nil end
        for _, locus in ipairs(Catalog.loci) do
            local trait = traits[locus]
            -- Stable historical IDs may outlive the current visual catalog;
            -- malformed values do not qualify as a historical ID.
            if not Catalog.isValid(locus, trait)
                and not (type(trait) == "string" and #trait <= 64 and string.find(trait, "^" .. locus .. "%.[%w_%-]+$"))
            then return nil end
        end
        ids[raw.optionId], cats[raw.catId] = true, true
    end
    return record.options
end

function Lineage.validate(record)
    if type(record) ~= "table" or type(record.boomId) ~= "string" then return false end
    if not finite(record.seed) or not numericVersion(record.catalogVersion) then return false end
    return checkedOptions(record) ~= nil and (record.status == "pending" or record.status == "selected")
end

-- Commit one BOOM selection.  Repeating the same request is idempotent; a
-- different pick or a second BOOM from the same predecessor is rejected.
function Lineage.commit(target, record, selectedOptionId, selectedAt)
    local options = checkedOptions(record)
    if not options then return false, "INVALID_RECORD" end
    if type(selectedOptionId) ~= "string" then return false, "INVALID_OPTION" end

    local owner, entries = entriesFor(target)
    if not owner then return false, "INVALID_HISTORY" end
    local existing = findBoom(entries, record.boomId)
    if existing then
        if existing.selectedOptionId == selectedOptionId then return true, "ALREADY_SELECTED", existing end
        return false, "CONFLICT"
    end

    local selected
    for _, option in ipairs(options) do
        if option.optionId == selectedOptionId then selected = option end
    end
    if not selected then return false, "INVALID_OPTION" end
    local predecessor = if type(selected.parentId) == "string" and selected.parentId ~= "" then selected.parentId else nil
    if findPredecessor(entries, predecessor) then return false, "DUPLICATE_PREDECESSOR" end
    if record.status ~= "pending" or (entries and entries[#entries] and entries[#entries].generation >= record.generation) then
        return false, "CONFLICT"
    end

    if not entries then
        entries = {}
        owner.lineage = entries
    end
    options = clone(options)
    for _, option in ipairs(options) do option.outcome = if option.optionId == selectedOptionId then "selected" else "not_selected" end
    local entry = {
        boomId = record.boomId,
        generation = record.generation,
        predecessorCatId = predecessor,
        selectedOptionId = selectedOptionId,
        selectedCatId = selected.catId,
        selectedAt = selectedAt,
        catalogVersion = record.catalogVersion,
        seed = record.seed,
        snapshot = clone(record.snapshot),
        options = options,
        outcome = "selected",
    }
    table.insert(entries, entry)
    local summary = summaryFor(owner, true)
    summary.total = (summary.total or 0) + 1
    summary.selected = (summary.selected or 0) + 1
    summary.notSelected = (summary.notSelected or 0) + 1
    while #entries > Lineage.maxHistory do
        table.remove(entries, 1)
        summary.dropped = (summary.dropped or 0) + 1
    end
    return true, "SELECTED", entry
end

Lineage.select = Lineage.commit
Lineage.record = Lineage.commit
Lineage.append = Lineage.commit
Lineage.add = Lineage.commit

function Lineage.new()
    return {
        lineage = {},
        lineageSummary = {total = 0, selected = 0, notSelected = 0, dropped = 0},
        discoveredTraitIds = {},
    }
end

local function sourceEntries(profile)
    if type(profile) ~= "table" then return {} end
    local owner = profile.family or profile
    if type(owner.lineage) == "table" then return owner.lineage end
    if type(owner.entries) == "table" then return owner.entries end
    return {}
end

-- Cursor is a one-based index into the bounded, oldest-to-newest history.  No
-- missing parents or generations are synthesized by this read-only operation.
function Lineage.list(profile, cursor, limit)
    local entries = sourceEntries(profile)
    local start = if type(cursor) == "number" and cursor >= 1 and cursor % 1 == 0 then cursor else 1
    local count = if type(limit) == "number" and limit >= 1 and limit % 1 == 0 then math.min(limit, Lineage.maxHistory) else 20
    local result = {}
    if start <= #entries then
        for index = start, math.min(#entries, start + count - 1) do table.insert(result, clone(entries[index])) end
    end
    local nextCursor = start + #result
    return result, if nextCursor <= #entries then nextCursor else nil
end

Lineage.paginate = Lineage.list

return Lineage
