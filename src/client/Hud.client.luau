local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local userInput = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Only the scene background covers the OS insets. Controls live in a separate safe GUI.
local backdrop = Instance.new("ScreenGui")
backdrop.Name, backdrop.ResetOnSpawn = "Casa", false
backdrop.ScreenInsets = Enum.ScreenInsets.None
backdrop.ClipToDeviceSafeArea = false
local paper = Instance.new("Frame")
paper.Size, paper.BorderSizePixel = UDim2.fromScale(1, 1), 0
paper.BackgroundColor3 = Color3.new(1, 1, 1)
local wash = Instance.new("UIGradient", paper)
wash.Rotation = 65
wash.Color = ColorSequence.new(Color3.fromHex("744736"), Color3.fromHex("512F29"))
paper.Parent = backdrop
local loading = Instance.new("TextLabel")
loading.Size, loading.BackgroundTransparency = UDim2.fromScale(1, 1), 1
loading.Font, loading.TextSize = Enum.Font.GothamBold, 22
loading.TextColor3 = Color3.fromHex("FFF6E5")
loading.Text = "Preparando a casinha..."
loading.Parent = paper
backdrop.Parent = playerGui
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()

local shared = storage:WaitForChild("Shared")
local Growth = require(shared:WaitForChild("GrowthConfig"))
local Inventory = require(shared:WaitForChild("Inventory"))
local Localization = require(shared:WaitForChild("Localization"))
local Cozy = require(shared:WaitForChild("CozyCatalog"))
local Traits = require(shared:WaitForChild("TraitCatalog"))
local Care = require(script.Parent:WaitForChild("Care"))
local View = require(script.Parent:WaitForChild("ClientView"))
local W = require(script.Parent:WaitForChild("HudWidgets"))
local Pages = require(script.Parent:WaitForChild("HudPages"))
local Tutorial = require(script.Parent:WaitForChild("TutorialController"))
local Session = require(script.Parent:WaitForChild("ClientSession"))
local CozyPresenter = require(script.Parent:WaitForChild("CozyPresenter"))
local event = storage:WaitForChild("CatAction")
local session = Session.new()
local art = CozyPresenter.new({contentProvider = game:GetService("ContentProvider")})
local locale = if game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2):lower() == "en" then "en" else "pt-BR"

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "MiauBoom", false, 5
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui
art:track(backdrop)
local root = W.frame(gui)
root.Size = UDim2.fromScale(1, 1)
local hud = W.frame(root)
hud.Size = UDim2.fromScale(1, 1)
local title = W.label(hud, "MiauBoom", 19, "cream")
title.TextXAlignment = Enum.TextXAlignment.Left
local wallet = W.label(hud, "", 15, "cocoa")
W.corner(wallet)
wallet.BackgroundColor3, wallet.BackgroundTransparency = W.color("sun"), 0
local scene = W.frame(hud)
local stage = W.label(scene, "", 14, "cream")
local stack = W.frame(scene, "sky")
stack.ClipsDescendants = true
W.corner(stack)
local viewport = Instance.new("ViewportFrame")
viewport.BackgroundTransparency = 1
viewport.Size = UDim2.fromScale(1, 1)
viewport.Parent = stack
local bg = W.image(stack)
bg.Size = UDim2.fromScale(1, 1)
bg.Visible = false
local sprite = W.image(stack)
sprite.AnchorPoint = Vector2.new(0.5, 1)
sprite.Position = UDim2.fromScale(0.5, 0.86)
sprite.Visible = false
local overlay = W.frame(stack)
overlay.Size, overlay.ZIndex = UDim2.fromScale(1, 1), 3

local panel = W.frame(hud)
local feedback = W.label(panel, "Conectando…", 14, "cocoa")
feedback.BackgroundColor3, feedback.BackgroundTransparency = W.color("cream"), 0
W.corner(feedback)
local hint = W.label(panel, "", 13, "cream")
local nav = W.frame(panel)
local scroll = W.scroll(panel)
local ui = {locale = locale, features = {}, village = {}, buttons = {}}
local current, shownBoom, animating, preview = "Care", nil, nil, nil
local albumOffset = 0
local tabs, hotspots, propImages = {}, {}, {}
local refreshCare, tutorialState, artCat, artPose
local walking = false
local render, update, sync
local alive = true
local sound = Instance.new("Sound")
-- Client-shipped UI effect, not an uploaded/user-supplied asset or background music.
sound.SoundId, sound.Volume = "rbxasset://sounds/electronicpingshort.wav", 0.2
sound.Parent = gui

