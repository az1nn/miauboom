local Catalog = require("../src/shared/TraitCatalog")
local Lineage = require("../src/shared/Lineage")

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

-- One thousand generations retain only the bounded recent history while the
-- summary keeps the durable count.  Every predecessor is real and distinct.
local stress = Lineage.new()
for generation = 1, 1000 do
    local cat = {catId = "family-stress:cat-" .. generation, generation = generation, traits = parent.traits}
    local record = assert(Lineage.materialize("family-stress:boom-" .. generation, cat, Catalog.catalogVersion))
    local accepted = Lineage.commit(stress, record, record.options[generation % 2 + 1].optionId)
    assert(accepted)
end
assert(#stress.lineage == Lineage.maxHistory and Lineage.maxHistory == 50)
assert(stress.lineageSummary.total == 1000 and stress.lineageSummary.dropped == 950)
assert(stress.lineage[1].generation == 951 and stress.lineage[50].generation == 1000)
local allPages = {}
local cursor = 1
while cursor do
    local values, nextPage = Lineage.list(stress, cursor, 7)
    for _, entry in ipairs(values) do table.insert(allPages, entry) end
    cursor = nextPage
end
assert(#allPages == 50)
assert(allPages[1].generation == 951 and allPages[#allPages].generation == 1000)

print("PASS: lineage determinism, catalog isolation, selected memory, bounded history, pagination, and no invented ancestors")
