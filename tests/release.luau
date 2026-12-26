local ReleaseManifest = require("../src/shared/ReleaseManifest")

local function evidence(status)
    local result = {}
    for _, gate in ReleaseManifest.requiredGates do
        result[gate.id] = {
            status = status,
            source = if status == "PASS" then "fake-evidence" else "unavailable",
            external = gate.external,
        }
    end
    return result
end

local function validFixture()
    local manifest = ReleaseManifest.new({
        releaseId = "dev-fixture",
        buildSha = string.rep("a", 40),
        buildDigest = string.rep("b", 64),
        testEvidence = evidence("PASS"),
        ownerAuthorized = true,
    })
    return manifest
end

-- The default is safe: unavailable external evidence blocks, never passes.
local defaults = ReleaseManifest.new()
assert(ReleaseManifest.validate(defaults))
assert(ReleaseManifest.status(defaults) == "BLOCKED")
assert(not ReleaseManifest.isPublishable(defaults))
local defaultResult = ReleaseManifest.evaluate(defaults)
assert(#defaultResult.blocked >= 1)

-- A complete, explicitly authorized fake fixture can become GO.
local complete = validFixture()
local ok, reason = ReleaseManifest.validate(complete)
assert(ok, reason)
local completeResult = ReleaseManifest.evaluate(complete)
assert(completeResult.status == "GO")
assert(ReleaseManifest.isPublishable(complete))

-- A failed P0-style gate is distinct from unavailable evidence.
local failed = validFixture()
failed.testEvidence["MB-012-AC1"].status = "FAIL"
local failedResult = ReleaseManifest.evaluate(failed)
assert(failedResult.status == "NO-GO")
assert(#failedResult.failed >= 1)

-- New external capabilities cannot be enabled without homologation.
local unsafe = validFixture()
unsafe.flags.visits = true
unsafe.homologatedFlags.visits = false
local unsafeResult = ReleaseManifest.evaluate(unsafe)
assert(unsafeResult.status == "NO-GO")
assert(table.find(unsafeResult.failed, "FLAG:visits") ~= nil)

-- Input is copied; evaluating a manifest never mutates caller-owned state.
local source = validFixture()
local copy = ReleaseManifest.new(source)
copy.testEvidence["MB-012-AC1"].status = "FAIL"
assert(source.testEvidence["MB-012-AC1"].status == "PASS")
assert(ReleaseManifest.status(source) == "GO")

-- Schema/rollback violations fail closed rather than looking blocked/publishable.
local invalid = validFixture()
invalid.schemaVersion = ReleaseManifest.version + 1
local invalidResult = ReleaseManifest.evaluate(invalid)
assert(invalidResult.status == "NO-GO")
assert(not invalidResult.valid)
local incompatible = validFixture()
incompatible.rollbackCompatibility.preservesOwnership = false
assert(ReleaseManifest.status(incompatible) == "NO-GO")

print("PASS: release manifest validation, blocked external evidence, fail-closed flags and rollback gates")
return true