local function layout()
    local x, y = root.AbsoluteSize.X, root.AbsoluteSize.Y
    if x <= 0 or y <= 0 then return end
    local scale, _, _, sceneWidth, sceneHeight, wide = Care.layout(x, y)
    if userInput.OnScreenKeyboardVisible then
        y = math.max(180, math.min(y, y - userInput.OnScreenKeyboardSize.Y))
    end
    local margin = 8
    local width, height = math.min(1240, x - margin * 2), math.max(1, y - 54)
    local left = (x - width) / 2
    title.Position, title.Size = UDim2.fromOffset(left + 2, 2), UDim2.fromOffset(math.max(1, width - 114), 42)
    wallet.Position, wallet.Size = UDim2.fromOffset(left + width - 110, 7), UDim2.fromOffset(110, 32)
    local sceneW = if wide then math.min(sceneWidth * scale, width * 0.59) else width
    local sceneH = if wide then height else math.min(312, sceneHeight * scale, height * 0.43)
    if userInput.OnScreenKeyboardVisible and not wide then sceneH = 23 end
    scene.Position, scene.Size = UDim2.fromOffset(left, 47), UDim2.fromOffset(sceneW, sceneH)
    local roomW = math.min(sceneW, math.max(0, sceneH - 24) * (1672 / 941))
    local roomH = roomW * (941 / 1672)
    local roomY = math.max(0, (sceneH - roomH - 24) / 2)
    stack.Position, stack.Size = UDim2.fromOffset((sceneW - roomW) / 2, roomY), UDim2.fromOffset(roomW, roomH)
    stack.Visible = roomH > 0
    stage.Position, stage.Size = UDim2.fromOffset(0, roomY + roomH), UDim2.fromOffset(sceneW, 24)
    panel.Position = UDim2.fromOffset(if wide then left + sceneW + margin else left, if wide then 47 else 51 + sceneH)
    panel.Size = UDim2.fromOffset(if wide then width - sceneW - margin else width, if wide then height else height - sceneH)
    local keyboard = userInput.OnScreenKeyboardVisible
    local hintHeight, feedbackHeight = if keyboard then 0 else 38, if keyboard then 30 else 42
    feedback.Size = UDim2.new(1, 0, 0, feedbackHeight)
    hint.Visible = not keyboard
    hint.Position, hint.Size = UDim2.fromOffset(0, feedbackHeight + 1), UDim2.new(1, 0, 0, hintHeight)
    local tabY = feedbackHeight + hintHeight + 3
    nav.Position, nav.Size = UDim2.fromOffset(0, tabY), UDim2.new(1, 0, 0, 44)
    scroll.Position, scroll.Size = UDim2.fromOffset(0, tabY + 48), UDim2.new(1, 0, 1, -(tabY + 48))
end

local function revealControl(object)
    if not object:IsDescendantOf(scroll) then return end
    local y = object.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y
    local position = scroll.CanvasPosition.Y
    local visible = scroll.AbsoluteWindowSize.Y
    if y < position then scroll.CanvasPosition = Vector2.new(0, y)
    elseif y + object.AbsoluteSize.Y > position + visible then
        scroll.CanvasPosition = Vector2.new(0, y + object.AbsoluteSize.Y - visible)
    end
