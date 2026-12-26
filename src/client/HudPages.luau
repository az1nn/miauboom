local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local R = require(shared:WaitForChild("Rules"))
local Inventory = require(shared:WaitForChild("Inventory"))
local Skill = require(shared:WaitForChild("SkillCatalog"))
local Growth = require(shared:WaitForChild("GrowthConfig"))
local Traits = require(shared:WaitForChild("TraitCatalog"))
local Localization = require(shared:WaitForChild("Localization"))
local Care = require(script.Parent:WaitForChild("Care"))
local View = require(script.Parent:WaitForChild("ClientView"))
local W = require(script.Parent:WaitForChild("HudWidgets"))

local Pages = {}
local colors = {"apricot", "sky", "sun", "lavender", "sun", "mint"}
local names = {"Comida", "Água", "Brincar", "Dormir", "Xixi", "Cocô"}
local fallbackSymbols = {"01", "02", "03", "04", "05", "06"}

function Pages.Care(rows, ui)
    local actions, icons, labels, columns = {}, {}, {}, nil
    for i = 1, 6 do
        if i % 2 == 1 then columns = rows.columns(58) end
        local button = columns(W.button(nil, "", colors[i], function() ui.care(i) end), 0.5)
        button.Name = R.actions[i]
        actions[i] = button
        icons[i] = W.image(button)
        icons[i].Position = UDim2.fromOffset(7, 14)
        icons[i].Size = UDim2.fromOffset(26, 26)
        local mark = W.label(button, fallbackSymbols[i], 11, "cocoa")
        mark.Position, mark.Size = icons[i].Position, icons[i].Size
        labels[i] = {text = W.label(button, "", 13, "cocoa"), mark = mark}
        local label = labels[i].text
        label.Position, label.Size = UDim2.fromOffset(36, 1), UDim2.new(1, -42, 1, -2)
        label.TextXAlignment = Enum.TextXAlignment.Left
    end
    local affection = rows.button("♡  Carinho", "mint", function() ui.care() end)
    local add = rows.columns(48)
    local name = add(W.textBox(nil, "Novo nome do gato"), 0.62)
    local function rename()
        if name.Text:find("%S") then ui.send("name", name.Text)
        else ui.say("Escreva um nome para o gatinho.") end
    end
    local renameButton = add(W.button(nil, "Nomear", "sun", rename), 0.38)
    name.FocusLost:Connect(function(enterPressed) if enterPressed then rename() end end)
    ui.register(renameButton)
    return function(profile, pending)
        local c = profile.cat
        for i, button in ipairs(actions) do
            local asset = ui.asset(View.actionIcons[i])
            W.asset(icons[i], asset)
            labels[i].mark.Visible = asset == nil
            local ready, reason = Care.status(c, i)
            local waiting = pending and pending.action == "care" and pending.input == i
            local status = if waiting then "Aguardando…" elseif ready then (if i <= 4 then "Disponível" else "Limpar") else reason
            local need = if i <= 4 then " · " .. c.needs[i] .. "%" else ""
            local urgent = i <= 4 and c.needs[i] <= 25 and ready
            labels[i].text.Text = names[i] .. need .. "\n" .. (if urgent and not waiting then "Precisa agora" else status)
            button.BackgroundColor3 = W.color(if waiting then "lavender" elseif not ready then "E6DBD2" elseif urgent then "sun" else colors[i])
            button.AutoButtonColor = ready and not pending
            button.Interactable = not pending and not ui.needsSync()
        end
        affection.Text = if pending and pending.action == "affection" then "♡  Aguardando carinho…" else "♡  Carinho"
        affection.Interactable = not pending and not ui.needsSync()
    end
end

