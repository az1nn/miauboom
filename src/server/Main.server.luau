local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local text = game:GetService("TextService")
local http = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local R = require(storage.Shared.Rules)
local Transport = require(storage.Shared.Transport)
local Inventory = require(storage.Shared.Inventory)
local Telemetry = require(script.Parent.Telemetry)
local Save = require(script.Parent.Save)
local CommandService = require(script.Parent.CommandService)
local FeatureFlags = require(storage.Shared.FeatureFlags)
local VisitService = require(script.Parent.VisitService)

local visitService = VisitService.new({flags = FeatureFlags})

local remote = Instance.new("RemoteEvent")
remote.Name = "CatAction"
local sessions = {}
local studio = RunService:IsStudio()
local store = if studio then nil else game:GetService("DataStoreService"):GetDataStore("MiauBoom_v1")
local pending = 0

local function send(pl, session, message, action, input)
    remote:FireClient(pl, session.profile, message, action, input)
end

local function save(pl, session)
    if not store or not session.profile or session.failed then return end
    while session.writing do task.wait() end
    if session.failed then return end
    session.writing = true
    local token = http:GenerateGUID(false)
    local snapshot = http:JSONDecode(http:JSONEncode(session.profile))
    local result = "unavailable"
    for attempt = 1, 3 do
        local ok, accepted, reason = pcall(Save.write, session, token, snapshot, os.time)
        if ok and accepted then
            result = "ok"
            session.telemetry:saveResult(result)
            session.writing = false
            return
        end
        if ok and reason == "CONFLICT" then
            result = "conflict"
            break
        end
        if attempt < 3 then task.wait(attempt) end
    end
    session.telemetry:saveResult(result)
    session.failed = true
    session.writing = false
    warn("Falha ou conflito de gravação", pl.UserId)
    if pl.Parent == Players then pl:Kick("Não foi possível sincronizar o progresso. Entre de novo.") end
end

local function join(pl)
    if sessions[pl] then return end
    local session = {last = -1, rename = -10, requests = {}, responses = {}}
    session.telemetry = Telemetry.new(function() end, os.clock)
    session.commandService = CommandService.new({
        rules = R,
        inventory = Inventory,
        clock = os.clock,
        telemetry = session.telemetry,
        visits = visitService,
        snapshot = function(profile) return profile end,
    })
    sessions[pl] = session
    if store then
        local ok, record, reason = pcall(Save.open, store, tostring(pl.UserId), R.new, R.migrate)
        if sessions[pl] ~= session then return end
        if not ok or not record then
            pl:Kick(if reason == "UNAVAILABLE" then "Não foi possível carregar a família. Tente novamente." else "Perfil incompatível. Atualize o jogo para continuar.")
            return
        end
        for key, value in record do session[key] = value end
    else
        session.profile = R.new()
        session.revision = 0
        session.commandRevision = 0
        session.persistedRevision = 0
        session.token = nil
    end
    R.migrate(session.profile)
    session.telemetry:ready()
    send(pl, session, "Cuide do gato até a casa explodir!")
end

local function leave(pl)
    local session = sessions[pl]
    if not session then return end
    sessions[pl] = nil
    pending += 1
    save(pl, session)
    pending -= 1
end

local function nameInput(action, input, generation)
    local command = Transport.parse(action, input, generation)
    return command and command.action == "name" and command.input or nil
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, pl in Players:GetPlayers() do task.spawn(join, pl) end
game:BindToClose(function()
    for pl in table.clone(sessions) do task.spawn(leave, pl) end
    while pending > 0 do task.wait() end
end)

remote.OnServerEvent:Connect(function(pl, action, input, generation)
    local session = sessions[pl]
    if not session then return end
    local name = nameInput(action, input, generation)
    if name ~= nil then
        local c = session.profile and session.profile.cat
        local now = os.clock()
        if not c or c.phase ~= "care" then return send(pl, session, "Nome indisponível.") end
        if type(name) ~= "string" or #name > 64 or not utf8.len(name) or utf8.len(name) > 14 or not name:find("%S") or name:find("%c") then
            return send(pl, session, "Use de 1 a 14 caracteres.")
        end
        if now - session.rename < 3 then return send(pl, session, "Espere 3 segundos.") end
        session.rename = now
        if studio then
            c.name = name
            return send(pl, session, "Nome local do teste.", "name", name)
        end
        local ok, filtered = pcall(function()
            return text:FilterStringAsync(name, pl.UserId):GetNonChatStringForUserAsync(pl.UserId)
        end)
        if sessions[pl] ~= session or session.profile.cat ~= c or c.phase ~= "care" or session.rename ~= now then return end
        if not ok or filtered == "" or filtered:find("#") then return send(pl, session, "Nome indisponível. Tente outro.") end
        c.name = filtered
        return send(pl, session, "Nome atualizado!", "name", filtered)
    end
    local response = session.commandService:handle(session, action, input, generation)
    if not response then return end
    local display = if response.status == "OK" then nil else response.reasonCode
    local commandAction = if type(action) == "table" then action.action or action.command else action
    send(pl, session, display, commandAction, if type(action) == "table" then action.input or action.value else input)
end)
remote.Parent = storage

if store then
    task.spawn(function()
        while task.wait(60) do
            for pl, session in sessions do task.spawn(save, pl, session) end
        end
    end)
end
while task.wait(5) do
    for pl, session in sessions do
        if session.profile and session.profile.cat.phase == "care" then
            R.tick(session.profile)
            send(pl, session)
        end
    end
end