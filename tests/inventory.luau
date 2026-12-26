local Inventory = require("../src/shared/Inventory")
local Rules = require("../src/shared/Rules")
local Save = require("../src/server/Save")

local function profile(coins)
    return {
        coins = coins,
        inventory = {
            version = Inventory.version,
            owned = {},
            layout = {},
            layoutRevision = 0,
            effectsApplied = {},
        },
    }
end

local p = profile(100)
local bought, item = Inventory.buy(p, "scratcher", "buy-1", 1)
assert(bought and item.itemId == "scratcher" and p.coins == 70, "catalog price is authoritative")
local replayed, replayReason = Inventory.buy(p, "scratcher", "buy-1", 999)
assert(replayed and replayReason == "REPLAY" and p.coins == 70, "buy replay is idempotent")
assert(not Inventory.buy(p, "scratcher", "buy-2"), "owned item cannot be bought again")

local poor = profile(10)
assert(not Inventory.buy(poor, "cushion", "poor-1"), "insufficient funds reject")
assert(poor.coins == 10 and not Inventory.isOwned(poor, "cushion"))

local placed, layout, revision = Inventory.place(p, "toy", "scratcher", 0, "place-1")
assert(placed and layout.toy == "scratcher" and revision == 1, "first placement commits revision")
local placeReplay, placeReplayReason, replayLayout, replayRevision = Inventory.place(p, "toy", "scratcher", 0, "place-1")
assert(placeReplay and placeReplayReason == "REPLAY" and replayLayout.toy == "scratcher" and replayRevision == 1)
local stale, staleReason = Inventory.place(p, "toy", "scratcher", 0, "place-stale")
assert(not stale and staleReason == "STALE_REVISION", "concurrent layout revision rejects stale command")
assert(not Inventory.place(p, "unknown", "scratcher", 1), "unknown slot rejects")
assert(not Inventory.place(p, "bed", "scratcher", 1), "catalog slot constraint rejects")

local previewOk, preview = Inventory.preview(p, "toy", "scratcher")
assert(previewOk and preview.layout.toy == "scratcher" and p.inventory.layout.toy == "scratcher")
preview.layout.toy = nil
assert(p.inventory.layout.toy == "scratcher", "cancelled preview does not mutate profile")

local snapshot = {layout = {toy = "scratcher"}, layoutRevision = p.inventory.layoutRevision}
local resetOk, resetLayout, resetRevision = Inventory.resetLayout(p, 1, "reset-1")
assert(resetOk and next(resetLayout) == nil and resetRevision == 2)
local restored, restoredLayout, restoredRevision = Inventory.restore(p, snapshot.layout, 2, "restore-1")
assert(restored and restoredLayout.toy == "scratcher" and restoredRevision == 3)
local restoredReplay, restoredReplayReason = Inventory.restore(p, snapshot.layout, 2, "restore-1")
assert(restoredReplay and restoredReplayReason == "REPLAY" and p.inventory.layout.toy == "scratcher")
local changedReplay, changedReason = Inventory.restore(p, snapshot.layout, 0, "restore-1")
assert(not changedReplay and changedReason == "CONFLICT")
assert(not Inventory.place(p, "toy", "scratcher"))
assert(not Inventory.place(p, "bed", "cushion", 3))
assert(not Inventory.restore(p, {feeding = "scratcher"}, 3, "invalid"))
assert(p.inventory.layout.toy == "scratcher" and p.inventory.layout.feeding == nil and p.inventory.layoutRevision == 3)

local asset = Inventory.resolveAsset("scratcher")
assert(asset and asset.assetId == nil and asset.fallback == "3d", "missing asset uses safe 3d fallback")
local projection = Inventory.projectLayout(p)
assert(#projection == 1 and projection[1].slot == "toy" and projection[1].fallback == "3d")

local owner = Rules.new()
owner.coins = 100
assert(not Rules.apply(owner, "buy", {itemId = "scratcher", price = 1}, "forged-price"))
assert(owner.coins == 100 and not Inventory.isOwned(owner, "scratcher"))
owner.cat.semanticStats.strength = 10
assert(Rules.migrate(owner))
assert(Rules.apply(owner, "buy", "scratcher", "maxed"))
assert(owner.cat.stats[1] == 10 and owner.coins == 70)
assert(Inventory.place(owner, "toy", "scratcher", 0, "layout"))
owner.cat.xp = 119
assert(Rules.apply(owner, "care", 1))
assert(not Inventory.place(owner, "toy", "scratcher", 1))
assert(not Inventory.resetLayout(owner, 1))
local reloaded = assert(Save.migrate(owner, Rules))
local candidate = reloaded.cat.boomOptions[2]
local before = reloaded.coins
assert(Rules.apply(reloaded, "pick", {boomId = reloaded.cat.boomId, optionId = candidate.optionId, generation = 1}, "pick"))
assert(reloaded.inventory.layout.toy == "scratcher" and reloaded.inventory.layoutRevision == 1)
assert(reloaded.inventory.owned.scratcher and reloaded.coins == before)
assert(Rules.apply(reloaded, "buy", "scratcher", "maxed") and reloaded.coins == before)
assert(Rules.apply(reloaded, "care", 3))
assert(table.concat(Inventory.eligibleThemes(reloaded), ",") == "starter,garden")
assert(not Inventory.isOwned(reloaded, "garden"))
local legacy = Rules.new()
legacy.cat.semanticStats = nil
legacy.cat.stats = {2, 3, 4}
legacy.coins, legacy.owned, legacy.inventory = 10, {["1"] = true, ["2"] = true, ["3"] = true}, nil
assert(Rules.migrate(legacy) and Rules.migrate(legacy))
assert(legacy.inventory.layout.toy == "scratcher" and legacy.inventory.layout.bed == "cushion")
assert(legacy.inventory.owned.golden_bell and legacy.inventory.effectsApplied.golden_bell)
assert(table.concat(legacy.cat.stats, ",") == "2,3,4,1,1" and legacy.coins == 10)
local savedAsset = Inventory.catalog.scratcher
Inventory.catalog.scratcher = nil
local retired = Inventory.projectLayout(legacy)
Inventory.catalog.scratcher = savedAsset
assert(retired[2].itemId == "scratcher" and retired[2].fallback == "3d" and Inventory.isOwned(legacy, "scratcher"))
print("PASS: catalog funds, single entitlement, layout CAS and preview, legacy bonuses and BOOM restore")
