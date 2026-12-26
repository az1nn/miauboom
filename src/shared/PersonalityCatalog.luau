local Catalog = {}

Catalog.version = 2
Catalog.defaultId = "neutral"
Catalog.ids = {"playful", "sleepy", "curious", "affectionate", "mischievous"}

-- Effects are presentation-only.  They have no economy, XP, or eligibility meaning.
local function entry(id, localizationKey, preferredActions, idleStates, reactions)
    return {
        id = id,
        localizationKey = localizationKey,
        preferredActions = preferredActions,
        idleStates = idleStates,
        reactions = reactions,
        effectIds = {},
        effectCap = 1,
        -- Legacy names retained for existing presenters/readers.
        preference = preferredActions[1],
        idle = idleStates,
        effects = {careBonus = 0, idleWeight = 1},
    }
end

Catalog.entries = {
    neutral = entry("neutral", "personality.neutral", {"care"}, {"blink", "look"}, {"calm", "content"}),
    playful = entry("playful", "personality.playful", {"play", "toy"}, {"bounce", "ball"}, {"excited", "inviting"}),
    sleepy = entry("sleepy", "personality.sleepy", {"rest", "nap"}, {"yawn", "nap"}, {"drowsy", "cozy"}),
    curious = entry("curious", "personality.curious", {"explore", "toy"}, {"sniff", "look"}, {"interested", "surprised"}),
    affectionate = entry("affectionate", "personality.affectionate", {"affection", "care"}, {"nuzzle", "heart"}, {"loving", "grateful"}),
    mischievous = entry("mischievous", "personality.mischievous", {"play", "explore"}, {"tip", "hide"}, {"sly", "playful"}),
}

function Catalog.get(id)
    return Catalog.entries[id] or Catalog.entries[Catalog.defaultId]
end

function Catalog.isValid(id)
    return type(id) == "string" and Catalog.entries[id] ~= nil
end

function Catalog.normalize(id)
    return if Catalog.isValid(id) then id else Catalog.defaultId
end

return Catalog
