local FTUE = {}

FTUE.version = 1
FTUE.steps = {"ready", "first_care", "growth", "boom", "choose", "explore"}
FTUE.flags = {enabled = true}

function FTUE.new()
    return {version = FTUE.version, step = "ready", dismissed = false, completed = {}}
end

function FTUE.advance(state, event)
    if type(state) ~= "table" or type(event) ~= "string" then return false, "INVALID_INPUT" end
    local nextStep = ({
        ready = {care = "first_care"},
        first_care = {growth = "growth", care = "growth"},
        growth = {boom = "boom"},
        boom = {choose = "choose"},
        choose = {pick = "explore"},
        explore = {},
    })[state.step]
    local target = nextStep and nextStep[event]
    if not target then return false, "NOT_ELIGIBLE" end
    state.completed[state.step] = true
    state.step = target
    return true, target
end

function FTUE.dismiss(state)
    state.dismissed = true
    return true
end

function FTUE.reopen(state)
    state.dismissed = false
    return state.step
end

return FTUE
