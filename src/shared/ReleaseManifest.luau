-- Pure release gate model. It never performs publication or mutates profile data.
local FeatureFlags = require("./FeatureFlags")

local ReleaseManifest = {}
ReleaseManifest.version = 1
ReleaseManifest.statuses = {PASS = true, FAIL = true, BLOCKED = true, ["N/A"] = true}
ReleaseManifest.outcomes = {GO = true, ["NO-GO"] = true, BLOCKED = true}

-- A gate may be PASS only when its evidence source is available. The default
-- evidence is intentionally BLOCKED; local checks must not invent Studio,
-- Roblox, device, moderation, or owner-approval results.
ReleaseManifest.requiredGates = {
    {id = "MB-012-AC1", external = false},
    {id = "MB-012-AC2", external = true},
    {id = "MB-012-AC3", external = true},
    {id = "MB-012-AC4", external = true},
    {id = "MB-012-AC5", external = true},
    {id = "MB-012-AC6", external = true},
    {id = "MB-012-AC7", external = true},
    {id = "MB-012-AC8", external = true},
}
ReleaseManifest.requiredSpecs = {
    "MB-001", "MB-002", "MB-003", "MB-004", "MB-005", "MB-006",
    "MB-007", "MB-008", "MB-009", "MB-010", "MB-011", "MB-012", "MB-013",
}

