local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local text = game:GetService("TextService")
local R = require(storage.Shared.Rules)
local Transport = require(storage.Shared.Transport)
local Inventory = require(storage.Shared.Inventory)
local Telemetry = require(script.Parent.Telemetry)
local remote = Instance.new("RemoteEvent")
remote.Name = "CatAction"
local sessions = {}
local function send(pl, s, msg, action, i)
    remote:FireClient(pl, s.profile, msg, action, i)
end
local Save = require(script.Parent.Save)
local http = game:GetService("HttpService")
local studio = game:GetService("RunService"):IsStudio()
local store = if studio then nil else game:GetService("DataStoreService"):GetDataStore("MiauBoom_v1")
local pending = 0
local function save(pl, s)
    if not store or not s.profile or s.failed then
        return
    end
    while s.writing do
        task.wait()
    end
    if s.failed then
        return
    end
    s.writing = true
    local token = http:GenerateGUID(false)
    local snapshot = http:JSONDecode(http:JSONEncode(s.profile))
    local result = "unavailable"
    for attempt = 1, 3 do
        local ok, accepted = pcall(Save.write, s, token, snapshot)
        if ok and accepted then
            result = "ok"
            s.telemetry:saveResult(result)
            s.writing = false
            return
        end
        if ok then
            result = "conflict"
            break
        end
        if attempt < 3 then
            task.wait(attempt)
        end
    end
    s.telemetry:saveResult(result)
    s.failed = true
    s.writing = false
    warn("Falha ou conflito de gravação", pl.UserId)
    if pl.Parent == Players then
        pl:Kick("Não foi possível sincronizar o progresso. Entre de novo.")
    end
end
local function join(pl)
    if sessions[pl] then
        return
    end
    local s = { last = -1, rename = -10, requests = {} }
    s.telemetry = Telemetry.new(function() end, os.clock)
    sessions[pl] = s
    if store then
        local ok, record = pcall(Save.open, store, tostring(pl.UserId), R.new)
        if sessions[pl] ~= s then
            return
        end
        if not ok then
            pl:Kick("Não foi possível carregar a família. Tente novamente.")
            return
        end
        for k, v in record do
            s[k] = v
        end
        R.migrate(s.profile)
    else
        s.profile = R.new()
    end
    if s.telemetry then
        s.telemetry:ready()
    end
    if s.waiting then
        send(pl, s, "Cuide do gato até a casa explodir!")
    end
end
local function leave(pl)
    local s = sessions[pl]
    if not s then
        return
    end
    sessions[pl] = nil
    pending += 1
    save(pl, s)
    pending -= 1
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, pl in Players:GetPlayers() do
    task.spawn(join, pl)
end
game:BindToClose(function()
    for pl in table.clone(sessions) do
        task.spawn(leave, pl)
    end
    while pending > 0 do
        task.wait()
    end
end)
remote.OnServerEvent:Connect(function(pl, action, i, generation)
    local s = sessions[pl]
    if not s then
        return
    end
    local command, requestId = Transport.parse(action, i, generation)
    if not command then
        if s.telemetry then s.telemetry:rejected(requestId) end
        return
    end
    action, i, generation = command.action, command.input, command.generation
    if requestId and Transport.seen(s, requestId) then
        return
    end
    if not s.profile then
        if action == "sync" then
            s.waiting = true
        end
        return
    end
    local now = os.clock()
    if now - s.last < 0.18 then
        return
    end
    s.last = now
    local p = s.profile
    local c = p.cat
    if action == "sync" then
        return send(pl, s, "Cuide do gato até a casa explodir!")
    end
    if generation ~= c.generation then
        return send(pl, s)
    end
    if action == "name" and c.phase == "care" then
        if
            type(i) ~= "string"
            or #i > 64
            or not utf8.len(i)
            or utf8.len(i) > 14
            or not i:find("%S")
            or i:find("%c")
        then
            return send(pl, s, "Use de 1 a 14 caracteres.")
        end
        if now - s.rename < 3 then
            return send(pl, s, "Espere 3 segundos.")
        end
        s.rename = now
        if studio then
            c.name = i
            return send(pl, s, "Nome local do teste.")
        end
        local ok, name = pcall(function()
            return text:FilterStringAsync(i, pl.UserId):GetNonChatStringForUserAsync(pl.UserId)
        end)
        if sessions[pl] ~= s or p.cat ~= c or c.phase ~= "care" or s.rename ~= now then
            return
        end
        if not ok or name == "" or name:find("#") then
            return send(pl, s, "Nome indisponível. Tente outro.")
        end
        c.name = name
        return send(pl, s, "Nome atualizado!")
    end
    local ok, msg
    if action == "place" then
        if type(i) ~= "table" then
            ok, msg = false, "INVALID_INPUT"
        else
            ok, msg = Inventory.place(p, i.slot, i.itemId)
        end
    else
        ok, msg = R.apply(p, action, i)
    end
    if ok then
        if action == "care" then
            s.telemetry:care(i)
            if type(msg) == "string" and msg:find("BOOM", 1, true) then
                s.telemetry:boom("boom_started")
            end
        elseif action == "pick" then
            s.telemetry:heir()
            s.telemetry:boom("boom_completed")
        end
        send(pl, s, msg, action, i)
    else
        s.telemetry:rejected(if msg == "Ação inválida." then "INVALID_INPUT" else "NOT_ELIGIBLE")
        send(pl, s, msg)
    end
    return
end)
remote.Parent = storage
if store then
    task.spawn(function()
        while task.wait(60) do
            for pl, s in sessions do
                task.spawn(save, pl, s)
            end
        end
    end)
end
while task.wait(5) do
    for pl, s in sessions do
        if s.profile and s.profile.cat.phase == "care" then
            R.tick(s.profile)
            send(pl, s)
        end
    end
end
