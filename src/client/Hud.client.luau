local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local userInput = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local contextActions = game:GetService("ContextActionService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Only the backdrop covers the OS insets. All controls share the safe area.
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

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "MiauBoom", false, 5
gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
local function publishCozyStatus(state, reason, details)
    gui:SetAttribute("CozyState", state)
    gui:SetAttribute("CozyReason", reason)
    gui:SetAttribute("CozyAssets", details)
end
publishCozyStatus("waiting", "WAITING_FOR_FEATURES")
gui:SetAttribute("CozyRoomMode", "3d")
gui:SetAttribute("CozyRoomReason", "NO_PROFILE")
gui.Parent = playerGui

local shared = storage:WaitForChild("Shared")
local Growth = require(shared:WaitForChild("GrowthConfig"))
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

art:track(backdrop)
local root = W.frame(gui)
root.Size = UDim2.fromScale(1, 1)
local function navigationGroup(frame)
    local stop = Enum.SelectionBehavior.Stop
    frame.SelectionGroup = true
    frame.SelectionBehaviorUp, frame.SelectionBehaviorDown = stop, stop
    frame.SelectionBehaviorLeft, frame.SelectionBehaviorRight = stop, stop
end
local hud = W.frame(root)
hud.Size = UDim2.fromScale(1, 1)
navigationGroup(hud)
local title = W.label(hud, "MiauBoom", 18, "cream")
title.TextXAlignment = Enum.TextXAlignment.Left
local stack = W.frame(hud, "sky")
stack.ClipsDescendants = true
W.corner(stack)
local viewport = Instance.new("ViewportFrame")
viewport.BackgroundTransparency = 1
viewport.Size = UDim2.fromScale(1, 1)
viewport.Parent = stack
local bg = W.image(stack)
bg.Size = UDim2.fromScale(1, 1)
bg.Visible = false
local sprite = W.image(stack, true)
sprite.AnchorPoint = Vector2.new(0.5, 1)
sprite.Position = UDim2.fromScale(0.5, 0.86)
sprite.Visible = false
local targets = W.frame(stack)
targets.Size, targets.ZIndex = UDim2.fromScale(1, 1), 3
local footer = W.frame(hud)
local stage = W.label(footer, "", 13, "cream")
local caption = W.label(footer, "", 14, "cream")
local feedback = W.label(footer, "", 13, "sun")

local current, shownBoom, animating, preview, villageScene, modalReturn, pendingSelection
local render, update, openPage, closePage, backPage, skipBoom, sync, refreshCaption, refreshButtons, focusFirst
local ui = {locale = locale, features = {}, village = {}, buttons = {}}
local hotspots, propImages, fallbackLabels, kittens, choiceOutlines = {}, {}, {}, {}, {}
local albumOffset = 0
local tutorialState, artBase, artCoat, artPose, selectedKitten, armedOption, hoveredCare
local walking, alive = false, true
local notice, noticeSerial = "", 0
local sound = Instance.new("Sound")
-- Short client UI effect, not background music.
sound.SoundId, sound.Volume = "rbxasset://sounds/electronicpingshort.wav", 0.2
sound.Parent = gui

local function glyph(parent, name, text, activate)
    local button = W.sceneButton(parent, name, activate)
    button.Text, button.TextSize = text, 23
    button.TextColor3 = W.color("cream")
    return button
end

local menu = glyph(hud, "SceneMenu", "☰", function() openPage("Menu") end)
local skip = W.button(footer, "Pular animação", "cream", function() skipBoom() end)
skip.Name = "SkipBoom"
local reconnect = W.button(footer, "Atualizar a casinha", "cream", function() sync() end)
reconnect.Name = "Reconnect"

local curtain = W.sceneButton(root, "DismissMenuBackdrop", function() closePage() end)
curtain.Size, curtain.ZIndex = UDim2.fromScale(1, 1), 10
curtain.BackgroundColor3, curtain.Selectable, curtain.Active = W.color("cocoa"), false, true
local modal = W.frame(root, "cocoa")
modal.Name, modal.ZIndex, modal.Active = "ContextMenu", 11, true
W.corner(modal, 14)
navigationGroup(modal)
local modalTitle = W.label(modal, "", 16, "cream")
local modalNotice = W.label(modal, "", 13, "sun")
local back = glyph(modal, "BackMenu", "‹", function() backPage() end)
local close = glyph(modal, "CloseMenu", "×", function() closePage() end)
local scroll = W.scroll(modal)
local pageTitles = {Menu = "Menu", Cat = "Meu gato", Home = "Casa e loja", Album = "Álbum da família",
    Settings = "Acessibilidade e tutorial", Village = "Vila e visitas", Premium = "Cosméticos opcionais"}

local walkBar = W.frame(root, "cocoa")
walkBar.Size, walkBar.Position = UDim2.fromOffset(266, 54), UDim2.new(0.5, -133, 0, 8)
W.corner(walkBar)
navigationGroup(walkBar)
local function setWalking(enabled)
    walking = enabled
    walkBar.Visible, backdrop.Enabled, hud.Visible = walking, not walking, not walking
end
local function stopWalking()
    local selected = guiService.SelectedObject
    setWalking(false)
    update()
    if selected and selected:IsDescendantOf(walkBar) then focusFirst() end
end
local exitWalk = W.button(walkBar, "Voltar às opções da vila", "cream", stopWalking)
exitWalk.Position, exitWalk.Size = UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8)
setWalking(false)

