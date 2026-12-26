local Growth = require(if script then script.Parent.GrowthConfig else "./GrowthConfig")

local CoopActivity = {}
CoopActivity.ownerGrowthCap = math.floor(Growth.maxXp * 0.95)

local function finiteInRange(value, minimum, maximum)
    return type(value) == "number" and value >= minimum and value <= maximum
end

-- Called only after the server checks the active visit, its participant roles
-- and native permission. The existing +1 cap is one grant per role per active
-- cat generation, persisted with that cat rather than keyed by client input.
function CoopActivity.grant(ownerProfile, helperProfile, ownerGeneration, helperGeneration)
    local owner = ownerProfile.cat
    local helper = helperProfile.cat
    if ownerProfile == helperProfile or owner == helper then return false, "NOT_AUTHORIZED" end
    if owner.generation ~= ownerGeneration or helper.generation ~= helperGeneration then return false, "STALE_GENERATION" end
    if owner.phase ~= "care" or helper.phase ~= "care" then return false, "INVALID_PHASE" end
    if owner.communityCareReceived ~= nil and owner.communityCareReceived ~= false then return false, "NOT_ELIGIBLE" end
    if helper.communityCareGiven ~= nil and helper.communityCareGiven ~= false then return false, "NOT_ELIGIBLE" end
    if not finiteInRange(owner.xp, 0, Growth.maxXp) then return false, "UNAVAILABLE" end
    if owner.xp >= CoopActivity.ownerGrowthCap then return false, "NOT_ELIGIBLE" end
    if not finiteInRange(ownerProfile.coins, 0, 99999999) or not finiteInRange(helperProfile.coins, 0, 99999999) then
        return false, "NOT_ELIGIBLE"
    end

    local xp = math.min(owner.xp + 1, CoopActivity.ownerGrowthCap)
    local stage = Growth.stage(xp)
    if stage ~= Growth.stage(owner.xp) then
        local points = owner.points or 0
        if not finiteInRange(points, 0, 3) or points % 1 ~= 0 then return false, "UNAVAILABLE" end
        owner.points = math.min(3, points + 1)
    end
    owner.xp = xp
    owner.stage = stage
    ownerProfile.coins += 1
    helperProfile.coins += 1
    owner.communityCareReceived = true
    helper.communityCareGiven = true
    return true, {helperCoins = 1}
end

return CoopActivity
