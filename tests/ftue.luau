local Tutorial = require("../src/client/TutorialController")
local Localization = require("../src/shared/Localization")
local Rules = require("../src/shared/Rules")
local FTUE = require("../src/shared/FTUE")
local Save = require("../src/server/Save")

local function countCompleted(state)
    local count = 0
    for _ in state.completed do
        count += 1
    end
    return count
end

-- New profiles start at ready and can be skipped and reopened without losing
-- their current step.
local controller = assert(Tutorial.new())
assert(controller:step() == "ready")
assert(controller:skip(false) == false)
assert(controller:skip(true))
assert(controller:isDismissed())
assert(controller:reopen(true))
assert(not controller:isDismissed())
assert(controller:step() == "ready")
assert(controller:preferences().reducedMotion == false)
assert(controller:setPreference("reducedMotion", true, false) == false)
assert(controller:setPreference("reducedMotion", true, true))
assert(controller:preferences().reducedMotion == true)

-- A transition is only accepted after the authoritative event is confirmed.
assert(controller:confirm("care", false) == false)
assert(controller:step() == "ready")
local ok, step = controller:confirm("care", true)
assert(ok and step == "first_care")
assert(controller:step() == "first_care")
local saved = controller:state()

-- Reconnecting from a snapshot restores the persisted step and dismissed flag.
local resumed = assert(Tutorial.new(saved))
assert(resumed:step() == "first_care")
assert(resumed:reconnect(saved))
assert(resumed:step() == "first_care")
assert(resumed:confirm("growth", true))
assert(resumed:step() == "growth")

-- Invalid transitions and duplicate confirmations do not award another step.
local before = resumed:state()
local completedBefore = countCompleted(before)
assert(resumed:confirm("pick", true) == false)
assert(resumed:step() == "growth")
assert(resumed:confirm("boom", true))
local after = resumed:state()
assert(countCompleted(after) == completedBefore + 1)
assert(resumed:confirm("boom", true) == false)
assert(countCompleted(resumed:state()) == completedBefore + 1)

-- Newer persisted versions are blocked rather than silently reset.
local unknown = controller:state()
unknown.version = Tutorial.version + 1
local restored, reason = Tutorial.new(unknown)
assert(restored == nil and reason == "UNKNOWN_VERSION")
assert(controller:reconnect(unknown) == false)
assert(controller:step() == "first_care")

-- Canonical Portuguese text, English fallback, and unknown-key safety.
assert(Localization.get("ftue.ready", "pt-BR") == "Conheça seu gatinho")
assert(Localization.get("ftue.ready", "en-US") == "Meet your kitten")
assert(Localization.get("missing.key", "pt-BR") == "missing.key")

local profile = Rules.new()
assert(FTUE.dismiss(profile.ftue))
assert(not Rules.apply(profile, "care", 5) and profile.ftue.step == "ready")
assert(Rules.apply(profile, "care", 1) and profile.ftue.step == "first_care")
assert(Rules.apply(profile, "care", 6) and profile.ftue.step == "first_care")
assert(FTUE.reopen(profile.ftue) == "first_care")
profile.cat.xp = 29
assert(Rules.apply(profile, "care", 2) and profile.ftue.step == "growth")
profile.cat.xp = 119
assert(Rules.apply(profile, "care", 5) and profile.ftue.step == "choose")
assert(FTUE.dismiss(profile.ftue))
local reloaded = assert(Save.migrate(profile, Rules))
assert(reloaded.ftue.dismissed and FTUE.reopen(reloaded.ftue) == "choose")
local intent = {boomId = reloaded.cat.boomId, generation = 1, optionId = reloaded.cat.boomOptions[1].optionId}
local coins = reloaded.coins
assert(Rules.apply(reloaded, "pick", intent, "pick"))
assert(not Rules.apply(reloaded, "pick", intent, "pick"))
assert(reloaded.ftue.step == "explore" and reloaded.cat.generation == 2 and reloaded.coins == coins)

print("FTUE skip/reopen, reconnect, validation and localization OK")
return true
