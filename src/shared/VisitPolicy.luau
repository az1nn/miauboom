local Visit = {}

Visit.version = 1
Visit.flags = {visits = false}
Visit.visibility = {private = true, friends = true, public = false}
Visit.capabilities = {"view", "predefined_reaction"}

function Visit.canVisit(owner, visitor, permission)
    if not Visit.flags.visits then return false, "UNAVAILABLE" end
    if type(owner) ~= "number" or type(visitor) ~= "number" or owner == visitor then return false, "NOT_AUTHORIZED" end
    if permission ~= "friends" and permission ~= "public" then return false, "NOT_AUTHORIZED" end
    return true
end

function Visit.projection(profile)
    if type(profile) ~= "table" or type(profile.cat) ~= "table" then return nil end
    local cat = profile.cat
    return {
        generation = cat.generation,
        coat = cat.coat,
        personalityId = cat.personalityId,
        layout = profile.inventory and profile.inventory.layout or nil,
        displayName = if type(cat.filteredName) == "string" then cat.filteredName else nil,
        capabilities = table.clone(Visit.capabilities),
    }
end

function Visit.authorizeMutation(capability)
    return capability == "view" or capability == "predefined_reaction"
end

return Visit