local function compactPage()
    return current == "Home" and preview ~= nil or current == "Village" and villageScene and ui.village.projection ~= nil
end

local function mainScene()
    return current == nil and not walking
end

local function scope()
    if walking then return walkBar end
    return if current then modal else hud
end

local function accessible(object)
    if not object or not object.Selectable or not object.Interactable then return false end
    local within = scope()
    while object and object:IsA("GuiObject") do
        if not object.Visible then return false end
        if object == within then return true end
        object = object.Parent
    end
    return false
end

local function revealControl(object)
    if not object or not object:IsDescendantOf(scroll) then return end
    local y = object.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y
    local position = scroll.CanvasPosition.Y
    local visible = scroll.AbsoluteWindowSize.Y
    if y < position then scroll.CanvasPosition = Vector2.new(0, y)
    elseif y + object.AbsoluteSize.Y > position + visible then
        scroll.CanvasPosition = Vector2.new(0, y + object.AbsoluteSize.Y - visible)
    end
end

focusFirst = function()
    local object = if walking then exitWalk elseif current then close elseif skip.Visible then skip
        elseif reconnect.Visible then reconnect elseif kittens[1].Selectable then kittens[1]
        elseif hotspots[1].Selectable then hotspots[1] else menu
    guiService.SelectedObject = if accessible(object) then object else nil
end

local function reasonText(reason)
    if reason == "PENDING" then return "Uma ação por vez. Aguardando confirmação…" end
    if reason == "SYNC_REQUIRED" then return "Atualize a casinha antes de tentar outra ação." end
    if reason == "NOT_ELIGIBLE" then return "Esse cuidado não está disponível agora." end
    local key = "reason." .. (reason or "UNAVAILABLE")
    local text = Localization.get(key, locale)
    return if text == key then Localization.get("reason.UNAVAILABLE", locale) else text
end

local function refreshNotice()
    local text = if session.pending then (if session.pending.action == "sync" then "Conectando à casinha…" else "Aguardando confirmação…")
        elseif notice ~= "" then notice
        elseif session.needsSync then "Atualize a casinha para continuar."
        elseif not session.profile then "A casinha ainda não está pronta." else ""
    feedback.Text, modalNotice.Text = text, text
end

local function show(text)
    notice, noticeSerial = text, noticeSerial + 1
    local stamped = noticeSerial
    refreshNotice()
    task.delay(3.5, function()
        if not alive or stamped ~= noticeSerial then return end
        notice = ""
        refreshNotice()
    end)
end

local function send(action, input)
    local command, reason = session:begin(action, input)
    if not command then show(reasonText(reason)); return false end
    notice = ""
    refreshNotice()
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
    local profile = session.profile
    if not mainScene() or not profile or profile.cat.phase ~= "care" or animating then return end
    if session.pending or session.needsSync then
        show(reasonText(if session.pending then "PENDING" else "SYNC_REQUIRED"))
        return
    end
    local action, input = View.careIntent(profile.cat, if index == 7 then nil else index)
    if action then send(action, input) else show(View.careLabel(index) .. " · " .. input) end
end

