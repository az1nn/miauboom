local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("CozyCatalog") else "../shared/CozyCatalog")

local Presenter = {}
Presenter.__index = Presenter


function Presenter.new(options)
    local config = if type(options) == "table" then options else {}
    return setmetatable({
        catalog = config.catalog or Catalog,
        contentProvider = config.contentProvider,
        timeout = if type(config.timeout) == "number" and config.timeout > 0 then config.timeout else 5,
        instances = {},
        connections = {},
        state = "fallback",
        reason = "NOT_CONFIGURED",
        ready = false,
        assets = {},
        ticket = 0,
    }, Presenter)
end

function Presenter:_finish(assets, reason)
    self.assets = assets or {}
    self.ready = next(self.assets) ~= nil
    self.state = if self.ready then "ready" else "fallback"
    self.reason = reason
    return self:status()
end

function Presenter:status()
    return {
        state = self.state,
        reason = self.reason,
        ready = self.ready,
        fallback = self.state == "fallback",
    }
end

function Presenter:get(key)
    return self.assets[key]
end

function Presenter:_load(keys)
    local urls, seen, resolvedByKey = {}, {}, {}
    local requested = keys or self.catalog.keys or (type(self.catalog.inventory) == "function" and self.catalog.inventory())
    for _, key in requested or {} do
        local resolved = self.catalog.resolve(key)
        if resolved and resolved.assetId then
            local url = "rbxassetid://" .. tostring(resolved.assetId)
            if not seen[url] then
                seen[url] = true
                urls[#urls + 1] = url
            end
            resolvedByKey[key] = {url = url, x = resolved.x, y = resolved.y, rectSize = resolved.rectSize}
        end
    end
    if #urls == 0 then return nil, "NO_APPROVED_ASSETS" end
    if not self.contentProvider then return nil, "CONTENT_PROVIDER_UNAVAILABLE" end

    local successful, callbackSeen = {}, false
    local ok = pcall(function()
        self.contentProvider:PreloadAsync(urls, function(url, status)
            callbackSeen = true
            if status.Name == "Success" then successful[url] = true end
        end)
    end)
    if not ok then return nil, "PRELOAD_ERROR" end
    if not callbackSeen then
        for _, url in urls do successful[url] = true end
    end
    local assets, partial = {}, false
    for key, asset in resolvedByKey do
        if successful[asset.url] then assets[key] = asset else partial = true end
    end
    return assets, if partial then "ASSET_UNAVAILABLE" else nil
end

function Presenter:preload(keys)
    return self:_finish(self:_load(keys))
end

-- The rendering thread never waits. A late fetch cannot replace the fallback
-- after the deadline or mount resources after the screen has been torn down.
function Presenter:start(enabled, spawn, delay, onComplete)
    self.ticket += 1
    local ticket = self.ticket
    if not enabled then
        onComplete(self:_finish(nil, "DISABLED"))
        return
    end
    self.state, self.reason, self.ready, self.assets = "loading", nil, false, {}
    local function complete(assets, reason)
        if self.ticket ~= ticket then return end
        self.ticket += 1
        onComplete(self:_finish(assets, reason))
    end
    delay(self.timeout, function() complete(nil, "TIMEOUT") end)
    spawn(function() complete(self:_load()) end)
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
    self.ticket += 1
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