end
art:connect(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
art:connect(userInput:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(function()
    layout()
    local input = userInput:GetFocusedTextBox()
    if input then task.defer(revealControl, input) end
end))
art:connect(userInput:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(layout))
layout()
loading:Destroy()

local function show(text)
    feedback.Text = text
end

local reasons = {
    PENDING = "Uma ação por vez. Aguardando confirmação…",
    SYNC_REQUIRED = "Atualize a casinha antes de tentar outra ação.",
    NOT_ELIGIBLE = "Esse cuidado não está disponível agora.",
}
local function reasonText(reason)
    if reasons[reason] then return reasons[reason] end
    local key = "reason." .. (reason or "UNAVAILABLE")
    local text = Localization.get(key, locale)
    return if text == key then Localization.get("reason.UNAVAILABLE", locale) else text
end

local function refreshButtons()
    local busy = session.pending ~= nil or session.needsSync == true
    for object, available in ui.buttons do
        object.Interactable = available and not busy
        object.AutoButtonColor = object.Interactable
    end
    if refreshCare and session.profile then refreshCare(session.profile, session.pending) end
    for _, hotspot in ipairs(hotspots) do hotspot.Interactable = not busy end
end

local function send(action, input)
    local command, reason = session:begin(action, input)
    if not command then show(reasonText(reason)); return false end
    show(if action == "sync" then "Conectando à casinha…" else "Aguardando confirmação…")
    refreshButtons()
    event:FireServer(command)
    task.delay(8, function()
        if not alive or not session:timeout(command.requestId) then return end
        show("A casinha não confirmou a ação. Atualize para continuar.")
        render()
    end)
    return true
end
sync = function() send("sync") end

local function care(index)
    if current ~= "Care" or not session.profile then return end
    if session.pending then show(reasonText("PENDING")); return end
    local action, input = View.careIntent(session.profile.cat, index)
    if action then send(action, input) else show(input) end
end

for i = 1, 7 do
    local button = W.button(overlay, "", "cream", function() care(if i <= 6 then i else nil) end)
    button.Name = if i <= 6 then View.actionIcons[i] else "Carinho"
    button.BackgroundTransparency = 1
    button.AutoButtonColor, button.Selectable = false, false
    button.AnchorPoint = Vector2.new(0.5, 0.5)
    button.ZIndex = 4
    button.Size = if i == 7 then UDim2.fromScale(0.26, 0.42) else UDim2.fromScale(0.13, 0.18)
    hotspots[i] = button
    if i <= 6 then
        local image = W.image(button)
        image.Size = UDim2.fromScale(1, 1)
        image.ZIndex = 4
        image.Visible = false
        propImages[i] = image
    end
end
local drag
art:connect(hotspots[3].InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = {input = input, start = input.Position}
    end
end))
art:connect(userInput.InputEnded:Connect(function(input)
    if not drag then return end
    local same = drag.input == input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
    if not same then return end
    local distance = (drag.start - input.Position).Magnitude
    drag = nil
    if distance >= 24 then care(3) end
end))

local function updateSprite()
    if not artCat then return end
    local traits = artCat.traitIds or artCat.traits or artCat
    local coat = Traits.normalize("coat", traits.coat or artCat.coat)
    local asset = art:get(Cozy.catSprite(coat, artPose)) or art:get(Cozy.catSprite(coat))
    local _, _, scale = Growth.stage(artCat.xp)
    sprite.Size = UDim2.fromScale(scale * 0.3, scale * 0.3)
    W.asset(sprite, asset)
end
local room = require(script.Parent:WaitForChild("Room"))(viewport, function(pose)
    artPose = pose
    if bg.Visible then updateSprite() end
end)
art:connect(room.connection)

local function updateRoom(profile)
    local c = profile.cat
    local roomCat, furniture = c, profile.inventory.layout
    local projection = if current == "Village" then ui.village.projection else nil
    if projection then
        local appearance = projection.catAppearance
        local xp = 0
        for _, threshold in ipairs(Growth.thresholds) do
            if threshold.id == projection.generationSummary.stage then xp = threshold.xp; break end
        end
        roomCat = {catId = "visit:" .. ui.village.viewId, generation = projection.generation, phase = "view",
            xp = xp, coat = appearance.coat, traits = appearance.traits, personalityId = appearance.personalityId}
        furniture = projection.layout
    elseif current == "Home" and preview then
        furniture = preview.layout
    end
    local reduced = (profile.preferences or {}).reducedMotion == true
    local cosmetic = if projection then nil else profile.cosmetic
    room.update(roomCat, furniture, reduced, cosmetic)
    local traits = c.traitIds or c.traits or c
    local roomArt = roomCat == c and c.phase == "care" and not cosmetic and not (furniture and next(furniture))
        and Traits.normalize("eyes", traits.eyes) == Traits.fallbacks.eyes
        and Traits.normalize("tail", traits.tail) == Traits.fallbacks.tail and art:get("quarto") or nil
    if roomArt then
        if not art:get(Cozy.catSprite(Traits.normalize("coat", traits.coat or c.coat))) then roomArt = nil end
        for _, key in ipairs(View.actionIcons) do if not art:get(key) then roomArt = nil; break end end
    end
    W.asset(bg, roomArt)
    viewport.Visible = roomArt == nil
    artCat = if roomArt then c else nil
    if artCat then updateSprite() else sprite.Visible = false end
    local positions = if roomArt then Cozy.hotspots.illustrated else Cozy.hotspots["3d"]
    local canCare = current == "Care" and c.phase == "care" and not walking
    for i = 1, 6 do
        local xy = positions[i]
        hotspots[i].Position = UDim2.fromScale(xy[1], xy[2])
        hotspots[i].Visible = canCare and (i <= 4 or (if i == 5 then c.pee else c.poop))
        W.asset(propImages[i], if roomArt and i ~= 4 then art:get(View.actionIcons[i]) else nil)
    end
    hotspots[7].Position = UDim2.fromScale(0.5, if roomArt then 0.57 else 0.49)
    hotspots[7].Visible = canCare
