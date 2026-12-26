local PremiumService = require("../src/server/PremiumService")
local ReceiptHandler = require("../src/server/ReceiptHandler")
local Save = require("../src/server/Save")
local Rules = require("../src/shared/Rules")
local Family = require("../src/shared/Family")
local Catalog = require("../src/shared/PremiumCatalog")

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, child in value do result[key] = copy(child) end
    return result
end

local function equal(a, b)
    if type(a) ~= "table" then return a == b end
    if type(b) ~= "table" then return false end
    for key, value in a do if not equal(value, b[key]) then return false end end
    for key in b do if a[key] == nil then return false end end
    return true
end

-- IDs below belong only to dependency-injected offline fixtures.
local passId, trialPassId, productId, secondProductId = 101, 102, 901, 902
local catalog = {catalog = {
    scarf = {itemId = "scarf", label = "Scarf", presentationAssetId = "scarf", platformType = "game_pass", approved = true, platformId = passId},
    sparkles = {itemId = "sparkles", label = "Sparkles", presentationAssetId = "sparkles", platformType = "game_pass", approved = true, platformId = trialPassId},
    badge = {itemId = "badge", label = "Badge", presentationAssetId = "badge"},
    unapproved = {itemId = "unapproved", label = "Unapproved", presentationAssetId = "hidden", platformType = "game_pass", platformId = 103},
}}
local products = {
    [productId] = {productId = productId, itemId = "badge", kind = "developer_product", approved = true},
    [secondProductId] = {productId = secondProductId, itemId = "scarf", kind = "developer_product", approved = true},
}

local function newStore()
    local store = {records = {}, writes = 0}
    function store:GetAsync(key) return copy(self.records[key]) end
    function store:UpdateAsync(key, transform)
        if self.fail == "before" then error("store unavailable") end
        local result = transform(copy(self.records[key]))
        if result == nil then return nil end
        if self.beforeCommit then self.beforeCommit() end
        self.records[key] = copy(result)
        self.writes += 1
        if self.fail == "after" then error("response lost after durable write") end
        return copy(result)
    end
    return store
end

