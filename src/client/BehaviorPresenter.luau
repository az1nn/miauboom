local Personality = require(script.Parent.Parent.Shared.PersonalityCatalog)

local Presenter = {}

function Presenter.idle(personalityId, seed, tick)
    local entry = Personality.get(personalityId)
    local choices = entry.idle
    local index = ((tonumber(seed) or 0) + (tonumber(tick) or 0)) % #choices + 1
    return choices[index], entry.preference
end

function Presenter.cancel(state)
    if state then
        state.animation = nil
        state.interaction = nil
    end
    return state
end

function Presenter.begin(state, animation)
    Presenter.cancel(state)
    state.animation = animation
    return state
end

return Presenter
