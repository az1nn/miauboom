-- Diorama local. O servidor é responsável por todo o progresso.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Growth = require(if shared then shared:WaitForChild("GrowthConfig") else "../shared/GrowthConfig")
local V = Vector3.new
local F = CFrame.new
local A = CFrame.Angles
local rgb = Color3.fromRGB
local coats = { rgb(251, 164, 71), rgb(134, 141, 179), rgb(252, 216, 177) }
local cream = rgb(255, 244, 218)
local pink = rgb(255, 133, 151)
local ink = rgb(81, 47, 41)
local function piece(parent, size, pos, color, ball)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.Material = Enum.Material.SmoothPlastic
    p.Size = size
    p.CFrame = pos
    p.Color = color
    if ball then
        p.Shape = Enum.PartType.Ball
    end
    p.Parent = parent
    return p
end
local function cat(world, coat)
    local model = Instance.new("Model")
    local function add(x, y, z, w, h, d, color, roll, box)
        return piece(model, V(w, h, d), F(x, y, z) * A(0, 0, roll or 0), color, not box)
    end
    add(0, 1, -0.2, 2.15, 2, 1.85, coat)
    add(0, 0.86, 0.54, 1.38, 1.46, 0.5, cream)
    add(0, 2.16, 0, 2.83, 2.3, 2.17, coat)
    for _, k in { -1, 1 } do
        add(k * 0.88, 2.95, 0, 0.87, 0.94, 0.68, coat, 0.785, true)
        add(k * 0.88, 3.11, 0.355, 0.48, 0.48, 0.05, pink, 0.785, true)
        add(k * 0.52, 2.23, 1, 0.3, 0.42, 0.19, ink)
        add(k * 0.52 - 0.04, 2.32, 1.09, 0.095, 0.1, 0.05, cream)
        add(k * 0.22, 1.87, 1, 0.62, 0.43, 0.22, cream)
        add(k * 0.79, 1.93, 0.88, 0.36, 0.15, 0.13, pink)
        add(k * 0.63, 0.25, 0.49, 0.79, 0.5, 0.85, cream)
        for j = 0, 1 do
            add(k * 1.07, 1.88 + j * 0.17, 1, 0.72, 0.037, 0.04, ink, k * (j - 0.5) * 0.34, true)
        end
    end
    add(0, 2, 1.15, 0.25, 0.17, 0.14, pink)
    -- As marcas acompanham o tom da pelagem e a escala do modelo.
    for j = -1, 1 do
        add(j * 0.32, 2.88, 0.81, 0.14, 0.46, 0.18, coat:Lerp(ink, 0.32), -j * 0.22)
    end
    add(0, 1.33, 0.79, 1.62, 0.35, 0.4, rgb(100, 190, 155))
    local sun = rgb(255, 209, 89)
    for j = 0, 4 do
        local angle = j * math.pi * 0.4
        add(-math.sin(angle) * 0.085, 1.26 + math.cos(angle) * 0.085, 1.02,
            0.12, 0.25, 0.08, sun, angle)
    end
    add(1.26, 1, -0.48, 0.56, 1.86, 0.55, coat, -0.56)
    add(1.66, 1.7, -0.48, 0.55, 0.65, 0.55, cream)
    model.WorldPivot = F()
    model.Parent = world
    return model