local function activateKitten(index)
    local profile = session.profile
    if not mainScene() or not profile or profile.cat.phase ~= "choose" or animating then return end
    local c = profile.cat
    if not View.hasOptions(c) or session.pending or session.needsSync then return end
    local option = c.boomOptions[index]
    if selectedKitten == index and armedOption == option.optionId then
        armedOption = nil
        send("pick", View.option(c, option, index, locale).input)
    else
        selectedKitten, armedOption = index, option.optionId
    end
    refreshCaption()
end

local drag
local function samePointer(input)
    return drag and input and (drag.input == input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1))
end
for i, key in ipairs(View.actionIcons) do
    local button = W.sceneButton(targets, key, function(input)
        if i == 3 and samePointer(input) then
            if drag.sent then return end
            drag.sent = true
        end
        care(i)
    end)
    button.AnchorPoint, button.ZIndex, button.Visible = Vector2.new(0.5, 0.5), 5, false
    hotspots[i] = button
    local image = W.image(button, true)
    image.Size, image.Visible = UDim2.fromScale(1, 1), false
    propImages[i] = image
    local fallback = W.label(button, View.careLabel(i), 11, "cream")
    fallback.Name = "FallbackLabel"
    fallback.AnchorPoint, fallback.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    fallback.Size = UDim2.new(1, 0, 0, 19)
    fallback.BackgroundColor3, fallback.BackgroundTransparency = W.color("cocoa"), 0.12
    fallback.Visible = false
    W.corner(fallback, 5)
    fallbackLabels[i] = fallback
end
local affection = W.sceneButton(targets, "Carinho", function() care(7) end)
affection.AnchorPoint, affection.ZIndex, affection.Visible = Vector2.new(0.5, 0.5), 4, false
hotspots[7] = affection
for i, button in ipairs(hotspots) do
    art:connect(button.MouseEnter:Connect(function()
        if mainScene() and button.Visible then hoveredCare = i; refreshCaption() end
    end))
    art:connect(button.MouseLeave:Connect(function()
        if hoveredCare == i then hoveredCare = nil; refreshCaption() end
    end))
end
for i, name in ipairs({"KittenLeft", "KittenRight"}) do
    local button = W.sceneButton(targets, name, function() activateKitten(i) end)
    button.AnchorPoint, button.ZIndex, button.Visible = Vector2.new(0.5, 0.5), 5, false
    W.corner(button)
    local outline = Instance.new("UIStroke")
    outline.ApplyStrokeMode, outline.Color = Enum.ApplyStrokeMode.Border, W.color("cream")
    outline.Thickness, outline.Enabled = 2, false
    outline.Parent = button
    kittens[i], choiceOutlines[i] = button, outline
end
art:connect(hotspots[3].InputBegan:Connect(function(input)
    if not hotspots[3].Interactable then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = {input = input, start = input.Position}
    end
end))
art:connect(userInput.InputEnded:Connect(function(input)
    if samePointer(input) and not drag.sent and (drag.start - input.Position).Magnitude >= 24 then
        drag.sent = true
        care(3)
    end
end))

local function updateSprite()
    if artBase then W.asset(sprite, if artPose then art:get(Cozy.catSprite(artCoat, artPose)) or artBase else artBase) end
end
local room, layoutAffection
room = require(script.Parent:WaitForChild("Room"))(viewport, function(pose)
    artPose = pose
    updateSprite()
end, function()
    if affection.Visible then layoutAffection() end
end)
art:connect(room.connection)

local roomWidth, roomHeight, targetSize = 0, 0, 0
local spritePixels = 0
local positions = Cozy.hotspots["3d"]
local function placeTarget(button, x, y, width, height)
    width = math.min(roomWidth, math.max(targetSize, width))
    height = math.min(roomHeight, math.max(targetSize, height))
    button.Size = UDim2.fromOffset(width, height)
    button.Position = UDim2.fromOffset(math.clamp(x, width / 2, roomWidth - width / 2),
        math.clamp(y, height / 2, roomHeight - height / 2))
end
layoutAffection = function()
    if artBase then
        local side = roomHeight * spritePixels
        placeTarget(affection, roomWidth * 0.5, roomHeight * 0.86 - side / 2, side, side)
    else
        local x, y, w, h = room.target(nil, roomWidth, roomHeight)
        if x then placeTarget(affection, x, y, w, h) end
    end
end

