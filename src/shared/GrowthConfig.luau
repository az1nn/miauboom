local Growth = {}

Growth.version = 1
Growth.maxXp = 120
Growth.thresholds = {
    {xp = 0, id = "kitten", label = "Filhote", scale = 1.24},
    {xp = 30, id = "young", label = "Jovem", scale = 1.59},
    {xp = 60, id = "adult", label = "Adulto", scale = 1.94},
    {xp = 90, id = "giant", label = "Gigante", scale = 2.30},
}
Growth.boomThreshold = Growth.maxXp

function Growth.stage(xp)
    local value = if type(xp) == "number" and xp == xp then xp else 0
    local current = Growth.thresholds[1]
    for _, stage in Growth.thresholds do
        if value >= stage.xp then
            current = stage
        else
            break
        end
    end
    return current.id, current.label, current.scale
end

function Growth.transitions(before, after)
    local result = {}
    local old = if type(before) == "number" then before else 0
    local new = if type(after) == "number" then after else old
    for _, stage in Growth.thresholds do
        if old < stage.xp and new >= stage.xp then
            table.insert(result, {id = stage.id, xp = stage.xp, kind = "stage"})
        end
    end
    if old < Growth.boomThreshold and new >= Growth.boomThreshold then
        table.insert(result, {id = "boom", xp = Growth.boomThreshold, kind = "boom"})
    end
    return result
end

function Growth.crossed(before, after)
    local result = {}
    for _, transition in ipairs(Growth.transitions(before, after)) do
        table.insert(result, transition.id)
    end
    return result
end

return Growth
