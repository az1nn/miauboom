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
print("PASS: schema v1/v2, migration, deep profile bounds and conflict-safe writes")