-- Server-owned scenery only. Never replicate profile data or visit permissions
-- through Workspace. Walking through the village does not authorize a visit.
local World = {}
World.__index = World

function World.canInteract(owner, visitor)
    local players = game:GetService("Players")
    local chat = game:GetService("TextChatService")
    local first, second = owner.player, visitor.player
    if typeof(first) ~= "Instance" or not first:IsA("Player") or first.Parent ~= players
        or typeof(second) ~= "Instance" or not second:IsA("Player") or second.Parent ~= players
        or first.UserId ~= owner.userId or second.UserId ~= visitor.userId then
        return false
    end
    -- There is no Studio, API-error, or offline bypass. These targeted actions
    -- require the native friendship, parental-control and block policy.
    local source, target = first.UserId, second.UserId
    if source <= 0 or target <= 0 then return false end
    return first:IsFriendsWithAsync(target) == true
        and chat:CanUsersChatAsync(source, target) == true
        and table.find(chat:CanUsersDirectChatAsync(source, {target}), target) ~= nil
        and table.find(chat:CanUsersDirectChatAsync(target, {source}), source) ~= nil
        and first.Parent == players and second.Parent == players
end

function World.new()
    return setmetatable({_plots = {}, _residents = {}}, World)
end

local function part(model, name, position, size, tint)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.CanTouch = false
    p.Size = size
    p.Position = position
    p.Color = tint
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = model
    return p
end

local function makePark(root)
    part(root, "Village lawn", Vector3.new(0, 0, 0), Vector3.new(188, 2, 164), Color3.fromRGB(179, 213, 156))
    part(root, "Village path", Vector3.new(0, 1, 0), Vector3.new(18, 0.3, 164), Color3.fromRGB(231, 206, 171))
    part(root, "Meeting courtyard", Vector3.new(0, 1, 0), Vector3.new(66, 0.4, 30), Color3.fromRGB(242, 223, 184))
    for _, x in {-22, 22} do
        part(root, "Park bench", Vector3.new(x, 2, 8), Vector3.new(8, 2, 3), Color3.fromRGB(164, 116, 81))
    end
end

local function makePlot(root, slot)
    local plot = Instance.new("Model")
    plot.Name = "Village plot " .. tostring(slot)
    local side = if slot % 2 == 1 then -1 else 1
    local origin = Vector3.new(side * 55, 0, (math.floor((slot - 1) / 2) - 1.5) * 38)
    part(plot, "Porch path", origin + Vector3.new(-side * 22, 1, 0), Vector3.new(54, 0.3, 9), Color3.fromRGB(231, 206, 171))
    part(plot, "Garden", origin + Vector3.new(0, 1, 0), Vector3.new(38, 0.4, 31), Color3.fromRGB(207, 221, 168))
    local house = origin + Vector3.new(side * 8, 0, 0)
    part(plot, "Cottage exterior", house + Vector3.new(0, 6, 0), Vector3.new(15, 10, 17), Color3.fromRGB(255, 226, 184))
    part(plot, "Cottage roof", house + Vector3.new(0, 11.5, 0), Vector3.new(18, 2, 20), Color3.fromRGB(203, 137, 140))
    part(plot, "Porch", house + Vector3.new(-side * 9, 1.5, 0), Vector3.new(4, 1, 9), Color3.fromRGB(178, 131, 96))
    plot.Parent = root
    return {model = plot, arrival = CFrame.new(origin + Vector3.new(-side * 9, 4.5, 0))}
end

local function move(character, plot)
    if character and character.Parent then character:PivotTo(plot.arrival) end
end

function World:assign(session, slot)
    local player = session.player
    if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= game:GetService("Players") or self._plots[slot] then
        return false
    end
    if not self._root then
        local root = Instance.new("Folder")
        root.Name = "MiauBoomVillage"
        self._root = root
        makePark(root)
        root.Parent = game:GetService("Workspace")
    end
    local plot = makePlot(self._root, slot)
    self._plots[slot] = plot
    local resident = {destination = slot}
    self._residents[session] = resident
    resident.connection = player.CharacterAdded:Connect(function(character)
        if not character:WaitForChild("HumanoidRootPart", 5) then return end
        local destination = self._plots[resident.destination]
        if self._residents[session] == resident and player.Character == character and destination then
            move(character, destination)
        end
    end)
    move(player.Character, plot)
    return true
end

function World:visit(session, slot)
    local resident, plot = self._residents[session], self._plots[slot]
    if not resident or not plot or not plot.model.Parent then return false end
    resident.destination = slot
    move(session.player.Character, plot)
    return true
end

World.returnHome = World.visit

function World:release(session, slot)
    local resident = self._residents[session]
    -- An unsuccessful assignment must not destroy a different resident's plot.
    if resident then
        self._residents[session] = nil
        if resident.connection then resident.connection:Disconnect() end
        local plot = self._plots[slot]
        self._plots[slot] = nil
        if plot then plot.model:Destroy() end
    end
    if self._root and next(self._plots) == nil then
        self._root:Destroy()
        self._root = nil
    end
    return true
end

return World