function Pages.Cat(rows, ui, profile)
    local c = profile.cat
    local personality, preference = View.personality(c.personalityId)
    rows.label(personality .. " · Gosta de " .. preference, 16, 32)
    rows.label("Pontos: " .. c.points .. " · Até " .. Skill.maxBankedPoints .. " passam para o próximo gato.", 13, 34)
    for i, key in ipairs(Skill.statIds) do
        local name, detail = View.stat(i, ui.locale)
        local value = c.stats[i]
        local canTrain = c.points > 0 and value < Skill.maxStat
        local state = if canTrain then "Treinar +1" elseif value >= Skill.maxStat then "No máximo" else "Sem pontos"
        ui.register(rows.button(name .. " " .. value .. "/" .. Skill.maxStat .. " · " .. state .. "\n" .. detail,
            if canTrain then "mint" else "cream", function() ui.send("train", key) end, 58), canTrain)
    end
    rows.label("Habilidades da família", 16, 34)
    for _, id in ipairs(Skill.ids) do
        local name, effect, unlock = View.skill(id, ui.locale)
        local active = Skill.hasSkill(c.skillIds or c.skills, id)
        rows.label(name .. " · " .. (if active then "Aprendida" else "A descobrir") .. "\n" .. effect .. "\n" .. unlock, 13, 66)
    end
end

function Pages.Home(rows, ui, profile)
    local inventory = profile.inventory
    local preview = ui.getPreview()
    if preview then
        local input = preview.input
        local title = if input.slot == "reset" then "Quarto padrão" else View.itemNames[input.itemId] .. " · " .. View.slotNames[input.slot]
        rows.label("Prévia: " .. title .. "\nNada é salvo até aplicar.", 14, 44)
        local add = rows.columns(46)
        add(W.button(nil, "Cancelar prévia", "cream", ui.cancelPreview), 0.5)
        local owned = input.slot == "reset" or inventory.owned[input.itemId] == true
        ui.register(add(W.button(nil, if owned then "Aplicar" else "Adquira para aplicar", "mint", function()
            ui.send("place", input)
        end), 0.5), owned)
    else
        rows.label("Casa e loja · móveis permanentes", 16, 36)
    end
    for i, itemId in ipairs(R.itemIds) do
        local item = Inventory.get(itemId)
        local owned = inventory.owned[itemId] == true
        local stat = View.statNames[i]
        local effect = if profile.cat.stats[i] < Skill.maxStat then "+1 " .. stat .. " na compra" else stat .. " no máximo"
        local slotNames = {}
        for _, slot in ipairs(Inventory.slots) do
            if item.allowedSlots[slot] then table.insert(slotNames, View.slotNames[slot]) end
        end
        rows.label(View.itemNames[itemId] .. " · " .. table.concat(slotNames, "/") .. "\n"
            .. (if owned then "Adquirido · bônus não se repete" else tostring(item.price) .. " moedas · " .. effect), 13, 45)
        for _, slot in ipairs(Inventory.slots) do
            if item.allowedSlots[slot] then
                local inUse = inventory.layout[slot] == itemId
                local add = rows.columns(46)
                add(W.button(nil, if inUse then "Em uso" else "Ver prévia", "cream", function() ui.preview(slot, itemId) end), 0.5)
                if not owned then
                    local affordable = profile.coins >= item.price
                    ui.register(add(W.button(nil, if affordable then "Comprar" else "Faltam moedas", "sun", function()
                        ui.send("buy", itemId)
                    end), 0.5), affordable)
                end
            end
        end
    end
    rows.button("Ver prévia do quarto padrão", "lavender", function() ui.preview("reset") end)
    local themes = Inventory.eligibleThemes(profile)
    rows.label("Temas da família\n" .. (if table.find(themes, "garden") then "Quarto de Sol e Jardim descobertos" else "Quarto de Sol · Jardim na geração 2"), 13, 54)
end

