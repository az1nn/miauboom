local S = require("../src/server/Save")
local R = require("../src/shared/Rules")

local db = {values = {}, commits = 0}
local userIds, metadata = {1}, {test = "keep"}
local keyInfo = {
    GetUserIds = function() return userIds end,
    GetMetadata = function() return metadata end,
}
function db:GetAsync(key)
    if self.failRead then error("read failed") end
    return self.values[key]
end
function db:UpdateAsync(key, transform)
    if self.failBefore then error("write failed before commit") end
    local existing = self.values[key]
    local nextValue, users, fields = transform(existing, if existing then keyInfo else nil)
    if nextValue and self.concurrent then
        -- An atomic update can discard an earlier successful proposal and re-run the transform.
        self.values[key] = self.concurrent
        self.concurrent = nil
        nextValue, users, fields = transform(self.values[key], keyInfo)
        assert(nextValue == nil and users == nil and fields == nil)
    end
    if nextValue then
        if existing then assert(users == userIds and fields == metadata) end
        self.values[key] = nextValue
        self.commits += 1
        if self.failAfter then error("response lost after commit") end
    end
    return nextValue
end

local function open(key)
    return assert(S.open(db, key, R.new, R.migrate))
end

local a, b = open("cat"), open("cat")
assert(R.apply(a.profile, "care", 1))
assert(S.write(a, "v1", a.profile))
assert(S.write(a, "v1", a.profile))
assert(db.commits == 1 and a.persistedRevision == 1 and a.commandRevision == 0)
local saved, reason = S.write(b, "stale", b.profile)
assert(not saved and reason == "CONFLICT")
local c = open("cat")
assert(c.profile.coins == 5 and c.profile.cat.poop)
c.profile.cat.needs[1] = 37
assert(db.values.cat.data.cat.needs[1] ~= 37 and a.profile.cat.needs[1] ~= 37)
assert(S.write(c, "v2", c.profile))
assert(db.values.cat.data.cat.needs[1] == 37)
assert(not S.write(a, "v1", a.profile))
assert(not S.write(a, "v3", a.profile))

local absent = open("absent")
local winner = {version = 2, revision = 0, token = "other", updatedAt = 10, data = R.new()}
winner.data.coins = 41
db.concurrent = winner
saved, reason = S.write(absent, "absent-first", absent.profile)
assert(not saved and reason == "CONFLICT" and db.values.absent == winner)

local legacy = {version = 1, token = "legacy", data = R.new()}
db.values.legacy = legacy
local oldA, oldB = open("legacy"), open("legacy")
assert(oldA.migrated and oldA.revision == 0 and oldA.profile.cat.generation == 1)
assert(S.write(oldA, "legacy-first", oldA.profile))
saved, reason = S.write(oldB, "legacy-second", oldB.profile)
assert(not saved and reason == "CONFLICT" and db.values.legacy.token == "legacy-first")

local now = 30
local function clock() return now end
local unsure = open("unsure")
unsure.profile.coins = 21
db.failAfter = true
saved, reason = S.write(unsure, "retry-key", unsure.profile, clock)
assert(not saved and reason == "UNAVAILABLE" and unsure.persistedRevision == 0)
assert(db.values.unsure.data.coins == 21 and db.values.unsure.updatedAt == 30)
local commits = db.commits
unsure.profile.coins = 99
now = 41
saved, reason = S.write(unsure, "second-key", unsure.profile, clock)
assert(not saved and reason == "CONFLICT")
assert(S.write(unsure, "retry-key", unsure.profile, clock))
assert(db.commits == commits and unsure.persistedRevision == 1 and not unsure.migrated)
assert(db.values.unsure.data.coins == 21 and db.values.unsure.updatedAt == 30)
db.failAfter = false
assert(S.write(unsure, "second-key", unsure.profile, clock))
assert(db.values.unsure.data.coins == 99 and db.values.unsure.revision == 2 and db.values.unsure.updatedAt == 41)

local delayed = open("delayed")
delayed.profile.inventory.owned.scratcher = true
now = 50
db.failBefore = true
saved, reason = S.write(delayed, "delayed-key", delayed.profile, clock)
assert(not saved and reason == "UNAVAILABLE" and db.values.delayed == nil)
delayed.profile.inventory.owned.scratcher = nil
now = 60
db.failBefore = false
assert(S.write(delayed, "delayed-key", delayed.profile, clock))
assert(db.values.delayed.data.inventory.owned.scratcher and db.values.delayed.updatedAt == 50)

local factoryCalls = 0
local function unexpectedFactory()
    factoryCalls += 1
    return R.new()
end
local corrupt = {version = 99, token = "unknown", data = R.new()}
db.values.corrupt = corrupt
db.failRead = true
local invalid, unavailable = S.open(db, "missing", unexpectedFactory, R.migrate)
assert(not invalid and unavailable == "UNAVAILABLE" and db.values.missing == nil)
db.failRead = false
invalid, reason = S.open(db, "corrupt", unexpectedFactory, R.migrate)
assert(not invalid and reason == "INCOMPATIBLE" and db.values.corrupt == corrupt and factoryCalls == 0)
db.values.cat = corrupt
saved, reason = S.write(c, "do-not-overwrite", c.profile)
assert(not saved and reason == "INCOMPATIBLE" and db.values.cat == corrupt)

print("PASS: detached snapshots, competing writes, callback re-entry, ambiguous commit and fail-closed reads/writes")