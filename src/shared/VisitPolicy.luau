local shared = if script then script.Parent else nil
local Growth = require(if shared then shared.GrowthConfig else "./GrowthConfig")
local Inventory = require(if shared then shared.Inventory else "./Inventory")
local Personality = require(if shared then shared.PersonalityCatalog else "./PersonalityCatalog")

local Visit = {}
Visit.publishedProjectionVersion = 1
Visit.reactions = table.freeze({wave = true, heart = true, cheer = true})

local function visibleTrait(value)
    return if type(value) == "number" and value % 1 == 0 and value >= 1 and value <= 3 then value else nil
end

function Visit.canVisit(owner, visitor, permission, flags)
    if not flags or flags.visits ~= true then return false, "UNAVAILABLE" end
    if type(owner) ~= "number" or type(visitor) ~= "number" or owner == visitor or permission ~= "friends" then
        return false, "NOT_AUTHORIZED"
    end
    return true
end

function Visit.generation(profile)
    local cat = if type(profile) == "table" then profile.cat else nil
    if type(cat) ~= "table" then return nil end
    local generation = cat.generation
    return if type(generation) == "number" and generation % 1 == 0 and generation >= 1 and generation <= 1000000
        then generation else nil
end

-- Only call for a currently authorized visitor. The current naming workflow
-- filters names for the owner, not for other players, so no name is published.
function Visit.projection(profile, allowBoomEffects)
    local generation = Visit.generation(profile)
    if not generation then return nil end
    local cat = profile.cat
    local sourceTraits = cat.traits
    local coat = visibleTrait(cat.coat) or 1
    local traits = {coat = coat}
    if type(sourceTraits) == "table" then
        traits.eyes = visibleTrait(sourceTraits.eyes)
        traits.tail = visibleTrait(sourceTraits.tail)
    end
    local inventory = profile.inventory
    local layout = {}
    if type(inventory) == "table" and type(inventory.layout) == "table" and type(inventory.owned) == "table" then
        for _, slot in Inventory.slots do
            local itemId = inventory.layout[slot]
            local item = if type(itemId) == "string" then Inventory.catalog[itemId] else nil
            if item and item.allowedSlots[slot] and inventory.owned[itemId] == true then layout[slot] = itemId end
        end
    end
    local stage = Growth.stage(cat.xp)
    return {
        projectionVersion = Visit.publishedProjectionVersion,
        generation = generation,
        catAppearance = {coat = coat, personalityId = Personality.normalize(cat.personalityId), traits = traits},
        generationSummary = {generation = generation, stage = stage},
        layout = layout,
        capabilities = {"view", "predefined_reaction"},
        allowBoomEffects = allowBoomEffects == true,
    }
end

return Visit
