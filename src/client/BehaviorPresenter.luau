local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Personality = require(if shared then shared:WaitForChild("PersonalityCatalog") else "../shared/PersonalityCatalog")

local Presenter = {}

local function number(value)
    return if type(value) == "number" and value == value then value else 0
end

-- Small integer hash avoids depending on Roblox instances or mutable profile state.
local function hash(seed, tick)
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

return Presenter
