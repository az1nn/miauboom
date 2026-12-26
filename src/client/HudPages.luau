local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local R = require(shared:WaitForChild("Rules"))
local Inventory = require(shared:WaitForChild("Inventory"))
local Skill = require(shared:WaitForChild("SkillCatalog"))
local Traits = require(shared:WaitForChild("TraitCatalog"))
local Localization = require(shared:WaitForChild("Localization"))
local View = require(script.Parent:WaitForChild("ClientView"))
local W = require(script.Parent:WaitForChild("HudWidgets"))

local Pages = {}

function Pages.Menu(rows, ui, profile)
    local function open(page, text)
        rows.button(text, "cream", function() ui.open(page) end)
    end
    if profile.cat.phase == "care" then
        open("Cat", "Meu gato")
        open("Home", "Casa e loja")
        open("Album", "Álbum da família")
    end
    open("Settings", "Acessibilidade e tutorial")
    if profile.cat.phase == "care" then
        if ui.features.visits then open("Village", "Vila e visitas") end
        if ui.features.premiumCosmetics then open("Premium", "Cosméticos opcionais") end
    end
end

function Pages.Cat(rows, ui, profile)
    local c = profile.cat
    local add = rows.columns(48)
    local name = add(W.textBox(nil, "Novo nome do gato"), 0.65)
    name.Name, name.Selectable = "CatName", true
    ui.nameInput = name
    local function rename()
        if name.Text:find("%S") then ui.send("name", name.Text)
        else ui.say("Escreva um nome para o gatinho.") end
    end
    local renameButton = add(W.button(nil, "Nomear", "sun", rename), 0.35)
    name.FocusLost:Connect(function(enterPressed)
        if enterPressed and renameButton.Interactable then rename() end
    end)
    ui.register(renameButton)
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
        rows.label("Prévia: " .. title .. "\nNada é salvo até aplicar.", 14, 40)
        local add = rows.columns(46)
        add(W.button(nil, "Cancelar prévia", "cream", ui.cancelPreview), 0.5)
        local owned = input.slot == "reset" or inventory.owned[input.itemId] == true
        ui.register(add(W.button(nil, if owned then "Aplicar" else "Adquira para aplicar", "mint", function()
            ui.send("place", input)
        end), 0.5), owned)
        return
    end
    rows.label(profile.coins .. " moedas · móveis permanentes", 15, 36)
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
    rows.label("Toque nas imagens da cena. No teclado: 1–6 para cuidar, 7 para carinho, Tab para navegar, Enter ou Espaço para ativar.", 13, 68)
end

function Pages.VisitScene(rows, ui)
    local projection = ui.village.projection
    rows.label((projection.displayName or "Gato da casa") .. " · Geração " .. projection.generation .. "\n"
        .. View.appearance(projection.catAppearance), 13, 48)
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