local function layout()
    local x, y = root.AbsoluteSize.X, root.AbsoluteSize.Y
    if x <= 0 or y <= 0 then return end
    if userInput.OnScreenKeyboardVisible then y = math.max(0, y - userInput.OnScreenKeyboardSize.Y) end
    local margin, header = 8, 44
    local width = math.max(0, x - 2 * margin)
    local compact = compactPage()
    local choice = session.profile and session.profile.cat.phase == "choose" and not animating and View.hasOptions(session.profile.cat)
    local captionHeight = if choice then (if x < 440 then 90 else 62) else 38
    local actionHeight = if skip.Visible or reconnect.Visible then 45 else 0
    local footerHeight = if compact then 0 else 19 + captionHeight + 27 + actionHeight
    local modalHeight = math.max(0, math.min(y - 2 * margin, if compact then 161 elseif userInput.OnScreenKeyboardVisible then y else math.min(440, y * 0.72)))
    local available = math.max(0, y - header - footerHeight - margin - (if compact then modalHeight + margin else 0))
    roomWidth, roomHeight, targetSize = Care.layout(width, available)
    local roomY = header + math.max(0, (available - roomHeight) / 2)
    stack.Position, stack.Size = UDim2.fromOffset((x - roomWidth) / 2, roomY), UDim2.fromOffset(roomWidth, roomHeight)
    stack.Visible = roomHeight > 0
    title.Position, title.Size = UDim2.fromOffset(margin, 0), UDim2.fromOffset(math.max(0, x - 2 * margin - 48), header)
    menu.Position, menu.Size = UDim2.fromOffset(x - margin - 44, 0), UDim2.fromOffset(44, 44)

    local captionWidth = math.min(610, width)
    footer.Position, footer.Size = UDim2.fromOffset((x - captionWidth) / 2, roomY + roomHeight), UDim2.fromOffset(captionWidth, footerHeight)
    stage.Size = UDim2.new(1, 0, 0, 19)
    caption.Position, caption.Size = UDim2.fromOffset(0, 19), UDim2.new(1, 0, 0, captionHeight)
    caption.TextSize = if choice then 13 else 14
    feedback.Position, feedback.Size = UDim2.fromOffset(0, 19 + captionHeight), UDim2.new(1, 0, 0, 27)
    local actionPosition, actionSize = UDim2.new(0.5, -91, 0, 46 + captionHeight), UDim2.fromOffset(182, 44)
    skip.Position, reconnect.Position, skip.Size, reconnect.Size = actionPosition, actionPosition, actionSize, actionSize

    local modalWidth = math.min(width, 540)
    modal.Position, modal.Size = UDim2.fromOffset((x - modalWidth) / 2, y - modalHeight - margin), UDim2.fromOffset(modalWidth, modalHeight)
    back.Position, back.Size = UDim2.fromOffset(3, 0), UDim2.fromOffset(44, 44)
    close.Position, close.Size = UDim2.new(1, -47, 0, 0), UDim2.fromOffset(44, 44)
    modalTitle.Position, modalTitle.Size = UDim2.fromOffset(47, 0), UDim2.new(1, -94, 0, 44)
    scroll.Position, scroll.Size = UDim2.fromOffset(9, 45), UDim2.new(1, -18, 1, -70)
    modalNotice.Position, modalNotice.Size = UDim2.new(0, 9, 1, -25), UDim2.new(1, -18, 0, 24)
    if not stack.Visible then return end
    for i, xy in ipairs(positions) do
        placeTarget(hotspots[i], roomWidth * xy[1], roomHeight * xy[2], targetSize, targetSize)
    end
    if affection.Visible then layoutAffection() end
    for i, button in ipairs(kittens) do
        if button.Visible then
            local centerX, centerY, w, h = room.target(i, roomWidth, roomHeight)
            if centerX then placeTarget(button, centerX, centerY, w, h) end
        end
    end
end

local function selectRoomArt(cat, furniture, cosmetic, projection)
    if walking then return "VILLAGE_WALK" end
    if projection then return "VISIT" end
    if cat.phase ~= "care" then return "BOOM" end
    if cosmetic then return "COSMETIC" end
    if furniture and next(furniture) then return "LAYOUT" end
    local traits = cat.traitIds or cat.traits or cat
    if Traits.normalize("eyes", traits.eyes) ~= Traits.fallbacks.eyes
        or Traits.normalize("tail", traits.tail) ~= Traits.fallbacks.tail then
        return "TRAITS"
    end
    local roomArt = art:get("quarto")
    if not roomArt then return "ROOM_ASSET_MISSING" end
    local coat = Traits.normalize("coat", traits.coat or cat.coat)
    local catArt = art:get(Cozy.catSprite(coat))
    if not catArt then return "CAT_ASSET_MISSING" end
    return "READY", roomArt, catArt, coat
