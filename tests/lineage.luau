local Catalog = require("../src/shared/TraitCatalog")
local Lineage = require("../src/shared/Lineage")
local Rules = require("../src/shared/Rules")
local Save = require("../src/server/Save")

local function same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for key, value in pairs(a) do
        if not same(value, b[key]) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end
    return true
end

local parent = {
    catId = "family-a:cat-1",
    generation = 1,
    traits = {coat = "coat.orange", eyes = "eyes.green", tail = "tail.long"},
}

-- The same identity and catalog version always produce the same seed/options.
local first = assert(Lineage.materialize("family-a:boom-1", parent, Catalog.catalogVersion))
local again = assert(Lineage.materialize("family-a:boom-1", parent, Catalog.catalogVersion))
assert(first.seed == Lineage.seed("family-a:boom-1", Catalog.catalogVersion))
assert(same(first.options, again.options))
assert(first.options[1].optionId ~= first.options[2].optionId)
assert(first.options[1].traits.coat ~= nil and first.options[2].traits.eyes ~= nil)
assert(Catalog.compatible(first.options[1].traits))
assert(Catalog.resolve({coat = "retired", eyes = "unknown", tail = 99}).coat == Catalog.fallback("coat"))

-- Updating the catalog version cannot rewrite a previously materialized BOOM.
local oldOptions = first.options
local newer = assert(Lineage.materialize("family-a:boom-1", parent, Catalog.catalogVersion + 1))
assert(first.catalogVersion ~= newer.catalogVersion)
assert(same(oldOptions, first.options))
local regeneratedOldVersion = assert(Lineage.materialize("family-a:boom-1", parent, first.catalogVersion))
assert(same(oldOptions, regeneratedOldVersion.options))

local lapsed = assert(Lineage.materialize("family-a:lapsed", parent))
lapsed.options[1].traits.coat = "coat.retired"
local _, _, archived = Lineage.commit(Lineage.new(), lapsed, lapsed.options[1].optionId)
assert(archived.options[1].traits.coat == "coat.retired")
assert(Catalog.visuals(archived.options[1].traits).coat == Catalog.get("coat", Catalog.fallback("coat")).visualAssetId)

assert(Catalog.requiredKinds(1, 1) == 6)
assert(Catalog.requiredKinds(8, 1) == 5 and Catalog.requiredKinds(1, 5) == 5)
local discovery = Rules.new()
discovery.cat.semanticStats.luck = 8
discovery.cat.semanticStats.intelligence = 5
assert(Rules.migrate(discovery))
assert(not table.find(Catalog.list("coat", discovery.family.discoveredTraitIds), "coat.cream"))
for _, action in ipairs({1, 2, 3}) do assert(Rules.apply(discovery, "care", action)) end
assert(next(discovery.family.discoveredTraitIds) == nil)
assert(Rules.apply(discovery, "care", 4))
assert(table.find(Catalog.list("coat", discovery.family.discoveredTraitIds), "coat.cream"))
assert(table.find(Catalog.list("eyes", discovery.family.discoveredTraitIds), "eyes.amber"))
assert(table.find(Catalog.list("tail", discovery.family.discoveredTraitIds), "tail.fluffy"))

local history = Lineage.new()
local ok, reason, committed = Lineage.commit(history, first, first.options[2].optionId, 123)
assert(ok and reason == "SELECTED")
assert(committed.options[1].outcome == "not_selected")
assert(committed.options[2].outcome == "selected")
assert(committed.predecessorCatId == parent.catId)
local replay, replayReason = Lineage.commit(history, first, first.options[2].optionId, 999)
assert(replay and replayReason == "ALREADY_SELECTED")
local conflict = Lineage.commit(history, first, first.options[1].optionId)
assert(not conflict)

-- A predecessor can only produce one committed BOOM.  This is separate from
-- BOOM idempotency and catches concurrent records with different boom IDs.
local second = assert(Lineage.materialize("family-a:boom-2", parent, Catalog.catalogVersion))
local duplicate, duplicateReason = Lineage.commit(history, second, second.options[1].optionId)
assert(not duplicate and duplicateReason == "DUPLICATE_PREDECESSOR")

