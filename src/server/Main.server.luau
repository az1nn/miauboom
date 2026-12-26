local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local text = game:GetService("TextService")
local http = game:GetService("HttpService")
local studio = game:GetService("RunService"):IsStudio()
local shared = storage:WaitForChild("Shared")
local Rules = require(shared.Rules)
local Inventory = require(shared.Inventory)
local CareConfig = require(shared.CareConfig)
local FeatureFlags = require(shared.FeatureFlags)
local RuntimeFeatures = require(shared.RuntimeFeatures)
local Save = require(script.Parent.Save)
local SessionWriter = require(script.Parent.SessionWriter)
local CommandService = require(script.Parent.CommandService)
local NameService = require(script.Parent.NameService)
local Telemetry = require(script.Parent.Telemetry)
local RobloxAnalytics = require(script.Parent.RobloxAnalytics)
local VisitService = require(script.Parent.VisitService)
local RobloxVillageWorld = require(script.Parent.RobloxVillageWorld)
local PremiumService = require(script.Parent.PremiumService)

local store = if studio then nil else game:GetService("DataStoreService"):GetDataStore("MiauBoom_v1")
local analytics = if studio then nil else game:GetService("AnalyticsService")
local remote = Instance.new("RemoteEvent")
remote.Name = "CatAction"
local sessions = {}
local pending, shuttingDown = 0, false
-- Studio rehearses social and Cozy fallback paths without changing release flags.
local runtimeFlags = RuntimeFeatures.resolve(FeatureFlags, studio)
local features = {
    visits = runtimeFlags.visits,
    premiumCosmetics = runtimeFlags.premiumCosmetics,
    cozyAssets = runtimeFlags.cozyAssets,
}

local function guid()
    return http:GenerateGUID(false)
end

local function resolveSession(player)
    local session = sessions[player]
    return if session and session.profile and not session.failed and not session.closing then session else nil
end

local messages = {
    INVALID_INPUT = "Essa ação não é válida.",
    STALE_GENERATION = "A geração mudou. Confira o novo gato.",
    STALE_REVISION = "O estado mudou. Confira os dados e tente de novo.",
    INVALID_PHASE = "Conclua a escolha do filhote primeiro.",
    NOT_ELIGIBLE = "Esse cuidado ou item não está disponível agora.",
    NOT_AUTHORIZED = "Essa ação não está disponível.",
    INSUFFICIENT_FUNDS = "Faltam moedas. Cuide do gatinho!",
    NOT_OWNED = "A família ainda não tem esse item.",
    RATE_LIMITED = "Um instante antes de tentar de novo.",
    UNAVAILABLE = "Indisponível. Tente novamente.",
    CONFLICT = "Essa ação já foi resolvida.",
}

local function ownerView(profile)
    local cat, bag, family = profile.cat, profile.inventory, profile.family
    return {
        coins = profile.coins,
        cat = {
            name = if studio then cat.name else cat.filteredName or "Mimo",
            catId = cat.catId, parentId = cat.parentId, generation = cat.generation,
            stats = cat.stats, semanticStats = cat.semanticStats, coat = cat.coat, traits = cat.traits,
            personalityId = cat.personalityId, xp = cat.xp, stage = cat.stage, needs = cat.needs,
            pee = cat.pee, poop = cat.poop, phase = cat.phase, points = cat.points,
            skills = cat.skills, skillIds = cat.skillIds, gifts = cat.gifts,
            boomId = cat.boomId, boomOptions = cat.boomOptions, careCount = cat.careCount,
        },
        owned = profile.owned,
        inventory = {owned = bag.owned, layout = bag.layout, layoutRevision = bag.layoutRevision},
        family = {lineage = family.lineage, lineageSummary = family.lineageSummary, discoveredTraitIds = family.discoveredTraitIds},
        ftue = profile.ftue, preferences = profile.preferences,
        entitlements = profile.entitlements, cosmetic = profile.cosmetic,
    }
end

local function send(session, response, action, message)
    local player = session.player
    if resolveSession(player) ~= session or session.committing then return end
    response = response or {generation = session.profile.cat.generation, revision = session.commandRevision}
    local accepted = response.status == "OK" and not response.replay
    remote:FireClient(player, ownerView(session.profile), message or response.message or messages[response.reasonCode],
        action or (if accepted then response.action else nil), if accepted then response.careIndex else nil, response, features)
end

local writer = SessionWriter.new(Save, guid, task.wait, os.time)
local function syncFailure(session)
    if session.failed and not session.closing and sessions[session.player] == session then
        session.player:Kick("Não foi possível sincronizar o progresso. Entre de novo.")
    end
