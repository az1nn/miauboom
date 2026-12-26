local Inventory = require("../src/shared/Inventory")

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
local restoredReplay, restoredReplayReason = Inventory.restore(p, snapshot.layout, 0, "restore-1")
assert(restoredReplay and restoredReplayReason == "REPLAY" and p.inventory.layout.toy == "scratcher")

local asset = Inventory.resolveAsset("scratcher")
assert(asset and asset.assetId == nil and asset.fallback == "3d", "missing asset uses safe 3d fallback")
local projection = Inventory.projectLayout(p)
assert(#projection == 1 and projection[1].slot == "toy" and projection[1].fallback == "3d")

print("PASS: inventory funds, price authority, replay, layout CAS, preview, reset/restore and asset fallback")
