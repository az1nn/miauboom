local Save = require("../src/server/Save")
local Rules = require("../src/shared/Rules")

local legacy = {version = 1, token = "legacy", data = Rules.new()}
assert(Save.validateEnvelope(legacy))
assert(Save.validate(legacy))
local migrated = assert(Save.migrate(legacy.data, Rules))
assert(migrated.schemaVersion == 1)
assert(Save.validateProfile(migrated))

local current = {version = 2, revision = 3, token = "current", updatedAt = 10, data = migrated}
assert(Save.validateEnvelope(current))
assert(not Save.validateEnvelope({version = 2, revision = 3, token = "x", updatedAt = 10, data = {coins = 0}}))
assert(not Save.validateEnvelope({version = 2, revision = 3, token = "x", updatedAt = 10, data = migrated, extra = true}))
assert(not Save.validateEnvelope({version = 99, revision = 0, token = "x", updatedAt = 10, data = migrated}))
assert(not Save.validateEnvelope({version = 2, revision = 0 / 0, token = "x", updatedAt = 10, data = migrated}))
local invalid = Rules.new()
invalid.cat.phase = "unknown"
assert(not Save.validateProfile(invalid))
invalid = Rules.new()
invalid.cat.xp = 121
assert(not Save.validateProfile(invalid))
invalid = Rules.new()
invalid.family = true
assert(not Save.validateProfile(invalid))
invalid.family = nil
assert(not Save.validateProfile(invalid))
invalid = Rules.new()
invalid.cat.needs[2] = nil
assert(not Save.validateProfile(invalid))
invalid = Rules.new()
invalid.inventory.owned = {scratcher = "yes"}
assert(not Save.validateProfile(invalid))
invalid = Rules.new()
invalid.receiptLedger = {entry = true}
assert(not Save.validateProfile(invalid))

local db = {}
function db:GetAsync(key) return self[key] end
function db:UpdateAsync(key, callback)
    local nextValue = callback(self[key])
    if nextValue then self[key] = nextValue end
    return nextValue
end

db.profile = legacy
local session = assert(Save.open(db, "profile", Rules.new, Rules.migrate))
assert(session.migrated and session.revision == 0)
assert(Save.write(session, "new-token", session.profile, function() return 20 end))
assert(db.profile.version == 2 and db.profile.revision == 1 and db.profile.updatedAt == 20)

-- Legacy v1 stored the two gifts, not materialized stable BOOM options.
local original = {
    coins = 71,
    owned = {["1"] = true},
    cat = {
        name = "Mimo", generation = 3, stats = {4, 3, 6}, coat = 2, xp = 120,
        needs = {61, 50, 69, 80}, pee = true, poop = false, phase = "choose",
        points = 2, skills = {true, false, true}, gifts = {1, 3},
    },
}
db.awaiting = {version = 1, token = "legacy-choose", data = original}
assert(Save.validateEnvelope(db.awaiting))
assert(not Save.validateEnvelope({version = 2, revision = 0, token = "current", updatedAt = 1, data = original}))
local opened = assert(Save.open(db, "awaiting", Rules.new, Rules.migrate))
local again = assert(Save.open(db, "awaiting", Rules.new, Rules.migrate))
local choice = opened.profile.cat
assert(choice.boomId == again.profile.cat.boomId and choice.boomOptions[2].optionId == again.profile.cat.boomOptions[2].optionId)
assert(choice.phase == "choose" and choice.generation == 3 and choice.gifts[1] == 1 and choice.gifts[2] == 3)
assert(choice.stats[1] == 4 and choice.stats[3] == 6 and choice.skills[3] and choice.needs[2] == 50)
assert(opened.profile.coins == 71 and opened.profile.inventory.owned.scratcher and original.family == nil)
assert(Save.write(opened, "saved-legacy-choose", opened.profile))
assert(db.awaiting.data.cat.boomOptions[1].optionId == choice.boomOptions[1].optionId)

local factoryUsed, migratorUsed = false, false
original.cat.gifts[2] = 4
db.malformed = {version = 1, token = "malformed", data = original}
local result, reason = Save.open(db, "malformed", function() factoryUsed = true end, function() migratorUsed = true end)
assert(result == nil and reason == "INVALID_PROFILE" and not factoryUsed and not migratorUsed)
original.cat.gifts[2] = 3
result, reason = Save.open(db, "malformed", Rules.new, function(profile)
    profile.coins = 0
    error("migration failed after a change")
end)
assert(result == nil and reason == "INVALID_PROFILE" and original.coins == 71 and db.malformed.version == 1)
print("PASS: v1 legacy choose validation, detached migration, v2 bounds and preserved progress")