end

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
    local cosmetic = if projection then nil else profile.cosmetic
    local reason, roomArt, catArt, coat = selectRoomArt(c, furniture, cosmetic, projection)
    local mode = if roomArt then "illustrated" else "3d"
    gui:SetAttribute("CozyRoomMode", mode)
    gui:SetAttribute("CozyRoomReason", reason)
    local reduced = (profile.preferences or {}).reducedMotion == true
    room.update(roomCat, furniture, reduced, cosmetic, c.phase == "choose" and not projection and View.hasOptions(c), animating ~= nil)
    W.asset(bg, roomArt)
    viewport.Visible = roomArt == nil
    artBase, artCoat = catArt, coat
    if catArt then
        local _, _, scale = Growth.stage(c.xp)
        spritePixels = scale * 0.3
        sprite.Size = UDim2.fromScale(spritePixels, spritePixels)
        updateSprite()
    else
        W.asset(sprite, nil)
    end
    positions = Cozy.hotspots[mode]
    for i, key in ipairs(View.actionIcons) do
        local icon = art:get(key)
        W.asset(propImages[i], icon)
        fallbackLabels[i].Visible = icon == nil
    end
end

refreshCaption = function()
    local profile = session.profile
    if not profile then return end
    local c = profile.cat
    local armed = false
    if c.phase == "choose" then
        if animating then
            caption.Text = "A família cresceu!"
        elseif not View.hasOptions(c) then
            caption.Text = "Os filhotes ainda não chegaram. Atualize a casinha para vê-los."
        elseif selectedKitten then
            local option = c.boomOptions[selectedKitten]
            local detail = View.option(c, option, selectedKitten, locale)
            armed = armedOption == option.optionId
            local side = if selectedKitten == 1 then "Esquerda" else "Direita"
            caption.Text = side .. " · " .. detail.personality .. " · " .. detail.appearance .. "\n" .. detail.stat .. " · " .. detail.skill
                .. "\n" .. (if armed then "Ative de novo para confirmar." else "Ative para preparar a escolha.")
        else
            caption.Text = View.choiceHint()
        end
    else
        local selected = table.find(hotspots, guiService.SelectedObject)
        local index = hoveredCare or selected
        if index and hotspots[index].Visible then
            caption.Text = View.careCaption(c, index)
        else
            local instruction = View.tutorial(ui.tutorial, c, locale)
            local hint = View.careHint(c)
            -- Urgent needs take precedence over tutorial hints; both use the same caption.
            caption.Text = if c.pee or c.poop or math.min(table.unpack(c.needs)) <= 25 then hint else instruction or hint
        end
    end
    for i, outline in ipairs(choiceOutlines) do outline.Enabled = armed and selectedKitten == i end
end

local function setTarget(button, visible, enabled)
    button.Visible, button.Selectable, button.Interactable = visible, visible and enabled, visible and enabled
end

refreshButtons = function()
    local pending = session.pending ~= nil
    local busy = pending or session.needsSync == true
    local selected = guiService.SelectedObject
    for object, available in ui.buttons do
        object.Interactable = available and not busy
        object.AutoButtonColor = object.Interactable
    end
    local c = session.profile and session.profile.cat
    local canCare = c and c.phase == "care" and mainScene()
    local canChoose = c and c.phase == "choose" and mainScene() and not animating
    local optionsReady = canChoose and View.hasOptions(c)
    for i, button in ipairs(hotspots) do
        local present = i <= 4 or i == 7 or (i == 5 and c and c.pee) or (i == 6 and c and c.poop)
        setTarget(button, canCare == true and present == true, not busy)
    end
    for _, button in ipairs(kittens) do setTarget(button, optionsReady == true, not busy) end
    setTarget(menu, c ~= nil and mainScene() and not animating, true)
    setTarget(skip, mainScene() and animating ~= nil, true)
    setTarget(reconnect, mainScene() and not session.pending and (not c or session.needsSync == true
        or (canChoose == true and not optionsReady)), true)
    if hoveredCare and not hotspots[hoveredCare].Visible then hoveredCare = nil end
    if selected and selected:IsDescendantOf(root) and not accessible(selected) then
        if pending then
            pendingSelection = selected
            guiService.SelectedObject = nil
        else
            focusFirst()
        end
    end
    if not pending and pendingSelection then
        if not guiService.SelectedObject then
            if accessible(pendingSelection) then guiService.SelectedObject = pendingSelection else focusFirst() end
        end
        pendingSelection = nil
    end
