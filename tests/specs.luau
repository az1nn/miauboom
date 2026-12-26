local R = require("../src/shared/Rules")
local Growth = require("../src/shared/GrowthConfig")
local Family = require("../src/shared/Family")
local Inventory = require("../src/shared/Inventory")
local Visit = require("../src/shared/VisitPolicy")
local Commerce = require("../src/shared/Commerce")
local FTUE = require("../src/shared/FTUE")
local Transport = require("../src/shared/Transport")
local Cozy = require("../src/shared/CozyCatalog")
local Personality = require("../src/shared/PersonalityCatalog")

assert(Growth.stage(0) == "kitten")
assert(Growth.stage(30) == "young")
assert(Growth.stage(60) == "adult")
assert(Growth.stage(90) == "giant")
local crossed = Growth.crossed(29, 120)
assert(#crossed == 4 and crossed[1] == "young" and crossed[4] == "boom")

for _, id in Personality.ids do assert(Personality.isValid(id)) end
assert(Personality.normalize("unknown") == Personality.defaultId)

local profile = R.new()
profile.coins = 100
local bought, item = Inventory.buy(profile, "scratcher", "purchase-1")
assert(bought and item.itemId == "scratcher" and profile.coins == 70)
assert(Inventory.buy(profile, "scratcher", "purchase-1"))
assert(not Inventory.buy(profile, "scratcher", "purchase-2"))
assert(Inventory.place(profile, "toy", "scratcher"))
assert(not Inventory.place(profile, "bed", "scratcher"))

local parsed, requestId = Transport.parse({protocolVersion = 1, requestId = "r1", action = "care", input = 1, generation = 1})
assert(parsed.action == "care" and requestId == "r1")
assert(not Transport.parse({protocolVersion = 2, requestId = "r2", action = "care"}))
local session = {}
assert(not Transport.seen(session, "r1") and Transport.seen(session, "r1"))

local f = FTUE.new()
assert(FTUE.advance(f, "care") and f.step == "first_care")
assert(FTUE.advance(f, "care") and f.step == "growth")
assert(FTUE.dismiss(f) and FTUE.reopen(f) == "growth")

local family = Family.new("test-family")
local first = Family.newCat(family, 1, nil, {coat = 1})
local boom = Family.materializeBoom(family, first)
assert(Family.validate(boom) and boom.options[1].optionId ~= boom.options[2].optionId)
local ok, heir = Family.choose(family, boom, boom.options[1].optionId)
assert(ok and heir.catId == boom.options[1].catId)
assert(not Family.choose(family, boom, boom.options[2].optionId))
local projection = Visit.projection(profile)
assert(projection and projection.coins == nil and projection.stats == nil)
assert(not Visit.canVisit(1, 2, "friends"))
assert(not Commerce.grantReceipt(profile, "purchase", "unknown"))
assert(not Commerce.equip(profile, "cozy_scarf"))
assert(#Cozy.inventory() == 15 and Cozy.resolve("comida").fallback == "3d")

local p = R.new()
p.cat.xp = 119
p.cat.needs[1] = 0
assert(R.apply(p, "care", 1) and p.cat.phase == "choose")
local boomId = p.cat.boomId
local optionId = p.cat.boomOptions[1].optionId
assert(R.apply(p, "pick", optionId) and p.cat.generation == 2)
assert(p.cat.parentId ~= nil and boomId ~= nil)
print("PASS: MB-003..013 domain contracts and safety gates")