local function clone(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for key, child in value do
        result[clone(key, seen)] = clone(child, seen)
    end
    return result
end

local function integer(value, minimum)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
        and value % 1 == 0
        and value >= (minimum or 0)
end

local function nonEmptyString(value, maximum)
    return type(value) == "string" and #value > 0 and #value <= (maximum or 256)
end


local function evidenceMap(evidence)
    local result = {}
    if type(evidence) ~= "table" then return result end
    for key, item in evidence do
        if type(key) == "string" and type(item) == "table" then
            result[key] = item
        elseif type(item) == "table" and type(item.id) == "string" then
            result[item.id] = item
        end
    end
    return result
end

function ReleaseManifest.defaults()
    return {
        schemaVersion = ReleaseManifest.version,
        releaseId = "local",
        buildSha = "local",
        buildDigest = "local",
        specVersions = {
            ["MB-001"] = "1", ["MB-002"] = "1", ["MB-003"] = "1",
            ["MB-004"] = "1", ["MB-005"] = "1", ["MB-006"] = "1",
            ["MB-007"] = "1", ["MB-008"] = "1", ["MB-009"] = "1",
            ["MB-010"] = "1", ["MB-011"] = "1", ["MB-012"] = "1",
            ["MB-013"] = "1",
        },
        schemaReadWriteVersions = {read = 1, write = 2},
        flags = FeatureFlags.copy(),
        homologatedFlags = {
            interactiveCare = true,
            personalities = true,
            stagedBoom = true,
            ftueV2 = true,
            skillsV2 = true,
            lineage = true,
            homeDecor = true,
            visits = false,
            premiumCosmetics = false,
            cozyAssets = false,
        },
        catalogVersions = {},
        testEvidence = {},
        rollbackCompatibility = {
            forwardOnly = true,
            preservesOwnership = true,
            preservesSchema = true,
        },
        ownerAuthorized = false,
    }
end

function ReleaseManifest.new(input)
    local result = ReleaseManifest.defaults()
    if type(input) == "table" then
        for key, value in input do
            result[key] = clone(value)
        end
    end
    return result
end

function ReleaseManifest.validate(manifest)
    if type(manifest) ~= "table" then return false, "INVALID_MANIFEST" end
    if not integer(manifest.schemaVersion, 1) or manifest.schemaVersion ~= ReleaseManifest.version then
        return false, "UNKNOWN_MANIFEST_VERSION"
    end
    if not nonEmptyString(manifest.releaseId, 128) then return false, "INVALID_RELEASE_ID" end
    if not nonEmptyString(manifest.buildSha, 128) and not nonEmptyString(manifest.buildDigest, 256) then
        return false, "MISSING_BUILD_ID"
    end
    if manifest.buildDigest ~= nil and not nonEmptyString(manifest.buildDigest, 256) then
        return false, "INVALID_BUILD_DIGEST"
    end
    if type(manifest.specVersions) ~= "table" then
        return false, "MISSING_SPEC_VERSION"
    end
    for _, spec in ReleaseManifest.requiredSpecs do
        if not nonEmptyString(manifest.specVersions[spec], 32) then
            return false, "MISSING_SPEC_VERSION:" .. spec
        end
    end
    if type(manifest.schemaReadWriteVersions) ~= "table"
        or not integer(manifest.schemaReadWriteVersions.read, 0)
        or not integer(manifest.schemaReadWriteVersions.write, 0) then
        return false, "INVALID_SCHEMA_VERSIONS"
    end
    if type(manifest.flags) ~= "table" then return false, "MISSING_FLAGS" end
    for _, enabled in manifest.flags do
        if type(enabled) ~= "boolean" then return false, "INVALID_FLAG" end
    end
    if type(manifest.testEvidence) ~= "table" then return false, "MISSING_EVIDENCE" end
    local evidence = evidenceMap(manifest.testEvidence)
    for _, gate in ReleaseManifest.requiredGates do
        local item = evidence[gate.id]
        if item ~= nil then
            if type(item.status) ~= "string" or not ReleaseManifest.statuses[item.status] then
                return false, "INVALID_EVIDENCE_STATUS:" .. gate.id
            end
            if item.external ~= nil and type(item.external) ~= "boolean" then
                return false, "INVALID_EVIDENCE_SOURCE:" .. gate.id
            end
            if item.status == "PASS" and not nonEmptyString(item.source, 256) then
                return false, "PASS_WITHOUT_SOURCE:" .. gate.id
            end
        end
    end
    local rollback = manifest.rollbackCompatibility
    if type(rollback) ~= "table" then return false, "MISSING_ROLLBACK" end
    for _, key in {"forwardOnly", "preservesOwnership", "preservesSchema"} do
        if type(rollback[key]) ~= "boolean" then return false, "INVALID_ROLLBACK:" .. key end
    end
    if manifest.ownerAuthorized ~= nil and type(manifest.ownerAuthorized) ~= "boolean" then
        return false, "INVALID_AUTHORIZATION"
    end
    return true
end

function ReleaseManifest.evaluate(manifest)
    local valid, reason = ReleaseManifest.validate(manifest)
    if not valid then
        return {status = "NO-GO", valid = false, failed = {reason}, blocked = {}, reasons = {reason}}
    end

    local evidence = evidenceMap(manifest.testEvidence)
    local failed = {}
    local blocked = {}
    local reasons = {}
    for _, gate in ReleaseManifest.requiredGates do
        local item = evidence[gate.id]
        local status = if item then item.status else "BLOCKED"
        if status == "FAIL" then
            table.insert(failed, gate.id)
            table.insert(reasons, gate.id .. ": FAIL")
        elseif status ~= "PASS" then
            table.insert(blocked, gate.id)
            table.insert(reasons, gate.id .. ": " .. (status or "BLOCKED"))
        end
    end

    local homologated = if type(manifest.homologatedFlags) == "table" then manifest.homologatedFlags else {}
    for name, enabled in manifest.flags do
        if enabled and homologated[name] ~= true then
            table.insert(failed, "FLAG:" .. name)
            table.insert(reasons, "FLAG:" .. name .. ": not homologated")
        end
    end
    local rollback = manifest.rollbackCompatibility
    for _, key in {"forwardOnly", "preservesOwnership", "preservesSchema"} do
        if rollback[key] ~= true then
            table.insert(failed, "ROLLBACK:" .. key)
            table.insert(reasons, "ROLLBACK:" .. key .. ": unsafe")
        end
    end
    if manifest.ownerAuthorized ~= true then
        table.insert(blocked, "OWNER_AUTHORIZATION")
        table.insert(reasons, "OWNER_AUTHORIZATION: unavailable")
    end

    local status = "GO"
    if #failed > 0 then
        status = "NO-GO"
    elseif #blocked > 0 then
        status = "BLOCKED"
    end
    return {status = status, valid = true, failed = failed, blocked = blocked, reasons = reasons}
end

function ReleaseManifest.status(manifest)
    return ReleaseManifest.evaluate(manifest).status
end

function ReleaseManifest.isPublishable(manifest)
    return ReleaseManifest.status(manifest) == "GO"
end

ReleaseManifest.copy = clone
return ReleaseManifest