end

local village = VisitService.new({
    flags = runtimeFlags,
    clock = os.clock,
    newHandle = guid,
    world = if runtimeFlags.visits then RobloxVillageWorld.new() else nil,
    canInteract = RobloxVillageWorld.canInteract,
    send = function(session, result)
        send(session, {generation = session.profile.cat.generation, revision = session.commandRevision, result = result}, "visit")
    end,
    onReward = function(session, role)
        if role == "owner" then
            session.commandRevision += 1
            session.revision = session.commandRevision
            send(session)
        end
    end,
})

local premium = PremiumService.new({
    flags = runtimeFlags,
    marketplace = game:GetService("MarketplaceService"),
    resolveSession = resolveSession,
    resolveReceiptSession = function(userId)
        local player = Players:GetPlayerByUserId(userId)
        return player and resolveSession(player) or nil
    end,
    persist = function(session, candidate)
        if resolveSession(session.player) ~= session or session.committing or session.premiumWriting then return false, "UNAVAILABLE" end
        session.premiumWriting = true
        local ok, result = writer:persist(session, candidate)
        session.premiumWriting = false
        if not ok then syncFailure(session) end
        return ok, result
    end,
    notify = function(_, session, reason)
        if reason == "GRANTED" then
            session.commandRevision += 1
            session.revision = session.commandRevision
            session.telemetry:purchase()
        end
        send(session, nil, "premium", messages[reason])
    end,
})

local names = NameService.new(function(session, name)
    return text:FilterStringAsync(name, session.userId):GetNonChatStringForUserAsync(session.userId)
end, function(session)
    return resolveSession(session.player) == session
end, os.clock, studio)

local commands = CommandService.new({
    rules = Rules, inventory = Inventory, visits = village, premium = premium, names = names,
    persist = if store then function(session)
        session.committing = true
        local ok, result = writer:persist(session)
        session.committing = false
        if not ok then syncFailure(session) end
        return ok, result
    end else nil,
})

local function join(player)
    if sessions[player] or shuttingDown then return end
    local session = {player = player, userId = player.UserId, sessionId = guid()}
    sessions[player] = session
    local sink = analytics and RobloxAnalytics.sink(analytics, player, game.PlaceVersion, Enum.AnalyticsCustomFieldKeys)
    session.telemetry = Telemetry.new(sink, os.clock, task.defer)
    if store then
        local record, reason = Save.open(store, tostring(player.UserId), Rules.new, Rules.migrate)
        if sessions[player] ~= session then return end
        if not record then
            session.failed = true
            player:Kick(if reason == "UNAVAILABLE" then "Não foi possível carregar a família. Tente novamente." else "Perfil incompatível. Atualize o jogo para continuar.")
            return
        end
        for key, value in record do session[key] = value end
    else
        local id = guid()
        session.profile = Rules.migrate(Rules.new(id), id)
        session.revision, session.commandRevision = 0, 0
    end
    village:join(session)
    session.telemetry:ready()
    send(session, nil, nil, "Cuide do gato até a casa explodir!")
    task.defer(function() premium:reconcile(player) end)
end

local function leave(player)
    local session = sessions[player]
    if not session then return end
    sessions[player] = nil
    session.closing = true
    pending += 1
    village:leave(session)
    if session.profile and store then writer:persist(session) end
    pending -= 1
end

premium:bind()
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, player in Players:GetPlayers() do task.spawn(join, player) end
game:BindToClose(function()
    shuttingDown = true
    for player in table.clone(sessions) do task.spawn(leave, player) end
    while pending > 0 do task.wait() end
end)

remote.OnServerEvent:Connect(function(player, envelope, input, generation)
    local session = resolveSession(player)
    if not session or session.committing or session.premiumWriting then return end
    local response = commands:handle(session, envelope, input, generation)
    if not response then return end
    send(session, response)
    if runtimeFlags.visits and response.startedBoom then task.defer(function() village:ownerBoom(session) end) end
end)
remote.Parent = storage

if store then
    task.spawn(function()
        while task.wait(60) do
            for _, session in sessions do
                if session.profile and not session.writing and not session.committing and not session.premiumWriting then
                    task.spawn(function()
                        if not writer:persist(session) then syncFailure(session) end
                    end)
                end
            end
        end
    end)
end

while task.wait(CareConfig.tickSeconds) do
    village:sweep()
    for _, session in sessions do
        if session.profile and not session.failed and not session.committing and not session.premiumWriting then
            if session.profile.cat.phase == "care" then
                Rules.tick(session.profile)
                send(session)
            end
        end
    end
end
