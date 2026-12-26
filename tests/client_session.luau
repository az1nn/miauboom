local Session = require("../src/client/ClientSession")
local View = require("../src/client/ClientView")

local session = Session.new()
local sync = assert(session:begin("sync"))
assert(sync.protocolVersion == 2 and sync.requestId == "1" and sync.generation == nil and sync.expectedRevision == nil)
assert(session:begin("sync") == nil)
local profile = {cat = {phase = "care", generation = 1, needs = {20, 20, 20, 20}}, preferences = {reducedMotion = false}}
local wrong, fresh = session:receive(profile, {requestId = "other", status = "OK", revision = 0})
assert(wrong == nil and fresh and session.pending == sync)
local command, accepted = session:receive(profile, {requestId = sync.requestId, status = "OK", revision = 0})
assert(command == sync and accepted and session.profile == profile and session.revision == 0 and not session.needsSync)

local care = assert(session:begin("care", 1))
assert(care.protocolVersion == 2 and care.generation == 1 and care.expectedRevision == 0)
assert(session:begin("care", 1) == nil)
local rejected, rejectedFresh = session:receive(profile, {requestId = care.requestId, status = "REJECTED", reasonCode = "NOT_ELIGIBLE", revision = 0})
assert(rejected == care and rejectedFresh and not session.pending and session.profile == profile)

local choose = {cat = {phase = "choose", generation = 1, boomId = "boom-1", boomOptions = {
    {optionId = "option-1"}, {optionId = "option-2"},
}}, preferences = {reducedMotion = false}}
session.profile, session.revision = choose, 4
local pick, pickFresh = session:begin("pick", {boomId = "boom-1", optionId = "option-1"})
assert(pick and pick.generation == 1 and pick.expectedRevision == 4 and pick.input.optionId == "option-1")
assert(session:begin("tutorial", "skip") == nil)
assert(session:receive(choose, {requestId = pick.requestId, status = "OK", revision = 5}) and session.revision == 5)
assert(session.profile == choose)

local timed = assert(session:begin("preferences", {reducedMotion = true}))
assert(session:timeout(timed.requestId) and session.needsSync and not session.pending)
assert(session:begin("preferences", {reducedMotion = true}) == nil)
local syncAgain = assert(session:begin("sync"))
assert(session:receive(choose, {requestId = syncAgain.requestId, status = "OK", revision = 6}))
assert(not session.needsSync and session.revision == 6)

local action, input = View.careIntent(profile.cat, 1)
assert(action == "care" and input == 1)
local unavailable, reason = View.careIntent({phase = "care", needs = {90, 20, 20, 20}}, 1)
assert(unavailable == nil and type(reason) == "string")
print("PASS: client intent correlation, v2 revisions, stale replies, timeout reconciliation and care parity")