local function fixture(config, developerProducts, store, flags)
    local env = {sessions = {}, byId = {}, notifications = {}, store = store or newStore(), flags = flags or {premiumCosmetics = true}}
    local market = {lookups = 0, prompts = 0, ownership = {}, PromptGamePassPurchaseFinished = {}}
    function market.PromptGamePassPurchaseFinished:Connect(callback)
        assert(self.callback == nil, "purchase signal bound twice")
        self.callback = callback
        return {}
    end
    function market:GetPassOwnershipAsync(player, checkedPassId)
        assert(checkedPassId == passId or checkedPassId == trialPassId, "unapproved product reached platform")
        assert(env.sessions[player], "unauthenticated player reached platform")
        self.lookups += 1
        if self.onLookup then self.onLookup() end
        if self.fail then error("marketplace unavailable") end
        local owned = self.ownership[player.UserId] and self.ownership[player.UserId][checkedPassId] == true or false
        return {Owned = owned, Active = owned or self.trial == checkedPassId}
    end
    function market:UserOwnsGamePassAsync() error("temporary access is not permanent ownership") end
    function market:PromptGamePassPurchase(player, promptedPassId)
        assert(promptedPassId == passId or promptedPassId == trialPassId, "unapproved product prompted")
        assert(env.sessions[player], "prompted wrong player")
        self.prompts += 1
        self.lastPromptId, self.lastPlayer = promptedPassId, player
    end
    function market:finish(player, finishedPassId, purchased)
        self.PromptGamePassPurchaseFinished.callback(player, finishedPassId, purchased)
    end
    env.market = market
    env.premium = PremiumService.new({
        catalog = config,
        developerProducts = developerProducts,
        marketplace = market,
        flags = env.flags,
        clock = function() return 10 end,
        resolveSession = function(player) return env.sessions[player] end,
        resolveReceiptSession = function(userId) return env.byId[userId] end,
        persist = function(session, candidate)
            if session.premiumWriting then return false, "UNAVAILABLE" end
            session.premiumWriting = true
            local token = tostring(env.store.writes + 1)
            local ok, reason = Save.write(session, token, candidate, function() return 10 end)
            session.premiumWriting = nil
            if not ok then return false, reason end
            return true, env.store:GetAsync(session.key).data
        end,
        notify = function(player, session, reason)
            assert(env.sessions[player] == session and session.player == player)
            env.notifications[#env.notifications + 1] = {userId = player.UserId, reason = reason}
        end,
    })
    function env:join(userId)
        local player = {UserId = userId}
        local session = assert(Save.open(self.store, tostring(userId), Rules.new, Rules.migrate))
        session.player, session.userId = player, userId
        self.sessions[player], self.byId[userId] = session, session
        return player, session
    end
    function env:leave(player)
        self.sessions[player], self.byId[player.UserId] = nil, nil
    end
    return env
end

local disabled = fixture(catalog, nil, nil, {premiumCosmetics = false})
local default = fixture(nil)
local unapproved = fixture({catalog = {unapproved = catalog.catalog.unapproved}}, {[productId] = {productId = productId, itemId = "unapproved", kind = "developer_product"}})
local duplicate = copy(catalog)
duplicate.catalog.sparkles.platformId = passId
local ambiguous = fixture(duplicate)
for _, env in {disabled, default, unapproved, ambiguous} do
    -- Fail if disabled binding even reads the marketplace's properties.
    setmetatable(env.market, {__index = function() error("marketplace accessed while gated") end})
    local existingHandler = function() error("unconfigured adapter touched receipt handler") end
    env.market.ProcessReceipt = existingHandler
    env.premium:bind()
    local player, session = env:join(1)
    assert(env.market.ProcessReceipt == existingHandler and env.market.PromptGamePassPurchaseFinished.callback == nil)
    local ok, reason = env.premium:handle(player, session, {operation = "prompt", itemId = "cozy_scarf"}, 1)
    assert(not ok and reason == "UNAVAILABLE")
    assert(not env.premium:handle(player, session, {operation = "list"}, 1) and not env.premium:reconcile(player))
    assert(env.market.lookups == 0 and env.market.prompts == 0)
end
assert(not Catalog.isEnabled())

local env = fixture(catalog)
env.premium:bind()
env.premium:bind()
local player, session = env:join(7)
local other, otherSession = env:join(8)
local prompt = {operation = "prompt", itemId = "scarf"}
local equip = {operation = "equip", itemId = "scarf"}
local ok, list = env.premium:handle(player, session, {operation = "list"}, 1)
assert(ok and equal(list.items, {{itemId = "scarf", label = "Scarf"}, {itemId = "sparkles", label = "Sparkles"}}))
assert(env.market.ProcessReceipt == nil and env.market.lookups == 0)
assert(not env.premium:handle(other, session, prompt, 1))
assert(not env.premium:handle(player, session, {operation = "receipt", itemId = "scarf"}, 1))
assert(not env.premium:handle(player, session, {operation = "prompt", itemId = "scarf", productId = passId}, 1))
assert(not env.premium:handle(player, session, {operation = "prompt", itemId = "unapproved"}, 1))
assert(not env.premium:handle(player, session, prompt, 0))
otherSession.profile.cat.phase = "choose"
local allowedInChoice, phaseReason = env.premium:handle(other, otherSession, prompt, 1)
assert(not allowedInChoice and phaseReason == "INVALID_PHASE")
otherSession.profile.cat.phase = "care"
assert(not env.premium:handle(player, session, equip, 1) and env.market.lookups == 0 and env.store.writes == 0)

-- Ownership verification can yield; stale commands must not open a prompt on resume.
env.market.onLookup = coroutine.yield
local stale = coroutine.create(function() return env.premium:handle(other, otherSession, prompt, 1) end)
assert(coroutine.resume(stale) and coroutine.status(stale) == "suspended")
otherSession.profile.cat.generation = 2
local resumed, prompted, staleReason = coroutine.resume(stale)
assert(resumed and not prompted and staleReason == "STALE_GENERATION" and env.market.prompts == 0)
env.market.onLookup = nil

assert(env.premium:handle(player, session, prompt, 1))
assert(env.market.lastPlayer == player and env.market.lastPromptId == passId and env.market.prompts == 1)
assert(not env.premium:handle(player, session, prompt, 1))
local lookups = env.market.lookups
env.market:finish(other, passId, true)
env.market:finish(player, trialPassId, true)
assert(env.market.lookups == lookups)
env.market:finish(player, passId, false)
assert(env.market.lookups == lookups and env.store.writes == 0)
assert(env.premium:handle(player, session, prompt, 1))
env.market.trial = passId
env.market:finish(player, passId, true)
assert(env.market.lookups > lookups and env.store.writes == 0 and session.profile.entitlements == nil)

-- An actual purchase confirmed by permanent ownership only becomes visible after a durable write.
assert(env.premium:handle(player, session, prompt, 1))
env.market.ownership[7] = {[passId] = true}
env.store.fail = "before"
env.market:finish(player, passId, true)
assert(session.profile.entitlements == nil and env.store.writes == 0 and env.notifications[1].reason == "UNAVAILABLE")
env.store.fail = nil
local promptsBefore = env.market.prompts
assert(env.premium:handle(player, session, prompt, 1))
assert(env.market.prompts == promptsBefore and session.profile.entitlements.scarf and env.store.records["7"].data.entitlements.scarf)
assert(env.premium:handle(other, otherSession, {operation = "prompt", itemId = "sparkles"}, 2))
env.market.ownership[8] = {[trialPassId] = true}
env.market:finish(other, trialPassId, true)
assert(otherSession.profile.entitlements.sparkles and not otherSession.profile.entitlements.scarf and env.notifications[#env.notifications].userId == 8)
local rejoining, rejoinedSession = env:join(9)
env.market.ownership[9] = {[passId] = true}
assert(env.premium:reconcile(rejoining))
assert(rejoinedSession.profile.entitlements.scarf and not rejoinedSession.profile.entitlements.sparkles and env.notifications[#env.notifications].userId == 9)
env.market.fail = true
assert(not env.premium:reconcile(player) and session.profile.entitlements.scarf)

-- Equip changes only the cosmetic field, and progression remains equivalent for a free family.
local before = copy(session.profile)
assert(env.premium:handle(player, session, equip, 1))
before.cosmetic = "scarf"
assert(equal(before, session.profile) and env.store.records["7"].data.cosmetic == "scarf")
local free = copy(session.profile)
free.cosmetic, free.entitlements, free.entitlementLedger = nil, nil, nil
for _, profile in {session.profile, free} do
    profile.cat.xp = Rules.goal - 1
    assert(Rules.apply(profile, "care", 1) and profile.cat.phase == "choose")
    assert(Rules.apply(profile, "pick", 1) and profile.cat.generation == 2)
    local album = Family.list(profile, nil, 1)
    assert(#album == 1)
end
assert(equal(session.profile.cat, free.cat) and equal(session.profile.family, free.family) and session.profile.coins == free.coins)
assert(session.profile.cosmetic == "scarf" and session.profile.entitlements.scarf)
assert(Save.write(session, "switch", session.profile, function() return 10 end))
env:leave(player)
player, session = env:join(7)
assert(session.profile.cat.generation == 2 and session.profile.cosmetic == "scarf" and session.profile.entitlements.scarf)
env.flags.premiumCosmetics = false
assert(not env.premium:handle(player, session, prompt, 2) and not env.premium:handle(player, session, equip, 2))
assert(session.profile.entitlements.scarf and env.market.prompts == promptsBefore + 1)

-- Official receipts never accept client-like shapes and do not acknowledge pending writes.
local receipts = fixture(catalog, products)
receipts.premium:bind()
local process = receipts.market.ProcessReceipt
local pending, granted = ReceiptHandler.NOT_PROCESSED_YET, ReceiptHandler.PURCHASE_GRANTED
local receipt = {PlayerId = 10, ProductId = productId, PurchaseId = "first"}
assert(process(receipt) == pending) -- no current session
local buyer, buyerSession = receipts:join(10)
local _, foreignSession = receipts:join(11)
receipts.byId[10] = foreignSession
assert(process(receipt) == pending)
receipts.byId[10] = buyerSession
assert(process({PlayerId = 10, ProductId = 99, PurchaseId = "first"}) == pending)
assert(process({playerId = 10, productId = productId, purchaseId = "first", session = buyerSession}) == pending)
assert(receipts.store.writes == 0)

receipts.store.fail = "before"
assert(process(receipt) == pending and buyerSession.profile.receiptLedger == nil and buyerSession.profile.entitlements == nil)
receipts.store.fail = nil
receipts.store.beforeCommit = coroutine.yield
local first = coroutine.create(function() return process(receipt) end)
assert(coroutine.resume(first) and coroutine.status(first) == "suspended")
assert(process(receipt) == pending and buyerSession.profile.receiptLedger == nil)
receipts.store.beforeCommit = nil
local finished, decision = coroutine.resume(first)
assert(finished and decision == granted and receipts.store.writes == 1)
assert(buyerSession.profile.entitlements.badge and buyerSession.profile.receiptLedger.first.grantState == "granted")
assert(#receipts.notifications == 1 and receipts.notifications[1].userId == buyer.UserId)
assert(process(receipt) == granted and receipts.store.writes == 1)
assert(process({PlayerId = 10, ProductId = secondProductId, PurchaseId = "first"}) == pending)
assert(not buyerSession.profile.entitlements.scarf)
assert(receipts.premium:handle(buyer, buyerSession, {operation = "equip", itemId = "badge"}, 1))
assert(buyerSession.profile.cosmetic == "badge")

-- Unexpected order, ambiguous commit and a stale concurrent session still dedupe after rejoin.
local staleServer = fixture(catalog, products, receipts.store)
staleServer.premium:bind()
staleServer:join(10)
local later = {PlayerId = 10, ProductId = secondProductId, PurchaseId = "third"}
local delayed = {PlayerId = 10, ProductId = productId, PurchaseId = "second"}
receipts.store.fail = "after"
assert(process(later) == pending and buyerSession.profile.receiptLedger.third == nil)
receipts.store.fail = nil
assert(staleServer.market.ProcessReceipt(later) == pending)
receipts:leave(buyer)
buyer, buyerSession = receipts:join(10)
local writesBefore = receipts.store.writes
assert(process(later) == granted and receipts.store.writes == writesBefore and buyerSession.profile.entitlements.scarf)
assert(process(delayed) == granted and receipts.store.writes == writesBefore + 1)
assert(buyerSession.profile.entitlementLedger.badge.purchaseId == "first" and buyerSession.profile.receiptLedger.second.itemId == "badge")
receipts.flags.premiumCosmetics = false
assert(process(receipt) == granted and process(later) == granted)
assert(process({PlayerId = 10, ProductId = productId, PurchaseId = "fourth"}) == pending)
assert(receipts.store.writes == writesBefore + 1 and buyerSession.profile.cosmetic == "badge")
print("PASS: native premium gating, permanent ownership, cosmetic parity, durable receipt replay and recovery")