function Pages.Album(rows, ui, profile)
    local family = profile.family
    local used, needed, completed, rewards = View.discovery(profile)
    rows.label("Descoberta gratuita · " .. (if completed then "Concluída" else used .. "/" .. needed .. " cuidados diferentes nesta geração")
        .. "\n" .. table.concat(rewards, " · "), 13, 60)
    local entries = family.lineage
    local count = #entries
    local total = (family.lineageSummary or {}).total or count
    rows.label("Álbum da família · " .. total .. " BOOMs registrados", 16, 35)
    rows.label("Gato atual · Geração " .. profile.cat.generation .. "\n" .. View.appearance(profile.cat), 13, 48)
    if count == 0 then rows.label("Ainda não há gerações anteriores registradas.", 13, 52) end
    if total > count then rows.label((total - count) .. " gerações mantidas no resumo histórico.", 13, 35) end
    local newest = math.max(0, count - ui.getAlbumOffset())
    for i = newest, math.max(1, newest - 3), -1 do
        local entry = entries[i]
        local snapshot = entry.snapshot
        rows.label("Geração " .. entry.generation .. " → " .. (entry.generation + 1), 16, 33)
        if snapshot then
            rows.label("Gato anterior · " .. View.personality(snapshot.personalityId) .. "\n" .. View.appearance(snapshot), 13, 50)
        elseif entry.predecessorCatId then
            rows.label("Gato anterior · aparência não registrada", 13, 32)
        end
        for _, option in ipairs(entry.options) do
            local selected = option.optionId == entry.selectedOptionId
            rows.label((if selected then "Herdeiro escolhido" else "Filhote lembrado") .. " · " .. View.personality(option.personalityId)
                .. "\n" .. View.appearance(option), 13, 48)
        end
    end
    if newest > 4 then rows.button("Ver gerações mais antigas", "cream", function() ui.album(4) end) end
    if newest < count then rows.button("Voltar às gerações recentes", "cream", function() ui.album(-4) end) end
    local traits = {}
    for _, locus in ipairs(Traits.loci) do
        for _, id in Traits.list(locus) do
            if family.discoveredTraitIds and family.discoveredTraitIds[id] then table.insert(traits, View.traitName(locus, id)) end
        end
    end
    if #traits > 0 then rows.label("Traços descobertos · " .. table.concat(traits, ", "), 13, 56) end
end

function Pages.Settings(rows, ui, profile)
    local locale = ui.locale
    local preferences = profile.preferences or {}
    local on, off = if locale == "en" then "On" else "Sim", if locale == "en" then "Off" else "Não"
    local function toggle(key, label, value)
        ui.register(rows.button(Localization.get(label, locale) .. ": " .. (if value then on else off), "mint", function()
            ui.send("preferences", {[key] = not value})
        end))
    end
    toggle("reducedMotion", "accessibility.reduced_motion", preferences.reducedMotion == true)
    toggle("soundEnabled", "accessibility.sound", preferences.soundEnabled ~= false)
    if ui.tutorial then
        local dismissed = ui.tutorial:isDismissed()
        ui.register(rows.button(Localization.get(if dismissed then "ftue.reopen" else "ftue.skip", locale), "cream", function()
            ui.send("tutorial", if dismissed then "reopen" else "skip")
        end))
    end
    if profile.cat.phase == "care" then
        if ui.features.visits then rows.button("Vila e visitas", "lavender", function() ui.open("Village") end) end
        if ui.features.premiumCosmetics then rows.button("Cosméticos opcionais", "lavender", function() ui.open("Premium") end) end
    end
    rows.label("Use toque ou clique. No teclado: 1–6 para cuidar, 7 para carinho, Tab e Enter para botões.", 13, 62)
end

function Pages.Choose(rows, ui, profile)
    local c = profile.cat
    if ui.exploding() then
        rows.label("BOOM! A família cresceu.", 19, 46)
        rows.button("Pular animação e ver filhotes", "sun", ui.skipBoom)
        return
    end
    rows.label("Compare os filhotes · Geração " .. c.generation + 1, 17, 38)
    if type(c.boomId) ~= "string" or not c.boomOptions or #c.boomOptions ~= 2 then
        rows.label("As opções não chegaram. Atualize para ver os filhotes.", 14, 50)
        rows.button("Atualizar", "cream", ui.sync)
        return
    end
    for i, option in ipairs(c.boomOptions) do
        local detail = View.option(c, option, i, ui.locale)
        local side = if i == 1 then "Esquerda" else "Direita"
        rows.label(side .. " · " .. detail.personality .. "\n" .. detail.appearance .. "\n" .. detail.stat .. " · " .. detail.skill, 13, 74)
        ui.register(rows.button("Escolher filhote · " .. side, if i == 1 then "mint" else "sun", function()
            ui.send("pick", detail.input)
        end), type(option.optionId) == "string")
    end
    rows.label("O outro filhote fica como lembrança no álbum. Até " .. Skill.maxBankedPoints .. " pontos passam para o herdeiro.", 13, 52)
