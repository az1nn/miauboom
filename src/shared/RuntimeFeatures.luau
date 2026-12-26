local RuntimeFeatures = {}

-- Production defaults remain governed by FeatureFlags. Studio only gets a local,
-- safe rehearsal of social/Cozy paths; native permission and asset loading still
-- fail closed, and this never changes the release source flags.
function RuntimeFeatures.resolve(flags, studio)
    local result = {}
    local source = if type(flags) == "table" then flags else {}
    for key, enabled in source do
        if type(enabled) == "boolean" then result[key] = enabled end
    end
    if studio == true then
        result.visits = true
        result.cozyAssets = true
    end
    return result
end

return RuntimeFeatures
