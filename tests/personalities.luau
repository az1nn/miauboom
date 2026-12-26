local Catalog = require("../src/shared/PersonalityCatalog")
local Presenter = require("../src/client/BehaviorPresenter")
local Rules = require("../src/shared/Rules")
local Save = require("../src/server/Save")

assert(Catalog.version == 2)
assert(#Catalog.ids == 5)
for _, id in Catalog.ids do
    local definition = Catalog.get(id)
    assert(definition.id == id)
    assert(type(definition.localizationKey) == "string")
    assert(#definition.preferredActions > 0 and #definition.idleStates >= 2)
    assert(#definition.reactions >= 2 and definition.effectCap == 1)
end
assert(Catalog.normalize("unknown") == "neutral")
assert(Catalog.get("unknown").id == "neutral")
assert(Catalog.get("neutral").id == "neutral")

for _, id in Catalog.ids do
    local first, firstPreference = Presenter.idle(id, "seed", 12)
    local second, secondPreference = Presenter.idle(id, "seed", 12)
    assert(first == second and firstPreference == secondPreference)
    assert(Catalog.get(id).idleStates[1] == first or Catalog.get(id).idleStates[2] == first)
end
assert(Presenter.idle("missing", 4, 8) == Presenter.idle("neutral", 4, 8))

local state = Presenter.begin({}, "bounce", 3)
assert(state.active and state.animation == "bounce" and state.generation == 3)
assert(Presenter.cancel(state, 2).active)
Presenter.cancel(state, 3)
assert(not state.active and state.animation == nil)
local played = Presenter.play("heart", {generation = 8})
assert(played.active and played.animation == "heart" and played.generation == 8)

for _, id in ipairs(Catalog.ids) do
    local profile = Rules.new()
    profile.cat.personalityId = id
    local snapshot = assert(Save.migrate(profile, Rules))
    assert(snapshot.cat.personalityId == id)
    for _, action in ipairs({1, 2, 3, 4, 5, 6}) do assert(Rules.apply(snapshot, "care", action)) end
    assert(snapshot.cat.xp == 36 and snapshot.coins == 33 and snapshot.cat.needs[4] == 90)
    assert(next(snapshot.inventory.owned) == nil)
end
local unknown = Rules.new()
unknown.cat.personalityId = "historical-unknown"
assert(Rules.migrate(unknown).cat.personalityId == "neutral")
assert(Rules.migrate(unknown).cat.personalityId == "neutral")
print("PASS: personality preferences, deterministic idle, cancellation, migration, and neutral domain effects")
