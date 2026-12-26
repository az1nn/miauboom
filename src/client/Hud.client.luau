-- O fundo cobre inclusive as bordas reservadas pelo sistema. Só o HUD recebe toques.
local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local backdrop = Instance.new("ScreenGui")
backdrop.Name = "Casa"
backdrop.ResetOnSpawn = false
backdrop.ScreenInsets = Enum.ScreenInsets.None
backdrop.ClipToDeviceSafeArea = false
local paper = Instance.new("Frame")
paper.Size = UDim2.fromScale(1, 1)
paper.BorderSizePixel = 0
paper.BackgroundColor3 = Color3.new(1, 1, 1)
local wash = Instance.new("UIGradient", paper)
wash.Rotation = 65
wash.Color = ColorSequence.new(Color3.fromHex("744736"), Color3.fromHex("512F29"))
paper.Parent = backdrop
local loading = Instance.new("TextLabel")
loading.Size = UDim2.fromScale(1, 1)
loading.BackgroundTransparency = 1
loading.Font = Enum.Font.GothamBold
loading.TextSize = 22
loading.TextColor3 = Color3.fromHex("FFF6E5")
loading.Text = "Preparando a casinha..."
loading.Parent = paper
backdrop.Parent = playerGui
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
local Care = require(script.Parent:WaitForChild("Care"))
local storage = game:GetService("ReplicatedStorage")
local R = require(storage:WaitForChild("Shared"):WaitForChild("Rules"))
local CozyCatalog = require(storage:WaitForChild("Shared"):WaitForChild("CozyCatalog"))
local event = storage:WaitForChild("CatAction")
local gui = Instance.new("ScreenGui")
gui.Name = "MiauBoom"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui
local function color(s)
    return Color3.fromHex(s)
end
local dark = "512F29"
local milk = "FFF6E5"
local mint = "BFE4CE"
local gold = "FFE199"
local function box(kind, parent, x, y, w, h, bg, label, size)
    local o = Instance.new(kind)
    o.Size = UDim2.fromOffset(w, h)
    o.Position = UDim2.fromOffset(x, y)
    o.BorderSizePixel = 0
    if bg then
        o.BackgroundColor3 = color(bg)
        Instance.new("UICorner", o).CornerRadius = UDim.new(0, 12)
    else
        o.BackgroundTransparency = 1
    end
    if label then
        o.Text = label
        o.Font = Enum.Font.GothamBold
        o.TextSize = size or 15
        o.TextWrapped = true
        o.TextColor3 = color(if bg then dark else milk)
    end
    o.Parent = parent
    return o
end
local back = box("Frame", gui, 0, 0, 1, 1)
back.Size = UDim2.fromScale(1, 1)
local canvas = box("Frame", back, 0, 0, 360, 620)
canvas.AnchorPoint = Vector2.new(0.5, 0.5)
canvas.Position = UDim2.fromScale(0.5, 0.5)
local zoom = Instance.new("UIScale", canvas)
local scene = box("Frame", canvas, 0, 0, 360, 300)
local controls = box("Frame", canvas, 0, 300, 360, 320)
local title = box("TextLabel", scene, 6, 0, 215, 37, nil, "MIAU BOOM", 17)
local wallet = box("TextLabel", scene, 228, 3, 126, 31, gold, "0 moedas")
local view = box("ViewportFrame", scene, 6, 41, 348, 218, "C7E7FA")
loading:Destroy()
local room, petCat = require(script.Parent:WaitForChild("Room"))(view, R.goal)
local overlay = box("Frame", scene, 0, 0, 1, 1)
local function target(x, y, w, h, name)
    local b = box("TextButton", overlay, 0, 0, 1, 1, nil, "")
    b.Name = name
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Position = UDim2.fromScale(x, y)
    b.Size = UDim2.fromScale(w, h)
    return b
