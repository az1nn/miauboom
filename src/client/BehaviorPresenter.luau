local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Personality = require(if shared then shared:WaitForChild("PersonalityCatalog") else "../shared/PersonalityCatalog")

local Presenter = {}

local function number(value)
    return if type(value) == "number" and value == value then value else 0
end

-- Small integer hash avoids depending on Roblox instances or mutable profile state.
local function hash(seed, tick)
    if type(seed) == "string" then
        local value = 17
        for i = 1, #seed do value = (value * 31 + string.byte(seed, i)) % 2147483647 end
        seed = value
    end
    local value = math.floor(number(seed)) * 1103515245 + math.floor(number(tick)) * 12345
    return math.abs(value % 2147483647)
end

function Presenter.idle(personalityId, seed, tick)
    local entry = Personality.get(personalityId)
    local choices = entry.idleStates
    local index = hash(seed, tick) % #choices + 1
    return choices[index], entry.preference
end

function Presenter.begin(state, animation, generation)
    local current = if type(state) == "table" then state else {}
    Presenter.cancel(current)
    current.animation = animation
    current.generation = generation
    current.active = true
    return current
end

function Presenter.play(behaviorId, context)
    local state = if type(context) == "table" then context else {}
    local generation = state.generation
    return Presenter.begin(state, behaviorId, generation)
end

function Presenter.cancel(state, generation)
    if type(state) ~= "table" then
        return state
    end
    if generation ~= nil and state.generation ~= generation then
        return state
    end
    state.animation = nil
    state.interaction = nil
    state.active = false
    return state
end

function Presenter.fallback(personalityId)
    local normalized = Personality.normalize(personalityId)
    return Personality.get(normalized), normalized
end

Presenter.reactionDuration = 1.45
Presenter.idleInterval = 4
local careAnimation = {"eat", "drink", "play", "sleep", "clean", "clean"}

function Presenter.reaction(action, index)
    if action == "affection" then return "pet" end
    if action == "care" then return careAnimation[index] end
    return nil
end

-- Local pose only. Idle never initiates a command; each pose can be replaced in
-- the same frame by a confirmed reaction or suppressed by reduced motion.
function Presenter.frame(animation, elapsed, duration, reduced, scale)
    local t = math.clamp(elapsed / duration, 0, 1)
    local p = if reduced then 0 else math.sin(math.pi * t) ^ 2
    local x, y, z, pitch, yaw, roll, prop, heart = 0, 0, 0, 0, 0, 0, 0, false
    local sprite
    if animation == "eat" or animation == "drink" then
        x = (if animation == "eat" then 1 else -1) * p * (4 - scale)
        z, pitch = p * 1.1, p * (0.24 + 0.12 * math.sin(t * 31))
    elseif animation == "play" or animation == "bounce" then
        x, y = -p * 1.15, p * math.abs(math.sin(t * 9)) * 0.95
        prop, sprite = if animation == "play" then p else 0, "jump"
    elseif animation == "sleep" or animation == "nap" then
        x, z, roll, sprite = p * (3.9 - scale), -p * 1.15, -p * 0.8, "sleep"
    elseif animation == "yawn" then
        pitch, roll = -p * 0.23, p * 0.09
    elseif animation == "ball" then
        yaw, prop = -p * 0.6, p * 0.7
    elseif animation == "sniff" then
        z, pitch = p * 0.7, p * (0.21 + math.sin(t * 37) * 0.12)
    elseif animation == "look" then
        yaw = p * math.sin(t * 9) * 0.65
    elseif animation == "nuzzle" or animation == "pet" then
        roll, sprite = p * 0.24, "happy"
        heart = animation == "pet"
    elseif animation == "heart" then
        heart, sprite = p > 0.12, "happy"
    elseif animation == "tip" then
        yaw, prop = -p * 0.32, -p
    elseif animation == "hide" then
        x, yaw = -p * 1.1, p * 0.82
    elseif animation == "clean" then
        roll, sprite = p * math.sin(t * 19) * 0.11, "happy"
    elseif animation == "blink" then
        pitch = p * 0.08
    end
    return x, y, z, pitch, yaw, roll, prop, heart, sprite
end

return Presenter
