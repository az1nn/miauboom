-- Diorama local. O servidor é responsável por todo o progresso.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Growth = require(if shared then shared:WaitForChild("GrowthConfig") else "../shared/GrowthConfig")
local Traits = require(shared:WaitForChild("TraitCatalog"))
local Inventory = require(shared:WaitForChild("Inventory"))
local Behavior = require(script.Parent:WaitForChild("BehaviorPresenter"))
local V = Vector3.new
local F = CFrame.new
local A = CFrame.Angles
local rgb = Color3.fromRGB
local CAT_ART_SCALE = 0.82
local coats = {["coat.orange"] = rgb(236, 171, 107), ["coat.gray"] = rgb(145, 151, 175), ["coat.cream"] = rgb(247, 217, 185)}
local eyes = {["eyes.green"] = rgb(98, 139, 101), ["eyes.blue"] = rgb(86, 139, 162), ["eyes.amber"] = rgb(177, 119, 64)}
local cream = rgb(255, 246, 228)
local pink = rgb(244, 157, 170)
local ink = rgb(87, 63, 57)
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
local function cat(world, c, cosmetic)
    local traits = c.traitIds or c.traits or c
    local coat = coats[Traits.normalize("coat", traits.coat or c.coat)]
    local eye = eyes[Traits.normalize("eyes", traits.eyes)]
    local tail = Traits.normalize("tail", traits.tail)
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
        add(k * 0.52, 2.23, 1, 0.33, 0.44, 0.19, eye)
        add(k * 0.52, 2.23, 1.085, 0.15, 0.29, 0.055, ink)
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
    local collar = if cosmetic == "cozy_scarf" then rgb(198, 89, 112) else rgb(100, 190, 155)
    add(0, 1.33, 0.79, 1.62, 0.35, 0.4, collar)
    if cosmetic == "cozy_scarf" then add(0.67, 1.04, 0.88, 0.39, 0.61, 0.25, collar, 0.35) end
    local sun = rgb(255, 209, 89)
    for j = 0, 4 do
        local angle = j * math.pi * 0.4
        add(-math.sin(angle) * 0.085, 1.26 + math.cos(angle) * 0.085, 1.02,
            0.12, 0.25, 0.08, sun, angle)
    end
    if tail == "tail.curled" then
        add(1.28, 0.84, -0.48, 0.48, 1.5, 0.48, coat, -0.76)
        add(1.76, 1.34, -0.48, 0.54, 0.68, 0.48, coat, 0.38)
        add(1.66, 1.58, -0.48, 0.48, 0.55, 0.48, cream, 0.8)
    else
        local wide = if tail == "tail.fluffy" then 0.86 else 0.56
        add(1.26, 1, -0.48, wide, 1.86, wide, coat, -0.56)
        add(1.66, 1.7, -0.48, wide, 0.65, wide, cream)
    end
    model.WorldPivot = F()
    model.Parent = world
    return model
