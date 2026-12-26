local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Cozy = require(if shared then shared:WaitForChild("CozyCatalog") else "../shared/CozyCatalog")
local room = Cozy.assetManifest[Cozy.sheets.quarto]
local roomAspect = room.width / room.height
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

function Care.layout(availableWidth, availableHeight)
    local roomWidth = math.max(0, math.min(availableWidth, availableHeight * roomAspect))
    -- Prefer 44 px or an image-sized target, limited by the spacing in both hotspot maps.
    local targetSize = math.floor(math.min(roomWidth * 0.155, math.max(44, roomWidth * 0.11)))
    return roomWidth, roomWidth / roomAspect, targetSize
end

return Care
