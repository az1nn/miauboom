local Visit = {}

Visit.version = 2
Visit.publishedProjectionVersion = 1
Visit.flags = {visits = false}
Visit.visibility = {private = true, friends = true, public = false}
Visit.capabilities = {"view", "predefined_reaction"}
Visit.allowBoomEffects = false
Visit.maxDisplayNameLength = 32
Visit.maxLayoutItems = 6
Visit.layoutSlots = {"bed", "toy", "feeding", "wall", "floor", "extra"}
Visit.allowedItems = {
    scratcher = true,
    golden_bell = true,
    cushion = true,
}
Visit.allowedPersonalities = {
    playful = true,
    sleepy = true,
    curious = true,
    affectionate = true,
    mischievous = true,
    neutral = true,
}
Visit.allowedStages = {kitten = true, young = true, adult = true, giant = true, boom = true}

local function finiteInteger(value, minimum, maximum)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
        and value % 1 == 0
        and value >= minimum
        and value <= maximum
end

local function safeText(value, maximum)
    if type(value) ~= "string" or #value == 0 or #value > maximum then return nil end
    for index = 1, #value do
        local byte = string.byte(value, index)
        if byte < 32 or byte == 127 then return nil end
    end
    return value
end

local function copyLayout(layout)
    if type(layout) ~= "table" then return {} end
    local result = {}
    local count = 0
    for _, slot in Visit.layoutSlots do
        local itemId = layout[slot]
        if itemId ~= nil and Visit.allowedItems[itemId] then
            result[slot] = itemId
            count += 1
            if count >= Visit.maxLayoutItems then break end
        end
    end
    return result
end

local function copyTraits(traits, fallbackCoat)
    if type(traits) ~= "table" then
        return if finiteInteger(fallbackCoat, 1, 3) then {coat = fallbackCoat} else {}
    end
    local result = {}
    for _, key in {"coat", "eyes", "tail"} do
        if finiteInteger(traits[key], 1, 3) then result[key] = traits[key] end
    end
    if result.coat == nil and finiteInteger(fallbackCoat, 1, 3) then result.coat = fallbackCoat end
    return result
end

function Visit.canVisit(owner, visitor, permission, flags)
    local source = if type(flags) == "table" then flags else Visit.flags
    if source.visits ~= true then return false, "UNAVAILABLE" end
    if type(owner) ~= "number" or type(visitor) ~= "number" or owner == visitor then return false, "NOT_AUTHORIZED" end
    if permission ~= "friends" and permission ~= "public" then return false, "NOT_AUTHORIZED" end
    if permission == "public" and Visit.visibility.public ~= true then return false, "NOT_AUTHORIZED" end
    if permission == "friends" and Visit.visibility.friends ~= true then return false, "NOT_AUTHORIZED" end
    return true
end

-- Sanitize an already-created projection too; never trust a client-provided copy.
function Visit.sanitize(projection)
    if type(projection) ~= "table" then return nil end
    local generation = projection.generation
    if not finiteInteger(generation, 1, 1000000000) then
        local summary = projection.generationSummary
        generation = if type(summary) == "table" then summary.generation else nil
    end
    if not finiteInteger(generation, 1, 1000000000) then return nil end
    local catAppearance = projection.catAppearance
    local coat = projection.coat
    local personalityId = projection.personalityId
    local traits = nil
    if type(catAppearance) == "table" then
        coat = catAppearance.coat
        personalityId = catAppearance.personalityId
        traits = catAppearance.traits
    end
    local stage = if type(projection.generationSummary) == "table" then projection.generationSummary.stage else projection.stage
    local result = {
        projectionVersion = Visit.publishedProjectionVersion,
        generation = generation,
        catAppearance = {
            coat = if finiteInteger(coat, 1, 3) then coat else 1,
            personalityId = if Visit.allowedPersonalities[personalityId] then personalityId else nil,
            traits = copyTraits(traits, coat),
        },
        generationSummary = {
            generation = generation,
            stage = if Visit.allowedStages[stage] then stage else nil,
        },
        layout = copyLayout(projection.layout),
        displayName = safeText(projection.displayName, Visit.maxDisplayNameLength),
        capabilities = table.clone(Visit.capabilities),
        allowBoomEffects = Visit.allowBoomEffects,
    }
    -- Keep the legacy flat fields for existing presenters, but only sanitized values.
    result.coat = result.catAppearance.coat
    result.personalityId = result.catAppearance.personalityId
    return result
end

function Visit.projection(profile)
    if type(profile) ~= "table" or type(profile.cat) ~= "table" then return nil end
    local cat = profile.cat
    local raw = {
        generation = cat.generation,
        stage = cat.stage,
        coat = cat.coat,
        personalityId = cat.personalityId,
        traits = cat.traits,
        layout = profile.inventory and profile.inventory.layout or nil,
        displayName = cat.filteredName,
    }
    return Visit.sanitize(raw)
end

function Visit.authorizeMutation(capability)
    return capability == "view" or capability == "predefined_reaction"
end

return Visit