end

local renderedPage
update = function()
    local profile = session.profile
    local compact = compactPage()
    local modalVisible = current ~= nil and not walking
    curtain.Visible, modal.Visible = modalVisible, modalVisible
    curtain.BackgroundTransparency = if compact then 0.94 else 0.38
    footer.Visible = mainScene()
    back.Visible = current ~= "Menu"
    modalTitle.Text = if compact and current == "Home" then "Prévia da casa" elseif compact then "Casa visitada" else pageTitles[current] or ""
    if profile then
        local c = profile.cat
        local _, stageLabel = Growth.stage(c.xp)
        title.Text = c.name .. " · Geração " .. c.generation
        stage.Text = if c.phase == "choose" then "BOOM · Geração " .. (c.generation + 1) else stageLabel .. " · Crescimento " .. c.xp .. "/" .. Growth.maxXp
        updateRoom(profile)
    end
    refreshNotice()
    refreshButtons()
    refreshCaption()
    layout()
end

render = function()
    -- Apply snapshots without replacing a name field the player is editing.
    local focused = userInput:GetFocusedTextBox()
    if focused and focused == ui.nameInput and current == renderedPage then
        if not session.needsSync then update(); return end
        focused:ReleaseFocus(false)
    end
    local selected = guiService.SelectedObject
    local restore = selected and selected:IsDescendantOf(scroll)
    if restore then guiService.SelectedObject = nil end
    local draft = if current == renderedPage and ui.nameInput then ui.nameInput.Text else nil
    renderedPage, ui.nameInput = current, nil
    scroll:ClearAllChildren()
    table.clear(ui.buttons)
    if current then
        local rows = W.rows(scroll)
        if session.needsSync and not session.pending then rows.button("Atualizar a casinha", "sun", sync) end
        if current == "Village" and compactPage() then Pages.VisitScene(rows, ui)
        else Pages[current](rows, ui, session.profile) end
        if draft and ui.nameInput then ui.nameInput.Text = draft end
    end
    update()
    if restore then focusFirst() end
end

local function navigate(page)
    local selected = guiService.SelectedObject
    local useSelection = selected and selected:IsDescendantOf(root)
    local textBox = userInput:GetFocusedTextBox()
    if textBox and textBox:IsDescendantOf(scroll) then textBox:ReleaseFocus(false) end
    if useSelection then guiService.SelectedObject = nil end
    current = page
    hoveredCare, selectedKitten, armedOption, drag, pendingSelection = nil, nil, nil, nil, nil
    scroll.CanvasPosition = Vector2.zero
    render()
    if useSelection then
        if not current and accessible(modalReturn) then guiService.SelectedObject = modalReturn else focusFirst() end
    end
end

openPage = function(page)
    local profile = session.profile
    if not profile or walking or animating then return end
    if (page == "Village" and not ui.features.visits) or (page == "Premium" and not ui.features.premiumCosmetics) then return end
    if profile.cat.phase ~= "care" and page ~= "Menu" and page ~= "Settings" then return end
    if not current then modalReturn = guiService.SelectedObject end
    preview, villageScene = nil, nil
    navigate(page)
    if not session.pending and not session.needsSync then
        if page == "Village" and ui.village.optedIn == nil then send("visit", {operation = "list"}) end
        if page == "Premium" and not ui.premiumItems then send("premium", {operation = "list"}) end
    end
end
closePage = function()
    if not current or walking then return end
    preview, villageScene = nil, nil
    navigate(nil)
    modalReturn = nil
end
backPage = function()
    if current == "Home" and preview then ui.cancelPreview()
    elseif current == "Village" and villageScene then
        villageScene = nil
        navigate("Village")
    elseif current == "Menu" then closePage()
    elseif current then openPage("Menu") end
end
skipBoom = function()
    if not animating then return end
    animating = nil
    update()
end

