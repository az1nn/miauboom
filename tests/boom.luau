local Growth = require("../src/shared/GrowthConfig")
local Rules = require("../src/shared/Rules")
local Family = require("../src/shared/Family")

assert(#Growth.transitions(29, 30) == 1 and Growth.transitions(29, 30)[1].id == "young")
assert(#Growth.transitions(59, 60) == 1 and Growth.transitions(59, 60)[1].id == "adult")
assert(#Growth.transitions(89, 90) == 1 and Growth.transitions(89, 90)[1].id == "giant")
assert(#Growth.transitions(119, 120) == 1 and Growth.transitions(119, 120)[1].id == "boom")
assert(#Growth.transitions(0, 120) == 4)
local profile = Rules.new()
profile.cat.xp = 119
profile.cat.stage = Growth.stage(119)
local before = profile.coins
local ok = Rules.apply(profile, "care", 1)
assert(ok and profile.cat.phase == "choose" and profile.cat.boomRecord.status == "pending")
assert(profile.cat.boomRecord == Family.materializeBoom(profile.family, profile.cat, {}))
local record = profile.cat.boomRecord
assert(#record.options == 2 and record.options[1].optionId ~= record.options[2].optionId)
local selected = record.options[1].optionId
assert(Family.choose(profile.family, record, selected))
assert(Family.choose(profile.family, record, selected))
assert(not Family.choose(profile.family, record, record.options[2].optionId))
assert(record.status == "selected" and record.options[1].outcome == "selected" and record.options[2].outcome == "not_selected")
assert(#profile.family.lineage == 1 and profile.coins > before)
local page, cursor = Family.list(profile, nil, 1)
assert(#page == 1 and cursor == nil)
print("PASS: growth boundaries, deterministic BOOM materialization, pick idempotency and lineage record")