end
return function(view, goal)
    local world = Instance.new("WorldModel", view)
    local camera = Instance.new("Camera", view)
    camera.FieldOfView = 35
    camera.CFrame = CFrame.lookAt(V(0, 8, 19), V(0, 3, 0))
    view.CurrentCamera = camera
    view.Ambient = rgb(209, 190, 172)
    view.LightDirection = V(-0.4, -1, -0.6)
    local house, pet, pee, poop, explosion, twins
    local ball, heart
    local start = -10
    local motion = 0
    local scale = 1
    local function build(c)
        world:ClearAllChildren()
        start = -10
        explosion = nil
        twins = nil
        house = Instance.new("Model", world)
        local function block(x, y, z, w, h, d, color, r)
            return piece(house, V(w, h, d), F(x, y, z) * A(0, 0, r or 0), color)
        end
        for j = -5, 5 do
            block(j * 1.5, -0.25, 0, 1.48, 0.5, 11, rgb(225 + 5 * (j % 2), 165, 115))
        end
        local wall = rgb(255, 222, 175)
        block(0, 3.5, -5, 16, 7, 0.5, wall)
        for _, k in { -1, 1 } do
            block(k * 8, 3.5, 0, 0.4, 7, 10, wall)
            block(k * 4.25, 8, -4.9, 9.3, 0.72, 2, rgb(191, 103, 68), -k * 0.25)
            block(k * 4.8, 4, -4.63, 3.4, 3.8, 0.3, cream)
            for _, j in { -1, 1 } do
                for _, l in { -1, 1 } do
                    block(k * 4.8 + j * 0.77, 4 + l * 0.87, -4.4, 1.37, 1.56, 0.12, rgb(110, 198, 210))
                end
            end
            block(k * 5, 0.36, 2.8, 2, 0.7, 1.55, if k == 1 then pink else rgb(80, 159, 212))
            block(k * 5, 0.74, 2.8, 1.62, 0.1, 1.2, if k == 1 then rgb(139, 77, 48) else rgb(128, 233, 255))
        end
        -- Tapete de duas cores, rodapé e cortinas.
        local function round(x, y, z, w, h, d, tint)
            return piece(house, V(w,h,d), F(x,y,z), tint, true)
        end
        block(0, 0.4, -4.6, 16, 0.8, 0.2, cream)
        for _, k in { -1, 1 } do
            block(k*4.8, 1.99, -4.3, 4.2, 0.22, 0.8, cream)
            for _, j in { -1, 1 } do
                block(k*4.8 + j*1.72, 4.24, -4.18, 0.5, 4, 0.34, rgb(255, 183, 138), j*0.07)
            end
            block(k*4.8, 6.3, -4.24, 4.2, 0.32, 0.37, rgb(255, 183, 138))
        end
        round(0, 0.03, 0, 10, 0.15, 7, cream)
        round(0, 0.08, 0, 9.4, 0.16, 6.4, rgb(165, 214, 183))
        -- Varal preso à casa para acompanhar o BOOM.
        for j = -2, 2 do
            local y = 5.45 + j*j*0.14
            block(j*0.95, y, -4.66, 1.04, 0.055, 0.08, ink, j*0.28)
            block(j*0.95, y-0.24, -4.56, 0.32, 0.32, 0.12, rgb(255, 198, 73), math.pi/4)
        end
        -- Bola de lã e caminha com almofada.
        ball = round(-6, 0.9, -1.6, 1.8, 1.8, 1.8, rgb(253, 125, 103))
        round(5.9, 0.43, -1.7, 3.9, 0.92, 3.4, rgb(226, 125, 76))
        round(5.9, 0.85, -1.7, 3.5, 0.7, 3, cream)
        round(5.9, 1.1, -2.6, 3.6, 1.45, 1.2, rgb(255, 183, 138))
        for j = -1, 1 do
            round(5 + j*0.43, 0.86, 2.8, 0.46, 0.4, 0.46, rgb(169, 92, 47))
        end
        heart = Instance.new("Model", world)
        for _, k in { -1, 1 } do
            piece(heart, V(0.56,0.56,0.3), F(k*0.21,0.2,0), pink, true)
        end
        piece(heart, V(0.64,0.64,0.2), A(0,0,math.pi/4), pink)
        heart.WorldPivot = F()
        heart:PivotTo(F(0,-30,0))
        pet = cat(world, coats[c.coat])
        pee = piece(world, V(1.7, 0.14, 1.2), F(-2.55, 0.19, 3.4), rgb(255, 211, 64), true)
        poop = piece(world, V(1, 0.8, 1), F(2.55, 0.46, 3.4), rgb(119, 69, 47), true)
    end
    game:GetService("RunService").RenderStepped:Connect(function()
        local t = os.clock()
        if explosion then
            local dt = t - start
            if dt < 1.55 then
                for _, b in ipairs(explosion) do
                    b.part.CFrame = F(b.v * dt + V(0, -24 * dt * dt, 0)) * b.base * A(dt * 3, dt * 4, 0)
                end
                if pet then
                    pet:ScaleTo(2.65 + math.min(dt, 0.32) * 2)
                    if dt > 0.32 then
                        pet:Destroy()
                        pet = nil
                    end
                end
            elseif not twins then
                house:Destroy()
                twins = { cat(world, coats[explosion.left]), cat(world, coats[explosion.right]) }
            else
                for i, m in twins do
                    m:PivotTo(F((i - 1.5) * 6, 1 + 0.23 * math.sin(t * 4 + i), 0))
                end
            end
        elseif pet then
            local dt = t - start
            local pulse = math.sin(math.pi * math.clamp(dt / 1.6, 0, 1)) ^ 2
            local play = if motion == 3 then pulse else 0
            local nap = if motion == 4 then pulse else 0
            local meal = if motion == 1 or motion == 2 then pulse else 0
            local love = if motion == 7 then pulse else 0
            local clean = if motion == 5 or motion == 6 then pulse else 0
            local x = (if motion == 1 then 1 else -1) * meal * 4.8 - play * 2.3 + nap * 4.5
            local jump = play * math.abs(math.sin(dt * 8)) * 1.4 + love * 0.38
            local roll = 0.035 * math.sin(t*2) - nap * 1.2 + love * 0.15 + clean * math.sin(dt*13)*0.15
            local nod = meal * (0.33 + 0.17 * math.sin(dt*14))
            local y = 0.18 + jump + math.abs(roll) * scale + nap * 0.94
            pet:PivotTo(F(x, y, meal*1.64 - nap*1.65) * A(nod, 0.1*math.sin(t), roll))
            ball.CFrame = F(-6 + 2.7*play, 0.9 + jump*play, -1.6 + 3*play)
            if love > 0 then
                heart:PivotTo(F(-1.6, math.min(7.2, 3.3*scale) + dt, 2.8))
            else
                heart:PivotTo(F(0,-30,0))
            end
        end
    end)
    local function update(c, action, i)
        if not house or action == "pick" then
            build(c)
        end
        if explosion then
            return
        end
        local _, _, configuredScale = Growth.stage(c.xp)
        scale = configuredScale
        pet:ScaleTo(scale)
        pee.Transparency = if c.pee then 0 else 1
        poop.Transparency = if c.poop then 0 else 1
        if action == "care" then
            start = os.clock()
            motion = i
        end
        if c.phase == "choose" then
            start = os.clock()
            heart:Destroy()
            pee:Destroy()
            poop:Destroy()
            local left = c.boomOptions and c.boomOptions[1] and c.boomOptions[1].coat or c.coat % 3 + 1
            local right = c.boomOptions and c.boomOptions[2] and c.boomOptions[2].coat or (c.coat + 1) % 3 + 1
            explosion = { left = left, right = right }
            for j, part in house:GetChildren() do
                table.insert(
                    explosion,
                    { part = part, base = part.CFrame, v = V(
                        2 * part.Position.X + math.sin(j) * 7,
                        12 + j % 9,
                        -4 + j % 7
                    ) }
                )
            end
        end
    end
    local function petCat()
        if not pet or explosion or os.clock() - start < 1.6 then return false end
        motion = 7
        start = os.clock()
        return true
    end
    return update, petCat
end
