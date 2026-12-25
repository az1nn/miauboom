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
local a = S.open(db, "cat", R.new)
local b = S.open(db, "cat", R.new)
R.apply(a.profile, "care", 1)
assert(S.write(a, "v1", a.profile))
assert(S.write(a, "v1", a.profile))
assert(not S.write(b, "stale", b.profile))
local c = S.open(db, "cat", R.new)
assert(c.profile.coins == 5 and c.profile.cat.poop)
assert(S.write(c, "v2", c.profile))
assert(not S.write(a, "v3", a.profile))
db.cat.version = 2
assert(not pcall(S.open, db, "cat", R.new))
print("PASS: gravação, leitura, repetição, concorrência e versão desconhecida em memória")
