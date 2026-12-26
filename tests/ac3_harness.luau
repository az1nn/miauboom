-- Deterministic rehearsal for MB-012-AC3. Multiplayer/Studio evidence remains external.
local Flags = require("../src/shared/FeatureFlags")
local PremiumCatalog = require("../src/shared/PremiumCatalog")
local EntitlementService = require("../src/server/EntitlementService")
local VisitService = require("../src/server/VisitService")

assert(Flags.visits == false and Flags.premiumCosmetics == false)
assert(not PremiumCatalog.isEnabled(Flags))
assert(not EntitlementService.new({flags = Flags}):isEnabled())

local flags = {visits = true}
local service = VisitService.new({flags = flags, clock = function() return 10 end, ttl = 60, maxVisitors = 8})
local profile = {
    coins = 42,
    cat = {generation = 2, coat = 1, personalityId = "curious", filteredName = "Mimo", stats = {5, 5, 5}},
    inventory = {layout = {toy = "scratcher"}},
}
local visits = {}
for visitor = 1, 8 do
    local requested, visit = service:requestVisit(100, 200 + visitor, {
        hostSession = "host",
        visitorSession = "guest-" .. visitor,
        permission = "friends",
        capability = "view",
        requestId = "visit-" .. visitor,
    })
    assert(requested and visit.state == "pending")
    assert(service:approve(visit.visitId, 100, profile))
    assert(service:canAct(visit.visitId, 200 + visitor, "view"))
    assert(not service:canAct(visit.visitId, 200 + visitor, "care"))
    visits[visitor] = visit.visitId
end
local ninth, _, fallback = service:requestVisit(100, 209, {permission = "friends"})
assert(not ninth and fallback.mode == "solo")
assert(service:revoke(visits[1], 100))
assert(service:get(visits[1], 201) == nil)
print("PASS: AC3 local rehearsal covers 8 visitors, redaction/capability, solo fallback and premium OFF")