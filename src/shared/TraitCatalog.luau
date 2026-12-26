local Catalog = {}

-- Trait IDs are semantic and stable.  A visual asset may change without
-- changing the ID; unknown/retired IDs always resolve to a documented fallback.
Catalog.catalogVersion = 2
Catalog.version = Catalog.catalogVersion
Catalog.loci = {"coat", "eyes", "tail"}
Catalog.fallbacks = {
    coat = "coat.orange",
    eyes = "eyes.green",
    tail = "tail.long",
}

local function trait(id, visualAssetId, compatibilityTags, unlockObjectiveId)
    return {
        id = id,
        visualAssetId = visualAssetId,
        compatibilityTags = compatibilityTags or {},
        unlockObjectiveId = unlockObjectiveId,
    }
end

Catalog.entries = {
    coat = {
        ["coat.orange"] = trait("coat.orange", "cat.coat.orange", {"warm"}),
        ["coat.gray"] = trait("coat.gray", "cat.coat.gray", {"cool"}),
        ["coat.cream"] = trait("coat.cream", "cat.coat.cream", {"warm"}, "varied_care"),
    },
    eyes = {
        ["eyes.green"] = trait("eyes.green", "cat.eyes.green", {"natural"}),
        ["eyes.blue"] = trait("eyes.blue", "cat.eyes.blue", {"cool"}),
        ["eyes.amber"] = trait("eyes.amber", "cat.eyes.amber", {"warm"}, "varied_care"),
    },
    tail = {
        ["tail.long"] = trait("tail.long", "cat.tail.long", {"classic"}),
        ["tail.curled"] = trait("tail.curled", "cat.tail.curled", {"curious"}),
        ["tail.fluffy"] = trait("tail.fluffy", "cat.tail.fluffy", {"soft"}, "varied_care"),
    },
}

-- Alias used by domain readers that call the map "traits"; both names refer to
-- the same catalog and therefore cannot drift.
Catalog.traits = Catalog.entries

-- The first three numeric IDs are the legacy representation used by v1
-- profiles.  New records should use the semantic IDs above.
local legacy = {
    coat = {"coat.orange", "coat.gray", "coat.cream"},
    eyes = {"eyes.green", "eyes.blue", "eyes.amber"},
    tail = {"tail.long", "tail.curled", "tail.fluffy"},
}

local function validLocus(locus)
    return type(locus) == "string" and Catalog.entries[locus] ~= nil
end

function Catalog.isValidLocus(locus)
    return validLocus(locus)
end

function Catalog.list(locus, discovered)
    if not validLocus(locus) then return {} end
    local result = {}
    for id, entry in pairs(Catalog.entries[locus]) do
        if discovered == nil or entry.unlockObjectiveId == nil or discovered[id] == true then
            table.insert(result, id)
        end
    end
    table.sort(result)
    return result
end

Catalog.objective = {id = "varied_care", requiredKinds = 6, minKinds = 4}

function Catalog.requiredKinds(luck, intelligence)
    local goal = Catalog.objective
    return math.max(goal.minKinds, goal.requiredKinds - (if luck >= 8 then 1 else 0) - (if intelligence >= 5 then 1 else 0))
end

function Catalog.recordDiscovery(discovered, kinds, luck, intelligence)
    if kinds < Catalog.requiredKinds(luck, intelligence) then return end
    for _, entries in pairs(Catalog.entries) do
        for id, entry in pairs(entries) do
            if entry.unlockObjectiveId == Catalog.objective.id then discovered[id] = true end
        end
    end
end

function Catalog.normalize(locus, id)
    if not validLocus(locus) then return nil end
    if type(id) == "number" and id % 1 == 0 then
        id = legacy[locus][id]
    end
    if type(id) == "string" and Catalog.entries[locus][id] then return id end
    return Catalog.fallbacks[locus]
end

-- Numeric coat indexes remain part of the room presentation contract.
function Catalog.legacyIndex(locus, id)
    if not validLocus(locus) then return nil end
    return table.find(legacy[locus], Catalog.normalize(locus, id))
end

function Catalog.isValid(locus, id)
    if not validLocus(locus) then return false end
    if type(id) == "number" and id % 1 == 0 then id = legacy[locus][id] end
    return type(id) == "string" and Catalog.entries[locus][id] ~= nil
end

function Catalog.get(locus, id)
    if not validLocus(locus) then return nil end
    local normalized = Catalog.normalize(locus, id)
    return Catalog.entries[locus][normalized]
end

Catalog.resolveTrait = Catalog.get

-- Returns a complete, canonical map.  This is deliberately a copy so a
-- persisted BOOM remains unchanged when the catalog is updated later.
function Catalog.resolve(traits)
    traits = if type(traits) == "table" then traits else {}
    local result = {}
    for _, locus in ipairs(Catalog.loci) do
        result[locus] = Catalog.normalize(locus, traits[locus])
    end
    return result
end

function Catalog.validate(traits)
    if type(traits) ~= "table" then return false end
    for _, locus in ipairs(Catalog.loci) do
        if not Catalog.isValid(locus, traits[locus]) then return false end
    end
    return true
end

function Catalog.visuals(traits)
    local canonical = Catalog.resolve(traits)
    local result = {}
    for _, locus in ipairs(Catalog.loci) do
        local entry = Catalog.get(locus, canonical[locus])
        result[locus] = entry.visualAssetId
    end
    return result
end

-- Compatibility is intentionally conservative: a trait map is compatible when
-- each locus is known.  Unknown/retired IDs can still be displayed safely via
-- resolve(), but callers must not treat the unresolved value as canonical.
function Catalog.compatible(value, id)
    if id ~= nil then return Catalog.isValid(value, id) end
    return Catalog.validate(value)
end

Catalog.isCompatible = Catalog.compatible
Catalog.normalizeTraits = Catalog.resolve

function Catalog.fallback(locus)
    return if validLocus(locus) then Catalog.fallbacks[locus] else nil
end

return Catalog