end

local walkBar = W.frame(root, "cocoa")
walkBar.Size, walkBar.Position = UDim2.fromOffset(266, 54), UDim2.new(0.5, -133, 0, 8)
W.corner(walkBar)
local function setWalking(enabled)
    walking = enabled == true
    walkBar.Visible, backdrop.Enabled, hud.Visible = walking, not walking, not walking
end
local exitWalk = W.button(walkBar, "Voltar às opções da vila", "cream", function() setWalking(false); update() end)
exitWalk.Position, exitWalk.Size = UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8)
setWalking(false)

local tabDefs = {{"Care", "Cuidados"}, {"Cat", "Gato"}, {"Home", "Casa"}, {"Album", "Álbum"}, {"Settings", "Opções"}, {"Choose", "Filhotes"}}
function ui.open(page)
    local profile = session.profile
    if not profile then return end
    if page == "Village" and not ui.features.visits or page == "Premium" and not ui.features.premiumCosmetics then return end
    if profile.cat.phase == "choose" and page ~= "Choose" and page ~= "Settings" then return end
    preview = nil
    current = page
    scroll.CanvasPosition = Vector2.zero
    render()
    if page == "Village" and ui.village.optedIn == nil and not session.pending then send("visit", {operation = "list"}) end
    if page == "Premium" and not ui.premiumItems and not session.pending then send("premium", {operation = "list"}) end
end
for _, entry in ipairs(tabDefs) do
    local key, label = entry[1], entry[2]
    tabs[key] = W.button(nav, label, "cream", function() ui.open(key) end)
end

ui.care, ui.send, ui.say, ui.sync = care, send, show, sync
ui.asset = function(key) return art:get(key) end
ui.needsSync = function() return session.needsSync end
ui.register = function(object, enabled)
    ui.buttons[object] = enabled ~= false
end
ui.getAlbumOffset = function() return albumOffset end
ui.album = function(increment)
    albumOffset = math.max(0, albumOffset + increment)
    scroll.CanvasPosition = Vector2.zero
    render()
end
ui.getPreview = function() return preview end
ui.cancelPreview = function() preview = nil; show("Prévia cancelada."); render() end
ui.preview = function(slot, itemId)
    if session.pending or session.needsSync then return end
    local profile = session.profile
    local candidate, reason = View.preview(profile, slot, itemId)
    if not candidate and reason == "NOT_OWNED" then
        local layout = table.clone(profile.inventory.layout)
        layout[slot] = itemId
        candidate = {layout = layout, input = {slot = slot, itemId = itemId, layoutRevision = profile.inventory.layoutRevision}}
    end
    if not candidate then show(reasonText(reason)); return end
    preview = candidate
    scroll.CanvasPosition = Vector2.zero
    render()
end
ui.exploding = function() return animating ~= nil end
ui.skipBoom = function()
    if not animating then return end
    animating = nil
    room.skip()
    render()
end
ui.walkVillage = function()
    if ui.features.visits and ui.village.mode == "village" then setWalking(true) end
end