end

function Pages.Village(rows, ui)
    local village = ui.village
    local function command(operation, fields, label, tint)
        fields.operation = operation
        ui.register(rows.button(label, tint, function() ui.send("visit", fields) end))
    end
    rows.label("Vila · sem chat ou trocas", 16, 36)
    command("list", {}, "Atualizar lista", "cream")
    if village.optedIn == nil then return end
    command("optIn", {enabled = not village.optedIn}, if village.optedIn then "Fechar minha casa para visitas" else "Abrir minha casa para visitas", "mint")
    local reduced = (ui.getPreferences()).reducedMotion == true
    if reduced then
        rows.label("Celebrações das visitas desligadas com movimento reduzido.", 13, 36)
    else
        command("effects", {enabled = not village.effectsEnabled}, if village.effectsEnabled then "Desligar celebrações das visitas" else "Permitir celebrações das visitas", "lavender")
    end
    if village.mode == "village" then
        rows.button("Caminhar na vila", "mint", ui.walkVillage)
    end
    if village.slot then rows.label("Sua casa · Lote " .. village.slot, 13, 31) end
    for _, plot in ipairs(village.plots or {}) do
        command("request", {targetHandle = plot.targetHandle}, "Pedir para visitar · Lote " .. plot.slot, "sun")
    end
    for _, visit in ipairs(village.visits or {}) do
        local id = visit.visitId
        local current = village.viewId == id and village.projection
        rows.label((if visit.role == "owner" then "Na sua casa" else "Sua visita") .. " · "
            .. (if visit.state == "active" then "Aceita" else "Aguardando"), 13, 30)
        if visit.role == "owner" then
            if visit.state == "pending" then command("approve", {visitId = id}, "Aceitar visita", "mint") end
            command("revoke", {visitId = id}, if visit.state == "pending" then "Recusar visita" else "Encerrar visita", "cream")
        else
            if visit.state == "active" then
                command("view", {visitId = id}, "Ver casa visitada", "sky")
                if current then
                    local projection = village.projection
                    rows.label((projection.displayName or "Gato da casa") .. " · Geração " .. projection.generation .. "\n"
                        .. View.appearance(projection.catAppearance), 13, 48)
                end
                if not current or not current.capabilities or current.capabilities.help then
                    command("help", {visitId = id}, "Ajudar com um cuidado", "mint")
                end
                command("react", {visitId = id, reaction = "wave"}, "Acenar", "cream")
                command("react", {visitId = id, reaction = "heart"}, "Enviar coração", "cream")
                command("react", {visitId = id, reaction = "cheer"}, "Comemorar", "cream")
            end
            command("leave", {visitId = id}, "Sair da visita", "cream")
        end
    end
end

function Pages.Premium(rows, ui, profile)
    rows.label("Cosméticos opcionais · sem bônus de jogo", 16, 46)
    if not ui.premiumItems or #ui.premiumItems == 0 then rows.label("Nenhum passe disponível agora.", 13, 38) end
    for _, item in ipairs(ui.premiumItems or {}) do
        local equipped = profile.cosmetic == item.itemId
        local owned = profile.entitlements and profile.entitlements[item.itemId]
        local label = item.label .. " · " .. (if equipped then "Em uso" elseif owned then "Equipar" else "Ver passe no Roblox")
        ui.register(rows.button(label, "lavender", function()
            ui.send("premium", {operation = if owned then "equip" else "prompt", itemId = item.itemId})
        end), not equipped)
    end
    ui.register(rows.button("Atualizar catálogo", "cream", function() ui.send("premium", {operation = "list"}) end))
end

return Pages
