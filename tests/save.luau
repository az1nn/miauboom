local S = require("../src/server/Save")
local R = require("../src/shared/Rules")
local db = {}
function db:GetAsync(k)
    return self[k]
end
function db:UpdateAsync(k, fn)
    local value = fn(self[k])
    if value then
        self[k] = value
    end
    return value
end
local a = assert(S.open(db, "cat", R.new))
local b = assert(S.open(db, "cat", R.new))
R.apply(a.profile, "care", 1)
assert(S.write(a, "v1", a.profile))
assert(S.write(a, "v1", a.profile))
assert(not S.write(b, "stale", b.profile))
local c = assert(S.open(db, "cat", R.new))
assert(c.profile.coins == 5 and c.profile.cat.poop)
assert(S.write(c, "v2", c.profile))
assert(not S.write(a, "v3", a.profile))
db.cat.version = 3
assert(S.open(db, "cat", R.new) == nil)
local v1 = {version = 1, token = "legacy", data = R.new()}
db.legacy = v1
local migrated = assert(S.open(db, "legacy", R.new, R.migrate))
assert(migrated.migrated and migrated.revision == 0 and migrated.profile.cat.generation == 1)
print("PASS: gravação v2, migração v1, repetição, concorrência e versão desconhecida em memória")
