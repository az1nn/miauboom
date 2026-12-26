local Growth = require("../src/shared/GrowthConfig")
local Rules = require("../src/shared/Rules")
local Family = require("../src/shared/Family")
local Save = require("../src/server/Save")

for _, edge in ipairs({{29, "young"}, {59, "adult"}, {89, "giant"}, {119, "boom"}}) do
    local xp, transition = edge[1], edge[2]
    local stage = Growth.stage(xp)
    assert(#Growth.transitions(xp - 1, xp) == 0)
    local crossings = Growth.transitions(xp, xp + 1)
    assert(#crossings == 1 and crossings[1].id == transition)
    local profile = Rules.new()
    profile.cat.xp = xp
    profile.cat.stage = stage
    assert(Rules.apply(profile, "care", 1))
    assert(profile.cat.xp == math.min(Growth.maxXp, xp + 6) and profile.coins == 5)
    if transition == "boom" then
        assert(profile.cat.phase == "choose" and profile.cat.points == 0)
    else
        assert(profile.cat.stage == transition and profile.cat.phase == "care" and profile.cat.points == 1)
    end
end
assert(table.concat(Growth.crossed(29, 999), ",") == "young,adult,giant,boom")
assert(#Growth.transitions(120, 121) == 0)

local db = {now = 100}
function db:GetAsync(key) return self[key] end
function db:UpdateAsync(key, update)
    if self.offline then error("offline") end
    local record = update(self[key])
    if record then self[key] = record end
    return record
end
local function clock() return db.now end
local function open(key) return assert(Save.open(db, key, Rules.new, Rules.migrate)) end
local owner = open("family")
local profile = owner.profile
profile.cat.xp = 119
profile.cat.points = 3
assert(Rules.apply(profile, "care", 1, "boom-care"))
local cat = profile.cat
local record = cat.boomRecord
local left, right = table.unpack(record.options)
assert(record.snapshot.stage == "giant" and record.snapshot.boomVariant == "neutral" and record.snapshot.careCount == 1)
assert(record == Family.materializeBoom(profile.family, cat))
assert(not Family.choose(profile.family, record, "no-such-option"))
assert(left.outcome == "pending" and right.outcome == "pending")
assert(not Rules.apply(profile, "care", 2) and not Rules.apply(profile, "buy", 1))
local unstable = {boomId = cat.boomId, optionId = left.optionId, generation = cat.generation + 1}
assert(select(2, Rules.apply(profile, "pick", unstable, "bad-generation")) == "STALE_GENERATION")
unstable.generation, unstable.boomId = cat.generation, "other-boom"
assert(select(2, Rules.apply(profile, "pick", unstable, "wrong-boom")) == "CONFLICT")
unstable.boomId, unstable.optionId = cat.boomId, "unknown-option"
assert(select(2, Rules.apply(profile, "pick", unstable, "wrong-option")) == "INVALID_INPUT")
assert(not Rules.apply(profile, "pick", 1, "missing-binding"))
local needs = table.clone(cat.needs)
Rules.tick(profile)
for i, value in ipairs(needs) do assert(cat.needs[i] == value) end
assert(Save.write(owner, "pending-token", profile, clock))

-- Opening a day later does not decay care needs or reroll a pending pair.
db.now += 86400
local a, b = open("family"), open("family")
for i, value in ipairs(needs) do assert(a.profile.cat.needs[i] == value) end
assert(a.profile.cat.boomId == cat.boomId and a.profile.cat.boomRecord.seed == record.seed)
assert(a.profile.cat.boomOptions[1].optionId == left.optionId and a.profile.cat.boomOptions[2].optionId == right.optionId)
assert(a.profile.cat.boomOptions[1].traits.coat == left.traits.coat and a.profile.cat.boomOptions[2].skillId == right.skillId)
assert(a.profile.ftue.step == "choose")
local intent = {boomId = cat.boomId, generation = cat.generation, optionId = left.optionId}
assert(Rules.apply(a.profile, "pick", intent, "left"))
intent.optionId = right.optionId
assert(Rules.apply(b.profile, "pick", intent, "right"))
db.offline = true
assert(not Save.write(a, "left-token", a.profile, clock))
local unchanged = open("family").profile
assert(unchanged.cat.phase == "choose" and #unchanged.family.lineage == 0)
db.offline = false
assert(Save.write(a, "left-token", a.profile, clock))
assert(not Save.write(b, "right-token", b.profile, clock))
local heir = open("family").profile
assert(heir.cat.generation == 2 and heir.cat.catId == left.catId and heir.cat.parentId == cat.catId)
assert(heir.cat.coat == left.coat and heir.cat.skillIds[left.skillId] and heir.cat.points == 3 and heir.cat.xp == 0)
assert(heir.ftue.step == "explore" and heir.coins == profile.coins)
assert(not Rules.apply(heir, "pick", intent, "right"))
local page, cursor = Family.list(heir, nil, 1)
assert(#page == 1 and cursor == nil and page[1].predecessorCatId == cat.catId)
assert(page[1].options[1].outcome == "selected" and page[1].options[2].outcome == "not_selected")
assert(page[1].snapshot.boomVariant == "neutral")

-- V1 displayed gifts and numeric coats before it stored any BOOM record.
local legacy = {coins = 24, owned = {['2'] = true}, cat = {
    generation = 7, coat = 2, stats = {2, 4, 5}, skills = {true, false, true},
    xp = 120, phase = "choose", gifts = {3, 2}, points = 2,
}}
db.legacy = {version = 1, token = "legacy", data = legacy}
local migrated, migratedAgain = open("legacy"), open("legacy")
local restored = migrated.profile.cat
assert(restored.generation == 7 and restored.gifts[1] == 3 and restored.gifts[2] == 2)
assert(restored.boomOptions[1].statBonus == 3 and restored.boomOptions[1].coat == 3 and restored.boomOptions[1].skillId == "napper")
assert(restored.boomOptions[2].statBonus == 2 and restored.boomOptions[2].coat == 1 and restored.boomOptions[2].skillId == "hunter")
assert(restored.boomId == migratedAgain.profile.cat.boomId and restored.boomOptions[1].catId == migratedAgain.profile.cat.boomOptions[1].catId)
assert(#migrated.profile.family.lineage == 0 and migrated.profile.cat.parentId == nil)
assert(Rules.apply(migrated.profile, "pick", {generation = 7, boomId = restored.boomId, optionId = restored.boomOptions[2].optionId}, "legacy-pick"))
assert(migrated.profile.cat.stats[2] == 5 and migrated.profile.cat.skillIds.hunter and migrated.profile.cat.skillIds.napper)
assert(migrated.profile.inventory.owned.golden_bell and migrated.profile.coins == 24)
assert(Save.write(migrated, "migrated-token", migrated.profile, clock))
assert(open("legacy").profile.cat.catId == migrated.profile.cat.catId)
print("PASS: XP edges, immutable choices, durable single selection, V1 choose migration, and day-later restore")
