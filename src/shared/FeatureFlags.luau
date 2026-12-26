local FeatureFlags = {
    interactiveCare = true,
    personalities = true,
    stagedBoom = true,
    ftueV2 = true,
    skillsV2 = true,
    lineage = true,
    homeDecor = true,
    visits = false,
    premiumCosmetics = false,
    cozyAssets = false,
}

-- Keep callers from sharing a mutable defaults table when they need an override.
function FeatureFlags.copy()
    local result = {}
    for key, enabled in FeatureFlags do
        if type(enabled) == "boolean" then
            result[key] = enabled
        end
    end
    return result
end

function FeatureFlags.isEnabled(flags, name)
    local source = if type(flags) == "table" then flags else FeatureFlags
    return source[name] == true
end

FeatureFlags.defaults = FeatureFlags.copy()

return FeatureFlags