ui.open, ui.send, ui.say = openPage, send, show
ui.register = function(object, enabled) ui.buttons[object] = enabled ~= false end
ui.getAlbumOffset = function() return albumOffset end
ui.album = function(increment)
    albumOffset = math.max(0, albumOffset + increment)
    scroll.CanvasPosition = Vector2.zero
    render()
end
ui.getPreview = function() return preview end
ui.cancelPreview = function()
    preview = nil
    show("Prévia cancelada.")
    navigate("Home")
end
ui.preview = function(slot, itemId)
    if session.pending or session.needsSync then return end
    local candidate, reason = View.preview(session.profile, slot, itemId)
    if not candidate then show(reasonText(reason)); return end
    preview = candidate
    navigate("Home")
end
ui.getPreferences = function() return session.profile.preferences or {} end
ui.walkVillage = function()
    if ui.features.visits and ui.village.mode == "village" then
        local selected = guiService.SelectedObject
        setWalking(true)
        update()
        if selected and selected:IsDescendantOf(root) then focusFirst() end
    end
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
        if current == "Village" and result.operation == "view" then villageScene = true end
    elseif result.mode == "solo" or (result.visit and result.visit.visitId == village.viewId and result.visit.state ~= "active") then
        village.projection, village.viewId, villageScene = nil, nil, nil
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
            ui.village, villageScene = {}, nil
            if walking then setWalking(false) end
            if current == "Village" then current = "Menu" end
        end
        if not ui.features.premiumCosmetics then
            ui.premiumItems = nil
            if current == "Premium" then current = "Menu" end
        end
        if ui.features.cozyAssets ~= (features.cozyAssets == true) then
            ui.features.cozyAssets = features.cozyAssets == true
            if ui.features.cozyAssets then publishCozyStatus("loading", "PRELOADING") end
            art:start(ui.features.cozyAssets, task.spawn, task.delay, function(status)
                if not alive then return end
                publishCozyStatus(status.state, status.reason, status.details)
                task.defer(function() if alive then update() end end)
            end)
        end
    end
    if result and fresh and (accepted or response.requestId == nil) then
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
                show(if not ready then View.careLabel(command.input) .. " · " .. detail else (message or reasonText(reason)))
            else
                show(message or reasonText(reason))
            end
        elseif response.replay then show("Essa ação já foi confirmada.")
        elseif accepted then
            show(message or (if command.action == "affection" then "Prrrr… Carinho recebido!" else "Confirmado!"))
            if command.action == "affection" or command.action == "care" then
                if (profile.preferences or {}).soundEnabled ~= false then sound:Play() end
            elseif command.action == "name" and ui.nameInput and ui.nameInput ~= userInput:GetFocusedTextBox()
                and ui.nameInput.Text == command.input then
                ui.nameInput.Text = ""
            end
        end
    elseif fresh and message then
        show(message)
    elseif not previous then
        show("A casinha está pronta!")
    end

    local previewEnded = preview and (not View.previewCurrent(preview, profile) or command and command.action == "place")
    if previewEnded then preview = nil end
    local oldCat = previous and previous.cat
    local choice = cat.phase == "choose"
    local transition = not oldCat or cat.generation ~= oldCat.generation or cat.phase ~= oldCat.phase or cat.boomId ~= oldCat.boomId
    if transition then
        local input = userInput:GetFocusedTextBox()
        if input and input:IsDescendantOf(scroll) then input:ReleaseFocus(false) end
        current, preview, villageScene, modalReturn = nil, nil, nil, nil
        hoveredCare, selectedKitten, armedOption, drag, animating = nil, nil, nil, nil, nil
        setWalking(false)
        scroll.CanvasPosition = Vector2.zero
    elseif choice and selectedKitten then
        if not View.hasOptions(cat) or not View.hasOptions(oldCat)
            or oldCat.boomOptions[selectedKitten].optionId ~= cat.boomOptions[selectedKitten].optionId then
            selectedKitten, armedOption = nil, nil
        end
    end
    local reduced = (profile.preferences or {}).reducedMotion == true
    local boomKey, play = View.boom(cat, oldCat, shownBoom, reduced)
    if boomKey and boomKey ~= shownBoom and View.hasOptions(cat) then
        shownBoom = boomKey
        if play then
            animating = boomKey
            task.delay(1.05, function()
                if alive and animating == boomKey then skipBoom() end
            end)
        end
    elseif reduced or not View.hasOptions(cat) then
        animating = nil
    end
    local rebuild = transition or featuresChanged or previewEnded or current and (result ~= nil or command ~= nil)
    if rebuild then render() else update() end
    if accepted and current ~= "Village" and cat.phase == "care" then room.play(command.action, command.input) end
