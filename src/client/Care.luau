local Care = {}

function Care.status(c, i)
    if i > 4 then
        local dirty = (i == 5 and c.pee) or (i == 6 and c.poop)
        return dirty, if dirty then "Limpar" else "Limpo"
    end
    if c.needs[i] > 75 then
        return false, "Tudo bem!"
    end
    if i == 1 and c.poop then return false, "Limpe o cocô" end
    if i == 2 and c.pee then return false, "Limpe o xixi" end
    if i == 3 and c.needs[4] < 20 then return false, "Hora de dormir" end
    return true, ""
end

function Care.layout(x, y)
    local wide = x > y * 1.14
    local scale = math.min(x / (if wide then 728 else 360), y / (if wide then 320 else 620))
    local width, height = x / scale, y / scale
    local sceneWidth = if wide then width - 368 else width
    local sceneHeight = if wide then height else height - 320
    return scale, width, height, sceneWidth, sceneHeight, wide
end

return Care
