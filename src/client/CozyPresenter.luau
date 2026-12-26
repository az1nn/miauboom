local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("CozyCatalog") else "../shared/CozyCatalog")

local Presenter = {}
Presenter.__index = Presenter

local function destroy(value)
    if type(value) == "table" then
        if type(value.Disconnect) == "function" then pcall(function() value:Disconnect() end) end
        if type(value.Destroy) == "function" then pcall(function() value:Destroy() end) end
    end
end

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
    }, Presenter)
end

function Presenter:_fallback(reason)
    self.state = "fallback"
    self.reason = reason
    self.ready = false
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

function Presenter:preload(keys)
    local requested = if type(keys) == "table" then keys else self.catalog.inventory()
    local urls = {}
    for _, key in requested do
        local resolved = self.catalog.resolve(key)
        if resolved and resolved.assetId then
            table.insert(urls, "rbxassetid://" .. tostring(resolved.assetId))
        end
    end
    -- No approved IDs is the normal V1 state. Keep the 3D room usable.
    if #urls == 0 then return self:_fallback("NO_APPROVED_ASSETS") end
    if not self.contentProvider or type(self.contentProvider.PreloadAsync) ~= "function" then
        return self:_fallback("CONTENT_PROVIDER_UNAVAILABLE")
    end

    self.state = "loading"
    self.reason = nil
    local started = os.clock()
    local ok, err = pcall(function()
        self.contentProvider:PreloadAsync(urls)
    end)
    if os.clock() - started > self.timeout then
        return self:_fallback("TIMEOUT")
    end
    if not ok then return self:_fallback("PRELOAD_ERROR:" .. tostring(err)) end
    self.state = "ready"
    self.ready = true
    self.reason = nil
    return self:status()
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
    for _, connection in self.connections do destroy(connection) end
    for _, instance in self.instances do destroy(instance) end
    table.clear(self.connections)
    table.clear(self.instances)
    self.ready = false
    if self.state ~= "fallback" then self.state = "cleaned" end
    return self:status()
end

return Presenter
