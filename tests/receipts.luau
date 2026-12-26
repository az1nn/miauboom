local EntitlementService = require("../src/server/EntitlementService")
local ReceiptHandler = require("../src/server/ReceiptHandler")

local function clone(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for key, child in value do result[clone(key, seen)] = clone(child, seen) end
    return result
end

local catalog = {
    catalog = {
        scarf = {
            itemId = "scarf",
            platformType = "game_pass",
            platformId = 101,
            gamePassId = 101,
            effectId = nil,
        },
    },
}
function catalog.allowlisted(itemId)
    local item = catalog.catalog[itemId]
    return item ~= nil and item.platformType == "game_pass" and item.platformId == 101 and item.effectId == nil
end

local db = { family = {coins = 12, entitlements = {}, receiptLedger = {}, entitlementLedger = {}} }
function db:UpdateAsync(key, transform)
    if self.fail then error("store unavailable") end
    local result = transform(self[key])
    if result == nil then return nil end
    self[key] = result
    return result
end

local marketplace = { calls = 0, owned = true }
function marketplace:UserOwnsGamePassAsync(userId, passId)
    self.calls += 1
    assert(userId == 7 and passId == 101)
    if self.fail then error("marketplace unavailable") end
    return self.owned
end

local session = {
    profile = {coins = 12, entitlements = {}, receiptLedger = {}, entitlementLedger = {}},
    store = db,
    key = "family",
}
local service = EntitlementService.new({catalog = catalog, enabled = true, marketplace = marketplace, clock = function() return 10 end})
local granted, reason = service:reconcile(session, 7, "scarf")
assert(granted and reason == "GRANTED" and service:owns(session, "scarf"))
assert(marketplace.calls == 1 and db.family.entitlements.scarf)
local replay, replayReason = service:reconcile(session, 7, "scarf")
assert(replay and replayReason == "ALREADY_OWNED" and marketplace.calls == 1)

local unavailable = {profile = {coins = 12, entitlements = {}, receiptLedger = {}, entitlementLedger = {}}, store = db, key = "unavailable"}
db.unavailable = clone(unavailable.profile)
db.fail = true
local before = clone(unavailable.profile)
local failed, failedReason = service:reconcile(unavailable, 7, "scarf")
assert(not failed and failedReason == "UNAVAILABLE")
assert(unavailable.profile.entitlements.scarf == nil and unavailable.profile.coins == before.coins)
db.fail = false
marketplace.fail = true
local marketBefore = clone(unavailable.profile)
local marketFailed, marketReason = service:reconcile(unavailable, 7, "scarf")
assert(not marketFailed and marketReason == "UNAVAILABLE")
assert(unavailable.profile.entitlements.scarf == marketBefore.entitlements.scarf)
marketplace.fail = false

local products = {
    [9001] = {productId = 9001, itemId = "scarf", kind = "developer_product", allowlisted = true},
}
local handlerSession = {
    profile = {coins = 12, entitlements = {}, receiptLedger = {}, entitlementLedger = {}},
    store = db,
    key = "receipt",
}
db.receipt = clone(handlerSession.profile)
local handler = ReceiptHandler.new({entitlementService = service, products = products, sessions = {[7] = handlerSession}, enabled = true})
local receipt = {PlayerId = 7, PurchaseId = "purchase-1", ProductId = 9001}
local receiptOk, receiptReason = handler:process(receipt)
assert(receiptOk and receiptReason == "GRANTED")
assert(handlerSession.profile.entitlements.scarf and handlerSession.profile.receiptLedger["purchase-1"].grantState == "granted")
local coinsBeforeEquip = handlerSession.profile.coins
local equipped, equipReason = service:equip(handlerSession, "scarf")
assert(equipped and equipReason == "EQUIPPED" and handlerSession.profile.cosmetic == "scarf")
assert(handlerSession.profile.coins == coinsBeforeEquip)
local callsBeforeReplay = marketplace.calls
local duplicate, duplicateReason = handler:process(receipt)
assert(duplicate and duplicateReason == "REPLAY" and marketplace.calls == callsBeforeReplay)
assert(handler:processReceipt(receipt) == ReceiptHandler.PURCHASE_GRANTED)
local unknown, unknownReason = handler:process({PlayerId = 7, PurchaseId = "purchase-2", ProductId = 9002})
assert(not unknown and unknownReason == "INVALID_PRODUCT")
local crossPlayer, crossReason = handler:process(
    {PlayerId = 7, PurchaseId = "purchase-3", ProductId = 9001},
    {userId = 8, profile = {}, store = db, key = "cross-player"}
)
assert(not crossPlayer and crossReason == "NOT_AUTHORIZED")

local forged, forgedReason = handler:process({PlayerId = 7, PurchaseId = "purchase-4", ProductId = 9001}, {profile = {}, store = db, key = "forged"})
assert(not forged and forgedReason == "UNAVAILABLE")
local off = EntitlementService.new({catalog = catalog, enabled = false})
local ownedProfile = {entitlements = {scarf = true}, receiptLedger = {}}
assert(off:owns(ownedProfile, "scarf"))
local newGrant, offReason = off:grant(ownedProfile, "scarf")
assert(newGrant and offReason == "REPLAY")
local missingGrant, missingReason = off:grant({entitlements = {}}, "scarf")
assert(not missingGrant and missingReason == "UNAVAILABLE")

local defaultHandler = ReceiptHandler.new({enabled = true})
local noDeveloperProduct, noProductReason = defaultHandler:process(receipt, handlerSession)
assert(not noDeveloperProduct and noProductReason == "INVALID_PRODUCT")
print("PASS: cosmetic entitlement allowlist, durable grant/replay, receipt failure and flag-off safety")
