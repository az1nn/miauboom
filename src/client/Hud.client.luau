local storage = game:GetService("ReplicatedStorage")
local R = require(storage:WaitForChild("Shared"):WaitForChild("Rules"))
local event = storage:WaitForChild("CatAction")
local gui = Instance.new("ScreenGui")
gui.Name = "MiauBoom"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function color(s)
    return Color3.fromHex(s)
end
local dark = "27233B"
local milk = "FFF2D9"
local mint = "8DE4BC"
local gold = "FFCB64"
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
local back = box("Frame", gui, 0, 0, 1, 1, dark)
back.Size = UDim2.fromScale(1, 1)
local canvas = box("Frame", back, 0, 0, 360, 620)
canvas.AnchorPoint = Vector2.new(0.5, 0.5)
canvas.Position = UDim2.fromScale(0.5, 0.5)
local zoom = Instance.new("UIScale", canvas)
local scene = box("Frame", canvas, 0, 0, 360, 300)
local controls = box("Frame", canvas, 0, 300, 360, 320)
local function layout()
    local v = back.AbsoluteSize
    local wide = v.X > v.Y * 1.14
    local w, h = if wide then 728 else 360, if wide then 320 else 620
    canvas.Size = UDim2.fromOffset(w, h)
    controls.Position = UDim2.fromOffset(if wide then 368 else 0, if wide then 0 else 300)
    zoom.Scale = math.min(v.X / w, v.Y / h)
end
back:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local title = box("TextLabel", scene, 6, 0, 215, 37, nil, "MIAU BOOM", 17)
local wallet = box("TextLabel", scene, 228, 3, 126, 31, gold, "0 moedas")
local view = box("ViewportFrame", scene, 6, 41, 348, 218, "93CACC")
local room = require(script.Parent.Room)(view)
local track = box("Frame", scene, 6, 265, 348, 31, "514768")
local bar = box("Frame", track, 0, 0, 0, 31, "A75259")
local progress = box("TextLabel", track, 0, 0, 348, 31, nil, "")
local info = box("TextLabel", controls, 5, 1, 350, 38, nil, "Conectando...", 14)
local page = box("Frame", controls, 0, 90, 360, 230)
local tabs = {}
local current = 1
local profile
local function act(a, i)
    if profile then
        event:FireServer(a, i, profile.cat.generation)
    end
end
local function button(x, y, w, h, label, bg, callback)
    local b = box("TextButton", page, x, y, w, h, bg, label)
    b.Activated:Connect(callback)
    return b
end
local careButtons = {}
local function update()
    local c = profile.cat
    wallet.Text = profile.coins .. " moedas"
    title.Text = c.name .. "  •  Geração " .. c.generation
    bar.Size = UDim2.fromScale(c.xp / R.goal, 1)
    progress.Text = "Crescimento   " .. c.xp .. " / " .. R.goal
    if current == 1 then
        for i, b in careButtons do
            local on = if i <= 4 then c.needs[i] <= 75 else (i == 5 and c.pee or i == 6 and c.poop)
            b.BackgroundColor3 = color(if on then mint else "C1BACC")
            b.Text = R.actions[i] .. (if i <= 4 then "  " .. c.needs[i] .. "%" elseif on then "  !" else "  ✓")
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
                act("care", i)
            end)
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
    if msg then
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
