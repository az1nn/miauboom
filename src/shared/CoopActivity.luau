-- Server-authoritative cooperative activity contract. It has no Roblox dependencies.
local CoopActivity = {}
CoopActivity.__index = CoopActivity
CoopActivity.version = 1
CoopActivity.defaultTtl = 300
CoopActivity.defaultMaxXp = 120
CoopActivity.ownerGrowthCapRatio = 0.95
CoopActivity.maxParticipants = 2

local function validId(value, maximum)
    return (type(value) == "string" and #value > 0 and #value <= (maximum or 80))
        or (type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge and value % 1 == 0 and value >= 1)
end

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function now(activity, supplied)
    local value = if supplied ~= nil then supplied else activity.clock and activity.clock()
    return if finite(value) then value else 0
end

local function profileCat(profile)
    return type(profile) == "table" and type(profile.cat) == "table" and profile.cat or nil
end

local function matchRole(activity, actorId)
    if actorId == activity.participants.owner then return "owner" end
    if actorId == activity.participants.helper then return "helper" end
    return nil
end

function CoopActivity.new(activityId, ownerId, helperId, options)
    if type(activityId) == "table" then
        local input = activityId
        options = input
        activityId = input.activityId
        ownerId = input.ownerId or (input.participants and input.participants.owner)
        helperId = input.helperId or (input.participants and input.participants.helper)
    end
    if type(options) == "number" then options = {expiresAt = options} end
    options = if type(options) == "table" then options else {}
    if not validId(activityId, 96) or not validId(ownerId) or not validId(helperId) or ownerId == helperId then return nil, "INVALID_INPUT" end
    local startedAt = if finite(options.startedAt) then options.startedAt else 0
    local ttl = if finite(options.ttl) then math.max(1, math.min(3600, math.floor(options.ttl))) else CoopActivity.defaultTtl
    local expiresAt = if finite(options.expiresAt) then options.expiresAt else startedAt + ttl
    if expiresAt <= startedAt then return nil, "INVALID_INPUT" end
    local activity = setmetatable({
        version = CoopActivity.version,
        activityId = activityId,
        participants = {owner = ownerId, helper = helperId},
        state = "active",
        rewardCap = {ownerGrowth = 1, helperCoins = 1},
        rewards = {ownerGrowth = 0, helperCoins = 0},
        processed = {},
        expiresAt = expiresAt,
        startedAt = startedAt,
        maxXp = if finite(options.maxXp) and options.maxXp >= 1 then math.floor(options.maxXp) else CoopActivity.defaultMaxXp,
        boomCompleted = false,
        clock = options.clock,
    }, CoopActivity)
    return activity
end

function CoopActivity:_expire(at)
    if self.state == "active" and now(self, at) >= self.expiresAt then
        self.state = "expired"
        return true
    end
    return false
end

function CoopActivity:isActive(at)
    self:_expire(at)
    return self.state == "active"
end

function CoopActivity:isOwner(actorId)
    return actorId == self.participants.owner
end

function CoopActivity:_recordAction(actorId, actionId)
    if not validId(actionId, 96) then return false, "INVALID_INPUT" end
    local previous = self.processed[actionId]
    if previous ~= nil then
        if previous == actorId then return true, "REPLAY" end
        return false, "CONFLICT"
    end
    self.processed[actionId] = actorId
    return true
end

local function capXp(activity)
    return math.floor(activity.maxXp * CoopActivity.ownerGrowthCapRatio)
end

-- Completes one validated activity action. The action ID is idempotent and
-- rewards are bounded per participant, not per client request.
function CoopActivity:record(actorId, actionId, ownerProfile, helperProfile, at)
    if not self:isActive(at) then return false, if self.state == "expired" then "UNAVAILABLE" else "CONFLICT" end
    local role = matchRole(self, actorId)
    if not role then return false, "NOT_AUTHORIZED" end
    if role == "helper" and type(helperProfile) ~= "table" then return false, "INVALID_INPUT" end
    if role == "owner" and (type(ownerProfile) ~= "table" or not profileCat(ownerProfile)) then return false, "INVALID_INPUT" end
    local accepted, status = self:_recordAction(actorId, actionId)
    if not accepted then return false, status end
    if status == "REPLAY" then return true, {replayed = true, ownerGrowth = 0, helperCoins = 0} end

    if role == "helper" then
        if self.rewards.helperCoins < self.rewardCap.helperCoins then
            helperProfile.coins = if finite(helperProfile.coins) and helperProfile.coins >= 0 then helperProfile.coins else 0
            helperProfile.coins += 1
            self.rewards.helperCoins += 1
            return true, {helperCoins = 1, ownerGrowth = 0}
        end
        return true, {helperCoins = 0, ownerGrowth = 0, capped = true}
    end

    if type(ownerProfile) ~= "table" then return false, "INVALID_INPUT" end
    local cat = profileCat(ownerProfile)
    if not cat then return false, "INVALID_INPUT" end
    local currentXp = if finite(cat.xp) and cat.xp >= 0 then cat.xp else 0
    local target = math.min(capXp(self), self.maxXp)
    if self.rewards.ownerGrowth < self.rewardCap.ownerGrowth and currentXp < target then
        cat.xp = math.min(target, currentXp + 1)
        self.rewards.ownerGrowth += 1
        return true, {helperCoins = 0, ownerGrowth = cat.xp - currentXp}
    end
    return true, {helperCoins = 0, ownerGrowth = 0, capped = true}
end

CoopActivity.complete = CoopActivity.record
CoopActivity.grant = CoopActivity.record
CoopActivity.care = CoopActivity.record

-- Only the owner can finish the shared BOOM. This marks the activity, but does
-- not mutate a visitor profile or grant a second progression reward.
function CoopActivity:completeBoom(actorId, actionId, ownerProfile, at)
    if not self:isActive(at) then return false, if self.state == "expired" then "UNAVAILABLE" else "CONFLICT" end
    if not self:isOwner(actorId) then return false, "NOT_AUTHORIZED" end
    if type(ownerProfile) ~= "table" or not profileCat(ownerProfile) then return false, "INVALID_INPUT" end
    local accepted, status = self:_recordAction(actorId, actionId)
    if not accepted then return false, status end
    if status == "REPLAY" then return true, "REPLAY" end
    self.boomCompleted = true
    self.state = "completed"
    self.completedAt = now(self, at)
    return true, {ownerOnly = true, boomCompleted = true}
end

CoopActivity.closeBoom = CoopActivity.completeBoom

function CoopActivity:snapshot()
    return {
        version = self.version,
        activityId = self.activityId,
        participants = {owner = self.participants.owner, helper = self.participants.helper},
        state = self.state,
        rewardCap = {ownerGrowth = self.rewardCap.ownerGrowth, helperCoins = self.rewardCap.helperCoins},
        rewards = {ownerGrowth = self.rewards.ownerGrowth, helperCoins = self.rewards.helperCoins},
        expiresAt = self.expiresAt,
        boomCompleted = self.boomCompleted,
    }
end

function CoopActivity.validate(activity)
    return type(activity) == "table"
        and validId(activity.activityId, 96)
        and type(activity.participants) == "table"
        and validId(activity.participants.owner)
        and validId(activity.participants.helper)
        and activity.participants.owner ~= activity.participants.helper
        and finite(activity.expiresAt)
end

return CoopActivity
