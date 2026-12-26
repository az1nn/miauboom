-- FTUE presentation state. This module has no Roblox dependencies so it can be
-- reconciled from a server snapshot and tested without a client runtime.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local FTUE = require(if shared then shared:WaitForChild("FTUE") else "../shared/FTUE")

local TutorialController = {}
TutorialController.version = FTUE.version
TutorialController.defaultPreferences = {
    reducedMotion = false,
    soundEnabled = true,
}

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, child in value do
        result[key] = copy(child)
    end
    return result
end

local function validState(state)
    if type(state) ~= "table" or state.version ~= FTUE.version then
        return false
    end
    if type(state.step) ~= "string" or not table.find(FTUE.steps, state.step) then
        return false
    end
    if type(state.dismissed) ~= "boolean" or type(state.completed) ~= "table" then
        return false
    end
    return true
end

local function make(state)
    local snapshot = copy(state)
    snapshot.preferences = snapshot.preferences or copy(TutorialController.defaultPreferences)
    return setmetatable({ _state = snapshot }, { __index = TutorialController })
end

-- Returns nil, "UNKNOWN_VERSION" for a profile written by a newer client.
function TutorialController.new(persisted)
    if persisted == nil then
        return make(FTUE.new())
    end
    if type(persisted) ~= "table" or persisted.version ~= FTUE.version then
        return nil, "UNKNOWN_VERSION"
    end
    if not validState(persisted) then
        return nil, "INVALID_STATE"
    end
    return make(persisted)
end

-- Alias useful when a profile snapshot arrives after reconnecting.
TutorialController.fromState = TutorialController.new

function TutorialController:state()
    return copy(self._state)
end

function TutorialController:step()
    return self._state.step
end

function TutorialController:isDismissed()
    return self._state.dismissed
end

function TutorialController:preferences()
    return copy(self._state.preferences or TutorialController.defaultPreferences)
end

function TutorialController:setPreference(name, value, confirmed)
    if confirmed ~= true then
        return false, "UNCONFIRMED"
    end
    if (name ~= "reducedMotion" and name ~= "soundEnabled") or type(value) ~= "boolean" then
        return false, "INVALID_INPUT"
    end
    self._state.preferences = self._state.preferences or copy(TutorialController.defaultPreferences)
    self._state.preferences[name] = value
    return true, name
end

-- Only server-confirmed events advance the tutorial. A rejected or speculative
-- client event leaves the persisted state untouched.
function TutorialController:confirm(event, confirmed)
    if confirmed ~= true then
        return false, "UNCONFIRMED"
    end
    local before = self._state.step
    local ok, result = FTUE.advance(self._state, event)
    if not ok then
        return false, result
    end
    return true, result, before
end

function TutorialController:skip(confirmed)
    if confirmed ~= true then
        return false, "UNCONFIRMED"
    end
    FTUE.dismiss(self._state)
    return true, self._state.step
end

function TutorialController:reopen(confirmed)
    if confirmed ~= true then
        return false, "UNCONFIRMED"
    end
    return true, FTUE.reopen(self._state)
end

-- Reconcile an authoritative persisted snapshot. No local step is retained if
-- the snapshot is invalid or belongs to a different FTUE version.
function TutorialController:reconnect(persisted)
    if type(persisted) ~= "table" or persisted.version ~= FTUE.version then
        return false, "UNKNOWN_VERSION"
    end
    if not validState(persisted) then
        return false, "INVALID_STATE"
    end
    local restored = make(persisted)
    self._state = restored._state
    return true, self._state.step
end

return TutorialController