end))

art:connect(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
art:connect(userInput:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(function()
    layout()
    local input = userInput:GetFocusedTextBox()
    if input then task.defer(revealControl, input) end
end))
art:connect(userInput:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(layout))
art:connect(guiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
    local selected = guiService.SelectedObject
    if selected and selected:IsDescendantOf(root) and not accessible(selected) then
        guiService.SelectedObject = nil
        return
    end
    revealControl(selected)
    if selected and selected:IsDescendantOf(root) then hoveredCare = nil end
    local index = table.find(kittens, selected)
    if index then
        if index ~= selectedKitten then selectedKitten, armedOption = index, nil end
    elseif selected and selected:IsDescendantOf(root) then
        armedOption = nil
    end
    refreshCaption()
end))

local function keyboardTab()
    local list = {}
    local function collect(parent)
        for _, object in ipairs(parent:GetChildren()) do
            if not object:IsA("GuiObject") or not object.Visible then continue end
            if (object:IsA("GuiButton") or object:IsA("TextBox")) and object.Selectable and object.Interactable then
                list[#list + 1] = object
            end
            collect(object)
        end
    end
    collect(scope())
    if #list == 0 then return end
    local focused = userInput:GetFocusedTextBox()
    local index = table.find(list, focused or guiService.SelectedObject)
    if focused then focused:ReleaseFocus(false) end
    local reverse = userInput:IsKeyDown(Enum.KeyCode.LeftShift) or userInput:IsKeyDown(Enum.KeyCode.RightShift)
    index = if index then (index - 1 + (if reverse then -1 else 1)) % #list + 1 else (if reverse then #list else 1)
    guiService.SelectedObject = list[index]
end

-- Sink keyboard activation before Roblox's native selection handler. Gamepad A
-- and pointer taps use Activated directly, so each input reaches one handler.
local inputBinding = "MiauBoomHudInput"
local keys = Enum.KeyCode
local pass, sink = Enum.ContextActionResult.Pass, Enum.ContextActionResult.Sink
local function handleKey(key)
    local focused, selected = userInput:GetFocusedTextBox(), guiService.SelectedObject
    if focused and not focused:IsDescendantOf(scroll) then return pass end
    if key == keys.Escape or key == keys.ButtonB then
        if not current and not walking then return pass end
        if walking then stopWalking() elseif key == keys.ButtonB and current ~= "Menu" then backPage() else closePage() end
        return sink
    end
    if key == keys.Tab then keyboardTab(); return sink end
    if focused then return pass end
    if key == keys.Return or key == keys.KeypadEnter or key == keys.Space then
        if not accessible(selected) then return pass end
        if selected:IsA("TextBox") then selected:CaptureFocus() else W.activate(selected) end
        return sink
    end
    if not selected then focusFirst(); return sink end
    return pass
end

local captured = {}
contextActions:BindActionAtPriority(inputBinding, function(_, state, input)
    local key = input.KeyCode
    if state == Enum.UserInputState.Begin then
        if captured[key] then return sink end
        local result = handleKey(key)
        if result == sink then captured[key] = true end
        return result
    end
    if not captured[key] then return pass end
    if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then captured[key] = nil end
    return sink
end, false, Enum.ContextActionPriority.High.Value + 1, keys.Tab, keys.Return, keys.KeypadEnter, keys.Space,
    keys.Escape, keys.ButtonB, keys.DPadLeft, keys.DPadRight, keys.DPadUp, keys.DPadDown)

local shortcuts = {keys.One, keys.Two, keys.Three, keys.Four, keys.Five, keys.Six, keys.Seven}
art:connect(userInput.InputBegan:Connect(function(input, processed)
    if processed or input.UserInputType ~= Enum.UserInputType.Keyboard or userInput:GetFocusedTextBox() or not mainScene() then return end
    local index = table.find(shortcuts, input.KeyCode)
    if index then care(index) end
end))
gui.Destroying:Connect(function()
    alive = false
    contextActions:UnbindAction(inputBinding)
    art:cleanup()
end)
loading:Destroy()
render()
sync()
