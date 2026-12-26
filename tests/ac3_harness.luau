-- Deterministic rehearsal for MB-012-AC3. Multiplayer/Studio evidence remains external.
local Flags = require("../src/shared/FeatureFlags")
local PremiumCatalog = require("../src/shared/PremiumCatalog")
local EntitlementService = require("../src/server/EntitlementService")
local Village = require("../src/server/VisitService")
local Rules = require("../src/shared/Rules")

assert(Flags.visits == false and Flags.premiumCosmetics == false)
assert(not PremiumCatalog.isEnabled(Flags))
assert(not EntitlementService.new({flags = Flags}):isEnabled())

local service = Village.new({
    flags = {visits = true}, clock = function() return 10 end, ttl = 60,
    newHandle = function() return "test-handle" end,
    canInteract = function() return true end,
})
local function resident(index)
    return {userId = -index, sessionId = "test-session-" .. index, profile = Rules.new()}
end

local host = resident(1)
host.profile.coins = 42
host.profile.cat.stats = {5, 5, 5}
host.profile.inventory.owned = {scratcher = true}
host.profile.inventory.layout = {toy = "scratcher"}
assert(service:join(host))
assert(service:handle(host, {operation = "optIn", enabled = true}, "opt-in"))
local visitors, visits = {}, {}
for index = 2, 8 do
    local visitor = resident(index)
    visitors[index] = visitor
    local joined, plot = service:join(visitor)
    assert(joined and plot.slot == index)
    local listed, list = service:handle(visitor, {operation = "list"}, "list")
    assert(listed and #list.plots == 1)
    local requested, visit = service:handle(visitor, {operation = "request", targetHandle = list.plots[1].targetHandle}, "request")
    assert(requested and visit.visit.state == "pending")
    local visitId = visit.visit.visitId
    assert(service:handle(host, {operation = "approve", visitId = visitId}, "approve-" .. index))
    local viewed, view = service:handle(visitor, {operation = "view", visitId = visitId}, "view")
    assert(viewed and view.projection.layout.toy == "scratcher" and view.projection.coins == nil)
    assert(not service:handle(visitor, {operation = "care", visitId = visitId}, "care"))
    visits[index] = visitId
end
local ninth, _, fallback = service:join(resident(9))
assert(not ninth and fallback.mode == "solo")
assert(service:handle(host, {operation = "revoke", visitId = visits[2]}, "revoke"))
assert(not service:handle(visitors[2], {operation = "view", visitId = visits[2]}, "view-again"))
print("PASS: AC3 local rehearsal covers 8 residents, consent/redaction, solo fallback and premium OFF")