end
return function(view, onPose, onPetMoved)
    local world = Instance.new("WorldModel", view)
    local camera = Instance.new("Camera", view)
    camera.FieldOfView = 38
    camera.CFrame = CFrame.lookAt(V(0, 8.2, 22.5), V(0, 2.85, 0))
    view.CurrentCamera = camera
    view.Ambient = rgb(220, 212, 204)
    view.LightDirection = V(-0.4, -1, -0.6)
    local house, pet, pee, poop, twins, burst, modelKey, choiceKey, catData, cosmetic
    local ball, heart
    local props, placed = {}, {}
    local motion = {}
    local motionStart, idleStart = 0, 0
    local idleTick, idle
    local scale, reduced, pose = 1, false, nil
    local function build()
        house = Instance.new("Model", world)
        local function block(x, y, z, w, h, d, color, r)
            return piece(house, V(w, h, d), F(x, y, z) * A(0, 0, r or 0), color)
        end
        for j = -5, 5 do
            block(j * 1.5, -0.25, 0, 1.48, 0.5, 11, rgb(221 + 4 * (j % 2), 190, 165))
        end
        local wall = rgb(248, 228, 204)
        block(0, 3.5, -5, 16, 7, 0.5, wall)
        for _, k in { -1, 1 } do
            block(k * 8, 3.5, 0, 0.4, 7, 10, wall)
            block(k * 4.25, 8, -4.9, 9.3, 0.72, 2, rgb(175, 125, 104), -k * 0.25)
            block(k * 4.8, 4, -4.63, 3.4, 3.8, 0.3, cream)
            for _, j in { -1, 1 } do
                for _, l in { -1, 1 } do
                    block(k * 4.8 + j * 0.77, 4 + l * 0.87, -4.4, 1.37, 1.56, 0.12, rgb(147, 194, 200))
                end
            end
            block(k * 5, 0.36, 2.8, 2, 0.7, 1.55, if k == 1 then pink else rgb(104, 164, 190))
            block(k * 5, 0.74, 2.8, 1.62, 0.1, 1.2, if k == 1 then rgb(166, 112, 102) else rgb(160, 210, 218))
        end
        -- Tapete de duas cores, rodapé e cortinas.
        local function round(x, y, z, w, h, d, tint)
            return piece(house, V(w,h,d), F(x,y,z), tint, true)
        end
        block(0, 0.4, -4.6, 16, 0.8, 0.2, cream)
        for _, k in { -1, 1 } do
            block(k*4.8, 1.99, -4.3, 4.2, 0.22, 0.8, cream)
            for _, j in { -1, 1 } do
                    block(k*4.8 + j*1.72, 4.24, -4.18, 0.5, 4, 0.34, rgb(240, 188, 160), j*0.07)
            end
            block(k*4.8, 6.3, -4.24, 4.2, 0.32, 0.37, rgb(240, 188, 160))
        end
        round(0, 0.03, 0, 10, 0.15, 7, cream)
        round(0, 0.08, 0, 9.4, 0.16, 6.4, rgb(190, 218, 195))
        -- Varal preso à casa; o BOOM não remove nem altera móveis.
        for j = -2, 2 do
            local y = 5.45 + j*j*0.14
            block(j*0.95, y, -4.66, 1.04, 0.055, 0.08, ink, j*0.28)
            block(j*0.95, y-0.24, -4.56, 0.32, 0.32, 0.12, rgb(255, 198, 73), math.pi/4)
        end
        -- Bola de lã e caminha com almofada.
        ball = round(-6, 0.9, -1.6, 1.8, 1.8, 1.8, rgb(237, 155, 135))
        round(5.9, 0.43, -1.7, 3.9, 0.92, 3.4, rgb(207, 145, 111))
        round(5.9, 0.85, -1.7, 3.5, 0.7, 3, cream)
        round(5.9, 1.1, -2.6, 3.6, 1.45, 1.2, rgb(240, 188, 160))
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
        pee = piece(world, V(1.7, 0.14, 1.2), F(-2.55, 0.19, 3.4), rgb(255, 211, 64), true)
        poop = piece(world, V(1, 0.8, 1), F(2.55, 0.46, 3.4), rgb(119, 69, 47), true)
        pee.Transparency, poop.Transparency = 1, 1
    end
    build()

    local function updateLayout(layout)
        for _, slot in Inventory.slots do
            local itemId = layout and layout[slot]
            if placed[slot] == itemId then continue end
            if props[slot] then props[slot]:Destroy() end
            placed[slot], props[slot] = itemId, nil
            if not itemId then continue end
            local prop = Instance.new("Model", house)
            props[slot] = prop
            if itemId == "scratcher" then
                piece(prop, V(1.9, 0.24, 1.7), F(-4.1, 0.16, -3.45), rgb(157, 98, 61))
                for n = 0, 6 do
                    piece(prop, V(0.66, 0.3, 0.64), F(-4.1, 0.32 + n * 0.29, -3.45), rgb(201 + n % 2 * 22, 159, 109))
                end
            elseif itemId == "golden_bell" then
                piece(prop, V(0.84, 0.82, 0.84), F(-4.1, 0.49, -3.45), rgb(255, 195, 72), true)
                piece(prop, V(0.47, 0.1, 0.86), F(-4.1, 0.27, -3.45), ink)
                piece(prop, V(0.22, 0.22, 0.22), F(-4.1, 0.92, -3.45), cream, true)
            elseif itemId == "cushion" then
                piece(prop, V(2.55, 0.55, 2.15), F(5.9, 1.16, -1.5), rgb(179, 144, 220), true)
            else
                local n = table.find(Inventory.slots, slot)
                piece(prop, V(0.85, 0.85, 0.85), F((n - 3.5) * 1.5, 0.45, -3.55), cream)
            end
        end
    end

    local function announcePose(sprite)
        if pose ~= sprite then
            pose = sprite
            onPose(sprite)
        end
    end

    local function resetMotion()
        Behavior.cancel(motion)
        idleTick = nil
        idleStart = os.clock()
        heart:PivotTo(F(0, -30, 0))
        ball.CFrame = F(-6, 0.9, -1.6)
        announcePose(nil)
    end

    local function reveal()
        if burst then burst.model:Destroy(); burst = nil end
        if twins then return end
        resetMotion()
        if pet then pet:Destroy(); pet = nil end
        twins = {}
        for i, option in ipairs(catData.boomOptions) do
            local model = cat(world, option)
            model:ScaleTo(Growth.thresholds[1].scale * CAT_ART_SCALE)
            model:PivotTo(F((i - 1.5) * 5.6, 0.18, 0.6))
            local bounds, extent = model:GetBoundingBox()
            twins[i] = {model = model, bounds = bounds, extent = extent / 2}
        end
    end

    local function boom()
        resetMotion()
        local variant = catData.boomRecord and catData.boomRecord.snapshot and catData.boomRecord.snapshot.boomVariant
        local colors = {
            playful = rgb(255, 163, 99), sleepy = rgb(189, 164, 225), curious = rgb(142, 209, 220),
            affectionate = pink, mischievous = rgb(145, 219, 177),
        }
        local tint = colors[variant] or rgb(255, 208, 103)
        local model = Instance.new("Model", world)
        local bits = {}
        for j = 1, 18 do
            local angle = j * 2.399963
            local velocity = V(math.cos(angle) * (3 + j % 4), 3.4 + 0.3 * (j % 5), math.sin(angle) * (3 + j % 4))
            local accent = if cosmetic == "boom_sparkles" then rgb(236, 173, 255) else cream
            bits[j] = {piece(model, V(0.22, 0.35, 0.13), F(0, 4.1, 0), if j % 2 == 0 then tint else accent), velocity}
        end
        burst = {model = model, bits = bits, started = os.clock()}
    end

    local connection = game:GetService("RunService").RenderStepped:Connect(function()
        local t = os.clock()
        if burst then
            local dt = t - burst.started
            for i, bit in ipairs(burst.bits) do
                bit[1].CFrame = F(V(0, 4.1, 0) + bit[2] * dt - V(0, 7.2 * dt * dt, 0)) * A(dt * 5, dt * i, dt * 2)
            end
            if pet and dt > 0.32 then pet:Destroy(); pet = nil end
        elseif pet and catData.phase ~= "choose" then
            local elapsed = t - motionStart
            if motion.active and elapsed >= Behavior.reactionDuration then
                Behavior.cancel(motion)
                idleStart, idleTick = t, nil
            end
            local idleElapsed = t - idleStart
            local tick = math.floor(idleElapsed / Behavior.idleInterval)
            if idleTick ~= tick then
                idleTick = tick
                idle = Behavior.idle(catData.personalityId, catData.catId or catData.generation, tick)
            end
            local animation = if motion.active then motion.animation else if not reduced then idle else nil
            local duration = if motion.active then Behavior.reactionDuration else Behavior.idleInterval
            local time = if motion.active then elapsed else idleElapsed % Behavior.idleInterval
            local x, y, z, pitch, yaw, roll, rollBall, showHeart, sprite = Behavior.frame(animation, time, duration, reduced, scale)
            local pivot = F(x, 0.18 + y + math.abs(roll) * scale, z) * A(pitch, yaw, roll)
            if pet:GetPivot() ~= pivot then
                pet:PivotTo(pivot)
                if view.Visible then onPetMoved() end
            end
            ball.CFrame = F(-6 + 1.9 * rollBall, 0.9 + math.abs(rollBall) * 0.24, -1.6 + math.max(0, rollBall) * 1.9) * A(0, 0, rollBall)
            heart:PivotTo(if showHeart then F(-1.35, math.min(6.6, 2.7 * scale), 2.65) else F(0, -30, 0))
            announcePose(sprite)
        end
    end)

    local function update(c, layout, reduceMotion, equipped, optionsReady, animate)
        catData, reduced, cosmetic = c, reduceMotion, equipped
        updateLayout(layout)
        local traits = c.traitIds or c.traits or c
        local key = table.concat({c.catId or tostring(c.generation), Traits.normalize("coat", traits.coat or c.coat),
            Traits.normalize("eyes", traits.eyes), Traits.normalize("tail", traits.tail), cosmetic or ""}, ":")
        local choice = if optionsReady then table.concat({c.boomId, c.boomOptions[1].optionId, c.boomOptions[2].optionId}, ":") else nil
        if key ~= modelKey or choice ~= choiceKey then
            if burst then burst.model:Destroy(); burst = nil end
            if twins then
                for _, twin in ipairs(twins) do twin.model:Destroy() end
                twins = nil
            end
            if key ~= modelKey and pet then pet:Destroy(); pet = nil end
            choiceKey, modelKey = choice, key
            resetMotion()
        end
        if not pet and not twins and not burst then
            pet = cat(world, c, cosmetic)
            pet:PivotTo(F(0, 0.18, 0))
        end
        local _, _, configuredScale = Growth.stage(c.xp)
        scale = configuredScale
        if pet and pet:GetScale() ~= scale * CAT_ART_SCALE then pet:ScaleTo(scale * CAT_ART_SCALE) end
        pee.Transparency = if c.phase == "care" and c.pee then 0 else 1
        poop.Transparency = if c.phase == "care" and c.poop then 0 else 1
        if choice and not twins then
            if not animate or reduced then reveal()
            elseif not burst then boom() end
        end
    end

    -- The ViewportFrame camera isn't Workspace.CurrentCamera; use the frame's
    -- actual aspect ratio rather than the Camera's workspace ViewportSize.
    local depthScale = 2 * math.tan(math.rad(camera.FieldOfView) / 2)
    local function project(point, width, height)
        local relative = camera.CFrame:PointToObjectSpace(point)
        local zoom = height / (-relative.Z * depthScale)
        return width / 2 + relative.X * zoom, height / 2 - relative.Y * zoom, zoom
    end

    local function target(index, width, height)
        if not index then
            if not pet then return nil end
            local size = pet:GetScale()
            local center = pet:GetPivot():PointToWorldSpace(V(0.12 * size, 1.74 * size, 0))
            local x, y, zoom = project(center, width, height)
            return x, y, 3.7 * size * zoom, 3.9 * size * zoom
        end
        local twin = twins and twins[index]
        if not twin then return nil end
        local extent = twin.extent
        local left, right, top, bottom = math.huge, -math.huge, math.huge, -math.huge
        for sx = -1, 1, 2 do
            for sy = -1, 1, 2 do
                for sz = -1, 1, 2 do
                    local point = twin.bounds:PointToWorldSpace(V(sx * extent.X, sy * extent.Y, sz * extent.Z))
                    local x, y = project(point, width, height)
                    left, right, top, bottom = math.min(left, x), math.max(right, x), math.min(top, y), math.max(bottom, y)
                end
            end
        end
        return (left + right) / 2, (top + bottom) / 2, right - left, bottom - top
    end

    local function play(action, index)
        if not catData or catData.phase ~= "care" then return end
        local animation = Behavior.reaction(action, index)
        if not animation then return end
        Behavior.begin(motion, animation, catData.generation)
        motionStart = os.clock()
    end

    return {update = update, play = play, target = target, connection = connection}
end