end
local kitty = target(0.5, 0.48, 0.34, 0.47, "Carinho")
local objects = {
    target(0.79, 0.81, 0.18, 0.26, "Comida"),
    target(0.21, 0.81, 0.18, 0.26, "Agua"),
    target(0.19, 0.55, 0.22, 0.26, "Bola"),
    target(0.81, 0.55, 0.22, 0.26, "Cama"),
    target(0.36, 0.84, 0.12, 0.24, "Xixi"),
    target(0.64, 0.84, 0.12, 0.24, "Coco"),
}
local track = box("Frame", scene, 6, 265, 348, 31, "472821")
local bar = box("Frame", track, 0, 0, 0, 31, "91452F")
local progress = box("TextLabel", track, 0, 0, 348, 31, nil, "")
local function layout()
    local v = back.AbsoluteSize
    if math.min(v.X, v.Y) <= 0 then return end
    local z, w, h, sw, sh, wide = Care.layout(v.X, v.Y)
    zoom.Scale = z
    canvas.Size = UDim2.fromOffset(w, h)
    scene.Size = UDim2.fromOffset(sw, sh)
    controls.Position = UDim2.fromOffset(if wide then sw + 8 else (w - 360)/2, if wide then (h - 320)/2 else sh)
    title.Position = UDim2.fromOffset(6, math.max(0, (sh - math.min((sw - 12)/1.60, sh - 82))/2 - 41))
    wallet.Position = UDim2.fromOffset(sw - 132, title.Position.Y.Offset + 3)
    title.Size = UDim2.fromOffset(sw - 144, 37)
    local vw = math.min(sw - 12, (sh - 82) * 1.60)
    local vh = vw / 1.60
    view.Size = UDim2.fromOffset(vw, vh)
    view.Position = UDim2.fromOffset((sw - vw)/2, (sh - vh)/2)
    overlay.Position, overlay.Size = view.Position, view.Size
    track.Position = UDim2.fromOffset((sw - vw)/2, (sh + vh)/2 + 6)
    track.Size = UDim2.fromOffset(vw, 31)
    progress.Size = UDim2.fromScale(1, 1)
end
back:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local info = box("TextLabel", controls, 5, 1, 350, 38, nil, "Conectando...", 14)
local page = box("Frame", controls, 0, 90, 360, 230)
local tabs = {}
local current = 1
local profile
local requestSequence = 0
local function act(a, i)
    if profile then
        requestSequence += 1
        event:FireServer({
            protocolVersion = 1,
            requestId = tostring(requestSequence),
            action = a,
            input = i,
            generation = profile.cat.generation,
        })
    end
end
local function button(x, y, w, h, label, bg, callback)
    local b = box("TextButton", page, x, y, w, h, bg, label)
    b.Activated:Connect(callback)
    return b
end
local actionColors = { "FFD5BC", "C7E7FA", "FFB78A", "E4D9FA", gold, mint }
local actionIcons = { "comida", "agua", "brincar", "dormir", "xixi", "coco" }
local careButtons = {}
local function care(i)
    if current ~= 1 or not profile or profile.cat.phase ~= "care" then return end
    local ready, reason = Care.status(profile.cat, i)
    if ready then
        act("care", i)
    else
        info.Text = reason
    end
end
for i, object in objects do
    object.Activated:Connect(function() care(i) end)
end
kitty.Activated:Connect(function()
    if current == 1 and profile and profile.cat.phase == "care" and petCat() then
        info.Text = "Prrrr... " .. profile.cat.name .. " adorou o carinho!"
    end
end)
local function update()
    local c = profile.cat
    wallet.Text = profile.coins .. " moedas"
    title.Text = c.name .. "  •  Geração " .. c.generation
    bar.Size = UDim2.fromScale(c.xp / R.goal, 1)
    progress.Text = "Crescimento   " .. c.xp .. " / " .. R.goal
    kitty.Visible = current == 1
    for i, object in objects do
        object.Visible = current == 1 and (i <= 4 or Care.status(c, i))
    end
    if current == 1 then
        for i, b in careButtons do
            local ready, reason = Care.status(c, i)
            local urgent = i <= 4 and c.needs[i] <= 25
            b.BackgroundColor3 = color(if not ready then "E6DBD2" elseif urgent then gold else actionColors[i])
            b.AutoButtonColor = ready
            if i <= 4 then
                b.Text = R.actions[i] .. "  " .. c.needs[i] .. "%" .. (if urgent and ready then " !" else "") .. (if not ready and c.needs[i] <= 75 then "\n" .. reason else "")
                b.Meter.Fill.Size = UDim2.fromScale(c.needs[i]/100, 1)
            else
                b.Text = if ready then R.actions[i] .. "  !" else (if i == 5 then "Xixi" else "Cocô") .. "  ✓"
            end
        end
    end
