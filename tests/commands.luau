local Protocol = require("../src/shared/Protocol")
local Transport = require("../src/shared/Transport")
local Flags = require("../src/shared/FeatureFlags")

assert(Protocol.protocolVersion == 2)
assert(Flags.interactiveCare and Flags.stagedBoom and not Flags.visits and not Flags.premiumCosmetics and not Flags.cozyAssets)

local command, requestId = Protocol.parse({
    protocolVersion = 2,
    requestId = "care-1",
    action = "care",
    generation = 1,
    expectedRevision = 0,
    input = 3,
})
assert(command and requestId == "care-1" and command.input == 3)
assert(not Protocol.parse({protocolVersion = 99, requestId = "bad-version", action = "care", input = 1}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "bad-action", action = "explode", input = 1}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "bad-input", action = "care", input = 1 / 0}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "bad-generation", action = "care", generation = 1.5, input = 1}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "stale-field", action = "care", input = 1, value = 1}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "forbidden", action = "care", input = function() end}))
assert(not Protocol.parse({protocolVersion = 2, requestId = string.rep("x", 81), action = "care", input = 1}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "missing-input", action = "care"}))
assert(Protocol.parse({protocolVersion = 2, requestId = "place-1", action = "place", input = {slot = "toy", itemId = "scratcher", layoutRevision = 0}}))
assert(not Protocol.parse({protocolVersion = 2, requestId = "place-2", action = "place", input = {slot = "toy", itemId = "scratcher", price = 0}}))

local session = {}
assert(not Protocol.seen(session, "once"))
assert(Protocol.seen(session, "once"))
Protocol.invalidate(session, "once")
assert(not Protocol.seen(session, "once"))

local response = Protocol.ok("care-1", 1, 2, {coins = 5})
assert(response and response.status == "OK" and response.requestId == "care-1" and response.revision == 2)
assert(not Protocol.error("care-1", "UNKNOWN_REASON"))

-- Existing v0.1 callers remain accepted through the adapter.
local legacy, legacyId = Transport.parse({protocolVersion = 1, requestId = "legacy", action = "care", input = 1, generation = 1})
assert(legacy and legacy.action == "care" and legacyId == "legacy")
local positional = Transport.parse("sync")
assert(positional and positional.action == "sync")

print("PASS: protocol envelopes, schemas, finite values, dedupe and legacy adapter")