-- Paginated reads contain only committed entries; they never invent ancestors.
local empty = Lineage.new()
local missing, missingCursor = Lineage.list(empty, 1, 10)
assert(#missing == 0 and missingCursor == nil)
local page, nextCursor = Lineage.list(history, 1, 1)
assert(#page == 1 and nextCursor == nil)
assert(page[1].predecessorCatId == parent.catId)

-- Drive the real owner-care domain, not just synthetic history writes.
local stress = Rules.new("family-01234567-89ab-cdef-0123-456789abcdef")
local cats = {[stress.cat.catId] = true}
for generation = 1, 1000 do
    for _ = 1, 60 do
        for action = 1, 6 do Rules.apply(stress, "care", action) end
        if stress.cat.phase == "choose" then break end
        Rules.tick(stress)
    end
    local cat = stress.cat
    assert(cat.phase == "choose" and cat.generation == generation)
    local record = cat.boomRecord
    local left, right = table.unpack(record.options)
    assert(Catalog.compatible(left.traits) and Catalog.compatible(right.traits))
    assert(left.traits.coat ~= right.traits.coat and left.catId ~= right.catId)
    assert(left.skillGrant ~= "" and right.skillGrant ~= "")
    for _, option in ipairs(record.options) do
        assert(not cats[option.catId])
        cats[option.catId] = true
    end
    local chosen = record.options[generation % 2 + 1]
    local intent = {boomId = record.boomId, optionId = chosen.optionId, generation = generation}
    local coins = stress.coins
    assert(Rules.apply(stress, "pick", intent, "pick-" .. generation))
    assert(not Rules.apply(stress, "pick", intent, "replay-" .. generation))
    assert(stress.cat.catId == chosen.catId and stress.cat.parentId == cat.catId and stress.coins == coins)
    assert(stress.cat.skillIds[chosen.skillId] and stress.cat.points <= 3)
    for index, value in ipairs(stress.cat.stats) do
        assert(value == math.min(10, cat.stats[index] + (if index == chosen.statBonus then 1 else 0)))
    end
end
local family = stress.family
assert(#family.lineage == Lineage.maxHistory and Lineage.maxHistory == 50)
assert(family.lineageSummary.total == 1000 and family.lineageSummary.dropped == 950)
assert(family.lineageSummary.selected == 1000 and family.lineageSummary.notSelected == 1000)
assert(family.lineage[1].generation == 951 and family.lineage[50].generation == 1000)
assert(Save.validateProfile(stress))
local allPages = {}
local cursor = 1
while cursor do
    local values, nextPage = Lineage.list(stress, cursor, 7)
    for _, entry in ipairs(values) do table.insert(allPages, entry) end
    cursor = nextPage
end
assert(#allPages == 50)
assert(allPages[1].generation == 951 and allPages[#allPages].generation == 1000)

for index = 2, #allPages do
    assert(allPages[index - 1].selectedCatId == allPages[index].predecessorCatId)
end
local retained = allPages[1]
assert(retained.options[1].outcome ~= retained.options[2].outcome and retained.snapshot.traitIds.coat ~= nil)

-- Deterministic local JSON serialization (no Studio or Roblox data service).
local function quote(value)
    return '"' .. value:gsub('[%z\1-\31\\"]', function(ch)
        return string.format('\\u%04x', string.byte(ch))
    end) .. '"'
end
local function json(value)
    if type(value) == "string" then return quote(value) end
    if type(value) == "number" or type(value) == "boolean" then return tostring(value) end
    local parts = {}
    if #value > 0 then
        for _, item in ipairs(value) do table.insert(parts, json(item)) end
        return "[" .. table.concat(parts, ",") .. "]"
    end
    for key, item in pairs(value) do table.insert(parts, quote(key) .. ":" .. json(item)) end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
end
local bytes = #json(stress)
assert(bytes < 131072, "bounded profile must fit local 128 KiB regression budget")
print("PASS: 1000 playable generations, paginated 50-entry history; serialized profile " .. bytes .. " bytes")