end
local function render()
    local c = profile.cat
    page:ClearAllChildren()
    careButtons = {}
    for j, b in tabs do
        b.Visible = current ~= 4
        b.BackgroundColor3 = color(if j == current then gold else milk)
    end
    if current == 1 then
        for i = 1, 6 do
            careButtons[i] = button(6 + (i - 1) % 2 * 177, math.floor((i - 1) / 2) * 54, 171, 48, "", mint, function()
                care(i)
            end)
            local visual = CozyCatalog.resolve(actionIcons[i])
            if visual and visual.assetId then
                local icon = Instance.new("ImageLabel")
                icon.Name = "CozyIcon"
                icon.BackgroundTransparency = 1
                icon.Size = UDim2.fromOffset(30, 30)
                icon.Position = UDim2.fromOffset(8, 8)
                icon.Image = "rbxassetid://" .. visual.assetId
                icon.Parent = careButtons[i]
            end
            if i <= 4 then
                local b = careButtons[i]
                b.TextSize = 14
                local line = box("Frame", b, 14, 41, 143, 4, "FFFFFF")
                line.Name = "Meter"
                box("Frame", line, 0, 0, 0, 4, "472821").Name = "Fill"
            end
        end
        local name = box("TextBox", page, 6, 164, 212, 48, milk, "")
        name.PlaceholderText = "Nome do gato"
        name.PlaceholderColor3 = color("726679")
        name.ClearTextOnFocus = false
        button(224, 164, 130, 48, "Nomear", gold, function()
            act("name", name.Text)
        end)
    elseif current == 2 then
        box("TextLabel", page, 0, 0, 360, 36, nil, "Pontos disponíveis  •  " .. c.points)
        local effects = { "mais crescimento", "mais moedas", "necessidades caem menos" }
        for i, n in R.traits do
            button(
                6,
                36 + (i - 1) * 45,
                348,
                41,
                n .. "  " .. c.stats[i] .. "/10   +   " .. effects[i],
                mint,
                function()
                    act("train", i)
                end
            )
        end
        local unlocked = {}
        for j, active in c.skills do
            if active then
                table.insert(unlocked, R.skills[j])
            end
        end
        local index = 1
        local function describe()
            local j = table.find(R.skills, unlocked[index])
            info.Text = R.skills[j] .. " • " .. R.effects[j]
            index = index % #unlocked + 1
        end
        button(6, 172, 348, 44, "Ver habilidades (" .. #unlocked .. ")   ›", gold, describe)
    elseif current == 3 then
        box("TextLabel", page, 0, 0, 360, 36, nil, "Itens permanentes da família", 15)
        for i, n in R.items do
            local owned = profile.owned[tostring(i)]
            local price = if owned then "Adquirido" else (i + 1) * 15 .. " moedas"
            button(
                6,
                38 + (i - 1) * 57,
                348,
                51,
                n .. "  •  +1 " .. R.traits[i] .. "  •  " .. price,
                if owned then mint else gold,
                function()
                    act("buy", i)
                end
            )
        end
    else
        box(
            "TextLabel",
            page,
            4,
            -47,
            352,
            76,
            nil,
            "Dois filhotes herdaram seus atributos!\nEscolha um para a geração " .. (c.generation + 1) .. ".",
            16
        )
        local stats = {}
        for i, n in R.traits do
            table.insert(stats, n .. " " .. c.stats[i])
        end
        box("TextLabel", page, 4, 35, 352, 40, nil, table.concat(stats, "  •  "), 14)
        for i, k in c.gifts do
            local gain = if c.stats[k] < 10 then "+1 " .. R.traits[k] else R.traits[k] .. " no máximo"
            button(
                6 + (i - 1) * 177,
                84,
                171,
                88,
                (if i == 1 then "Esquerda" else "Direita") .. "\n" .. gain .. "\n" .. R.skills[k],
                if i == 1 then mint else gold,
                function()
                    act("pick", i)
                end
            )
        end
        box("TextLabel", page, 2, 178, 356, 42, nil, "Use os pontos antes do BOOM na próxima vida.", 13)
    end
    update()
end
for i, n in { "Cuidados", "Atributos", "Loja" } do
    local b = box("TextButton", controls, 6 + (i - 1) * 118, 40, 112, 42, milk, n)
    tabs[i] = b
    b.Activated:Connect(function()
        if profile and profile.cat.phase == "care" then
            current = i
            render()
        end
    end)
end
local exploding = false
event.OnClientEvent:Connect(function(p, msg, action, i)
    local initial = not profile
    profile = p
    if initial and p.cat.phase == "care" then
        info.Text = "Toque no gatinho ou nos objetos da casa!"
    elseif msg then
        info.Text = msg
    end
    room(p.cat, action, i)
    if p.cat.phase == "choose" then
        if current ~= 4 then
            current = 4
            exploding = true
            page:ClearAllChildren()
            for _, b in tabs do
                b.Visible = false
            end
            update()
            task.delay(1.7, function()
                if profile.cat == p.cat or profile.cat.phase == "choose" then
                    exploding = false
                    render()
                end
            end)
        end
    elseif initial or action == "pick" then
        current = 1
        exploding = false
        render()
    elseif not exploding then
        if current ~= 1 and action then
            render()
        else
            update()
        end
    end
end)
event:FireServer("sync")
