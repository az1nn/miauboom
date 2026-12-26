local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("CozyCatalog") else "../shared/CozyCatalog")

local Presenter = {}
Presenter.__index = Presenter

local function createImage()
    return Instance.new("ImageLabel")
end

local function destroyImage(request)
    local image = request.image
    if image then
        request.image = nil
        image:Destroy()
    end
end

function Presenter.new(options)
    local config = if type(options) == "table" then options else {}
    return setmetatable({
        catalog = config.catalog or Catalog,
        contentProvider = config.contentProvider,
        createImage = config.createImage or createImage,
        timeout = if type(config.timeout) == "number" and config.timeout > 0 then config.timeout else 5,
        instances = {},
        connections = {},
        state = "fallback",
        reason = "NOT_CONFIGURED",
        ready = false,
        assets = {},
    }, Presenter)
end

function Presenter:status()
    return {
        state = self.state,
        reason = self.reason,
        ready = self.ready,
        fallback = self.state == "fallback",
        details = self.details,
    }
end

function Presenter:get(key)
    return self.assets[key]
end

function Presenter:_prepare(keys)
    local load = {requests = {}, byUrl = {}, assets = {}, results = {}}
    local requested = keys or self.catalog.keys or (type(self.catalog.inventory) == "function" and self.catalog.inventory())
    for _, key in requested or {} do
        local resolved = self.catalog.resolve(key)
        if resolved then
            local atlas = resolved.sheet or key
            if resolved.assetId then
                local id = string.format("%.0f", resolved.assetId)
                local url = "rbxassetid://" .. id
                local request = load.byUrl[url]
                if not request then
                    request = {url = url}
                    load.byUrl[url] = request
                    load.requests[#load.requests + 1] = request
                end
                load.assets[key] = {url = url, crop = resolved.crop}
                load.results[atlas .. "[" .. id .. "]"] = request
            else
                load.results[atlas .. "[none]"] = false
            end
        end
    end
    if #load.requests == 0 then return load, "NO_APPROVED_ASSETS" end
    if not self.contentProvider then return load, "CONTENT_PROVIDER_UNAVAILABLE" end
    return load
end

function Presenter:_finish(load, reason)
    local assets, details
    if load then
        assets = load.assets
        for key, asset in assets do
            if load.byUrl[asset.url].status ~= "Success" then assets[key] = nil end
        end
        local entries, unavailable, errored = {}, false, false
        for asset, request in load.results do
            local result = if not request then "Missing" elseif request.status then request.status
                elseif reason == "TIMEOUT" then "TimedOut" else "ProviderUnavailable"
            entries[#entries + 1] = asset .. "=" .. result
            unavailable = unavailable or result ~= "Success"
            errored = errored or result == "Error"
        end
        if #entries > 0 then
            table.sort(entries)
            details = table.concat(entries, "; ")
        end
        if not reason and unavailable then
            reason = if errored and next(assets) == nil then "PRELOAD_ERROR" else "ASSET_UNAVAILABLE"
        end
    end
    self.assets = assets or {}
    self.ready = next(self.assets) ~= nil
    self.state = if self.ready then "ready" else "fallback"
    self.reason, self.details = reason, details
    return self:status()
end

function Presenter:_cancelLoad()
    local load = self.load
    self.load = nil
    if load then
        for _, request in load.requests do destroyImage(request) end
    end
end

function Presenter:_fetch(request)
    local ok = pcall(function()
        -- An unattached ImageLabel exposes exactly one content property to preload.
        -- The callback address can differ from the URL assigned to that property.
        local image = self.createImage()
        request.image = image
        image.Image = request.url
        self.contentProvider:PreloadAsync({image}, function(_, status)
            if request.image == image and request.status ~= "Success" then request.status = status.Name end
        end)
    end)
    destroyImage(request)
    if not request.status then request.status = if ok then "NoCallback" else "Error" end
end

function Presenter:preload(keys)
    self:_cancelLoad()
    local load, reason = self:_prepare(keys)
    self.load = load
    if not reason then
        for _, request in load.requests do
            self:_fetch(request)
            if self.load ~= load then return self:status() end
        end
    end
    self:_cancelLoad()
    return self:_finish(load, reason)
end

-- The rendering thread never waits. A late fetch cannot replace confirmed
-- assets or mount resources after the deadline or screen teardown.
function Presenter:start(enabled, spawn, delay, onComplete)
    self:_cancelLoad()
    if not enabled then
        onComplete(self:_finish(nil, "DISABLED"))
        return
    end
    self.state, self.reason, self.ready, self.assets, self.details = "loading", nil, false, {}, nil
    local load, reason = self:_prepare()
    self.load = load
    local function complete(result)
        if self.load ~= load then return end
        self:_cancelLoad()
        onComplete(self:_finish(load, result))
    end
    if reason then
        spawn(function() complete(reason) end)
        return
    end
    delay(self.timeout, function() complete("TIMEOUT") end)
    local remaining = #load.requests
    for _, request in load.requests do
        spawn(function()
            if self.load ~= load then return end
            self:_fetch(request)
            if self.load ~= load then return end
            remaining -= 1
            if remaining == 0 then complete() end
        end)
    end
end

function Presenter:track(instance)
    if instance ~= nil then table.insert(self.instances, instance) end
    return instance
end

function Presenter:connect(connection)
    if connection ~= nil then table.insert(self.connections, connection) end
    return connection
end

function Presenter:cleanup()
    self:_cancelLoad()
    for _, connection in self.connections do connection:Disconnect() end
    for _, instance in self.instances do instance:Destroy() end
    table.clear(self.connections)
    table.clear(self.instances)
    table.clear(self.assets)
    self.ready = false
    if self.state ~= "fallback" then self.state = "cleaned" end
    return self:status()
end

return Presenter