update = function()
    local profile = session.profile
    local choice = profile and profile.cat.phase == "choose"
    local keys = if choice then {"Choose", "Settings"} else {"Care", "Cat", "Home", "Album", "Settings"}
    for _, tab in tabs do tab.Visible = false end
    for i, id in ipairs(keys) do
        local tab = tabs[id]
        tab.Visible = profile ~= nil
        tab.Position = UDim2.new((i - 1) / #keys, 2, 0, 0)
        tab.Size = UDim2.new(1 / #keys, -4, 1, 0)
        tab.BackgroundColor3 = W.color(if current == id then "sun" else "cream")
    end
    if profile then
        local c = profile.cat
        local _, stageLabel = Growth.stage(c.xp)
        title.Text = c.name .. " · Geração " .. c.generation
        wallet.Text = profile.coins .. " moedas"
        stage.Text = stageLabel .. " · Crescimento " .. c.xp .. "/" .. Growth.maxXp
        local instruction = View.tutorial(ui.tutorial, c, locale)
        hint.Text = instruction or (if choice then "Escolha quem continua a família." else View.careHint(c))
        updateRoom(profile)
    end
    refreshButtons()
end

render = function()
    local selected = guiService.SelectedObject
    if selected and selected:IsDescendantOf(scroll) then guiService.SelectedObject = nil end
    refreshCare = nil
    scroll:ClearAllChildren()
    table.clear(ui.buttons)
    local rows = W.rows(scroll)
    if not session.profile or session.needsSync then
        if not session.pending then rows.button("Atualizar a casinha", "sun", sync) end
    end
    if session.profile then refreshCare = Pages[current](rows, ui, session.profile) end
    update()
end

local function villageUpdate(result)
    local village = ui.village
    if result.mode then village.mode = result.mode end
    if result.operation == "list" then
        village.slot, village.optedIn = result.slot, result.optedIn
        village.plots, village.visits = result.plots or {}, result.visits or {}
    elseif result.operation == "optIn" then
        village.optedIn = result.optedIn
        if not result.optedIn then village.visits, village.plots = {}, {} end
    end
    if result.visit then
        local visits = village.visits or {}
        village.visits = visits
        local index
        for i, visit in ipairs(visits) do if visit.visitId == result.visit.visitId then index = i; break end end
        if result.visit.state == "ended" then
            if index then table.remove(visits, index) end
        else
            visits[index or (#visits + 1)] = result.visit
        end
    end
    if result.projection and result.visit and result.visit.role == "visitor" then
        village.projection, village.viewId = result.projection, result.visit.visitId
    elseif result.mode == "solo" or (result.visit and result.visit.visitId == village.viewId and result.visit.state ~= "active") then
        village.projection, village.viewId = nil, nil
    end
    if result.mode == "solo" then setWalking(false) end
end

art:connect(event.OnClientEvent:Connect(function(snapshot, message, action, _, response, features)
    local previous = session.profile
    local command, fresh = session:receive(snapshot, response)
    local profile = session.profile
    if not profile then
        if command then show(message or reasonText(response.reasonCode)); render() end
        return
    end
    local result = if response then response.result else nil
    local accepted = fresh and command and response.status == "OK" and not response.replay
    if not fresh and not command then return end
    local featuresChanged = false
    if fresh and features then
        featuresChanged = ui.features.visits ~= (features.visits == true) or ui.features.premiumCosmetics ~= (features.premiumCosmetics == true)
        ui.features.visits, ui.features.premiumCosmetics = features.visits == true, features.premiumCosmetics == true
        if not ui.features.visits then
            ui.village = {}
            if walking then setWalking(false) end
            if current == "Village" then current = "Settings" end
        end
        if not ui.features.premiumCosmetics then
            ui.premiumItems = nil
            if current == "Premium" then current = "Settings" end
        end
        if ui.features.cozyAssets ~= (features.cozyAssets == true) then
            ui.features.cozyAssets = features.cozyAssets == true
            art:start(ui.features.cozyAssets, task.spawn, task.delay, function(status)
                gui:SetAttribute("CozyState", status.state)
                gui:SetAttribute("CozyReason", status.reason)
                if alive then update() end
            end)
        end
    end
    if result and fresh and ((accepted) or (response and response.requestId == nil)) then
        if ui.features.visits and (action == "visit" or command and command.action == "visit") and result.mode then
            villageUpdate(result)
        elseif ui.features.premiumCosmetics and command and command.action == "premium" and result.items then
            ui.premiumItems = result.items
        end
    end
    local cat = profile.cat
    local storedFTUE = profile.ftue
    local tutorialChanged = storedFTUE and (not tutorialState or tutorialState.step ~= storedFTUE.step
        or tutorialState.dismissed ~= storedFTUE.dismissed or tutorialState.version ~= storedFTUE.version)
    if tutorialChanged then
        tutorialState = storedFTUE
        ui.tutorial = Tutorial.fromState(storedFTUE)
    end
    if command then
        if response.status == "REJECTED" then
            local reason = response.reasonCode
            if reason == "NOT_ELIGIBLE" and command.action == "care" then
                local ready, detail = Care.status(cat, command.input)
                show(if not ready then detail else (message or reasonText(reason)))
            else
                show(message or reasonText(reason))
            end
        elseif response.replay then show("Essa ação já foi confirmada.")
        elseif accepted then
            show(message or (if command.action == "affection" then "Prrrr… Carinho recebido!" else "Confirmado!"))
            if command.action == "affection" or command.action == "care" then
                if (profile.preferences or {}).soundEnabled ~= false then sound:Play() end
            end
        end
    elseif fresh and message then
        show(message)
    elseif not previous then
        show("A casinha está pronta!")
    end

    if preview and (not View.previewCurrent(preview, profile) or command and command.action == "place") then
        preview = nil
    end
    local choice = cat.phase == "choose"
    local newGeneration = previous and previous.cat.generation ~= cat.generation
    local entering = choice and not (previous and previous.cat.phase == "choose" and not newGeneration)
    if entering then
        current, preview = "Choose", nil
        setWalking(false)
        scroll.CanvasPosition = Vector2.zero
    elseif newGeneration then
        current, animating = "Care", nil
        scroll.CanvasPosition = Vector2.zero
    end
    local boomKey, play = View.boom(cat, previous and previous.cat, shownBoom, (profile.preferences or {}).reducedMotion)
    if boomKey and boomKey ~= shownBoom then
        shownBoom = boomKey
        animating = if play then boomKey else nil
        updateRoom(profile)
        room.boom(play)
        if play then
            task.delay(1.05, function()
                if alive and animating == boomKey then ui.skipBoom() end
            end)
        end
    elseif animating and (profile.preferences or {}).reducedMotion then
        animating = nil
        room.skip()
    end
    local rebuild = not previous or entering or newGeneration or featuresChanged or result ~= nil or command and current ~= "Care"
    -- Naming/periodic snapshots must not replace a focused text field.
    if rebuild then render() else update() end
    if accepted and current ~= "Village" and cat.phase == "care" then room.play(command.action, command.input) end
end))

local shortcuts = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four,
    Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven}
local keyboardTab
local function navigation()
    local list = {}
    local function collect(parent)
        for _, object in parent:GetChildren() do
            if not object:IsA("GuiObject") or not object.Visible then continue end
            if (object:IsA("GuiButton") or object:IsA("TextBox")) and object.Selectable and object.Interactable then
                list[#list + 1] = object
            end
            collect(object)
        end
    end
    collect(root)
    return list
end
keyboardTab = function()
    local list = navigation()
    if #list == 0 then return end
    local index = table.find(list, guiService.SelectedObject)
    local reverse = userInput:IsKeyDown(Enum.KeyCode.LeftShift) or userInput:IsKeyDown(Enum.KeyCode.RightShift)
    index = if index then (index - 1 + (if reverse then -1 else 1)) % #list + 1 else (if reverse then #list else 1)
    local object = list[index]
    guiService.SelectedObject = object
    revealControl(object)
end
art:connect(userInput.InputBegan:Connect(function(input, processed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard or userInput:GetFocusedTextBox() then return end
    local key = input.KeyCode
    if key == Enum.KeyCode.Tab then keyboardTab(); return end
    if processed then return end
    if key == Enum.KeyCode.Return then
        local selected = guiService.SelectedObject
        if selected and selected:IsDescendantOf(gui) then
            if selected:IsA("TextBox") then selected:CaptureFocus()
            else W.activate(selected) end
        end
        return
    end
    local index = if current == "Care" and not walking then table.find(shortcuts, key) else nil
    if index then care(if index == 7 then nil else index) end
end))
gui.Destroying:Connect(function()
    alive = false
    art:cleanup()
end)
render()
sync()
