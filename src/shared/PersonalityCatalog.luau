local Catalog = {}

Catalog.version = 1
Catalog.defaultId = "neutral"
Catalog.ids = {"playful", "sleepy", "curious", "affectionate", "mischievous"}
Catalog.entries = {
    neutral = {
        id = "neutral", name = "Tranquilo", preference = "Cuidados equilibrados",
        idle = {"blink", "look"}, effects = {careBonus = 0, idleWeight = 1},
    },
    playful = {
        id = "playful", name = "Brincalhão", preference = "Brincar",
        idle = {"bounce", "ball"}, effects = {careBonus = 0, idleWeight = 2},
    },
    sleepy = {
        id = "sleepy", name = "Dorminhoco", preference = "Dormir",
        idle = {"yawn", "nap"}, effects = {careBonus = 0, idleWeight = 2},
    },
    curious = {
        id = "curious", name = "Curioso", preference = "Explorar objetos",
        idle = {"sniff", "look"}, effects = {careBonus = 0, idleWeight = 2},
    },
    affectionate = {
        id = "affectionate", name = "Carinhoso", preference = "Carinho",
        idle = {"wave", "heart"}, effects = {careBonus = 0, idleWeight = 2},
    },
    mischievous = {
        id = "mischievous", name = "Bagunceiro", preference = "Brincadeiras divertidas",
        idle = {"tip", "hide"}, effects = {careBonus = 0, idleWeight = 2},
    },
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
