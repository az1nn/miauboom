local Cozy = require("../src/shared/CozyCatalog")
local Presenter = require("../src/client/CozyPresenter")

local valid, reason = Cozy.validateManifest()
assert(valid, reason)
assert(#Cozy.inventory() == 15)
local copy = Cozy.inventory()
copy[1] = "changed.png"
assert(Cozy.files[1] == "quarto.png")

local imported = Cozy.resolve("laranja")
assert(imported and imported.assetId and imported.sheet == "gatos" and imported.crop)
local action = Cozy.resolve("comida")
assert(action and action.assetId and action.sheet == "acoes" and action.crop)
local room = Cozy.resolve("quarto")
assert(room and room.assetId and room.crop == nil)
assert(Cozy.resolve("not-a-sprite") == nil)
assert(not Cozy.validateAssetId(0) and not Cozy.validateAssetId(123))

local noIdCatalog = {
    inventory = function() return {"laranja", "comida"} end,
    resolve = function(key) return {fallback = "3d", sheet = Cozy.atlas[key].sheet} end,
}
local presenter = Presenter.new({catalog = noIdCatalog})
local initial = presenter:status()
assert(initial.fallback and initial.reason == "NOT_CONFIGURED" and initial.details == nil)
local noIds = presenter:preload()
assert(noIds.fallback and noIds.reason == "NO_APPROVED_ASSETS")
assert(noIds.details == "acoes[none]=Missing; gatos[none]=Missing")

local roomUrl = "rbxassetid://113875577604914"
local catUrl = "rbxassetid://126565124649473"
local actionUrl = "rbxassetid://77043415733797"
local allSuccess = "acoes[77043415733797]=Success; gatos[126565124649473]=Success; quarto[113875577604914]=Success"

local function fixture(fetch)
    local images, requests = {}, {}
    local art = Presenter.new({
        timeout = 5,
        createImage = function()
            local image = {
                destroyed = 0,
                Destroy = function(self) self.destroyed += 1 end,
            }
            images[#images + 1] = image
            return image
        end,
        contentProvider = {
            PreloadAsync = function(_, batch, callback)
                local image = batch[1]
                assert(#batch == 1 and table.find(images, image) and image.destroyed == 0)
                requests[#requests + 1] = image.Image
                fetch(image.Image, callback)
            end,
        },
    })
    return art, images, requests
end

local function success(url, callback)
    local normalized = "https://assetdelivery.roblox.com/v1/asset/?id=" .. string.match(url, "%d+$")
    callback(normalized, {Name = "Success"})
end

local function assertDestroyed(images)
    for _, image in images do assert(image.destroyed == 1) end
end

local loaded, labels, calls = fixture(success)
local ready = loaded:preload({"quarto", "cinza", "creme", "coco"})
assert(ready.ready and ready.state == "ready" and ready.reason == nil and ready.details == allSuccess)
assert(#calls == 3 and calls[1] == roomUrl and calls[2] == catUrl and calls[3] == actionUrl)
local roomAsset = loaded:get("quarto")
assert(roomAsset.url == roomUrl and roomAsset.crop == nil and loaded:get("comida") == nil)
assertDestroyed(labels)
loaded:start(false, nil, nil, function(status)
    assert(status.fallback and status.reason == "DISABLED" and status.details == nil)
end)
assert(loaded:get("quarto") == nil)

local atlas, atlasLabels, atlasCalls = fixture(success)
atlas:preload()
assert(#atlasCalls == 3)
assertDestroyed(atlasLabels)

-- Project a square clipping viewport back onto the full texture, including a
-- downsampled size with a rounded height. Each sprite must show only its cell.
local textureSizes = {{1024, 683}, {1536, 1024}}
for url, keys in {
    [catUrl] = {"laranja", "cinza", "creme", "sono", "salto", "feliz"},
    [actionUrl] = {"comida", "agua", "brincar", "dormir", "xixi", "coco"},
} do
    for index, key in keys do
        local asset = atlas:get(key)
        assert(asset and asset.url == url and asset.crop, key)
        local crop = asset.crop
        local column, row = (index - 1) % 3, math.floor((index - 1) / 3)
        for _, texture in textureSizes do
            local width, height = texture[1], texture[2]
            local left, right = (-crop.x / crop.width) * width, ((1 - crop.x) / crop.width) * width
            local top, bottom = (-crop.y / crop.height) * height, ((1 - crop.y) / crop.height) * height
            assert(left == (column / 3) * width and right == ((column + 1) / 3) * width, key .. " horizontal crop")
            assert(top == (row / 2) * height and bottom == ((row + 1) / 2) * height, key .. " vertical crop")
        end
    end
end

local unavailable = Presenter.new():preload({"comida"})
assert(unavailable.fallback and unavailable.reason == "CONTENT_PROVIDER_UNAVAILABLE")
assert(unavailable.details == "acoes[77043415733797]=ProviderUnavailable")

local noCallback, unconfirmed, unconfirmedCalls = fixture(function() end)
local unknown = noCallback:preload({"quarto"})
assert(unknown.fallback and unknown.reason == "ASSET_UNAVAILABLE")
assert(unknown.details == "quarto[113875577604914]=NoCallback")
assert(unconfirmedCalls[1] == roomUrl and noCallback:get("quarto") == nil)
assertDestroyed(unconfirmed)

local function schedule(art)
    local workers, completions, expire = {}, {}, nil
    art:start(true, function(run)
        workers[#workers + 1] = coroutine.create(run)
    end, function(seconds, run)
        assert(seconds == 5)
        expire = run
    end, function(status)
        completions[#completions + 1] = status
    end)
    return workers, completions, expire
end

local function resume(worker)
    local ok, failure = coroutine.resume(worker)
    assert(ok, failure)
end

local partial, partialImages = fixture(function(url, callback)
    if url == roomUrl then error("provider error") end
    if url == catUrl then return end
    success(url, callback)
end)
local partialWorkers, partialCompletions, partialDeadline = schedule(partial)
for _, worker in partialWorkers do resume(worker) end
assert(#partialCompletions == 1)
local partialStatus = partialCompletions[1]
assert(partialStatus.ready and partialStatus.reason == "ASSET_UNAVAILABLE")
assert(partialStatus.details == "acoes[77043415733797]=Success; gatos[126565124649473]=NoCallback; quarto[113875577604914]=Error")
assert(partial:get("comida").url == actionUrl and partial:get("quarto") == nil and partial:get("laranja") == nil)
assertDestroyed(partialImages)
partialDeadline()
assert(#partialCompletions == 1)

local timed, timedLabels, timedCalls = fixture(function(url, callback)
    if url == roomUrl then
        coroutine.yield()
        success(url, callback)
    elseif url == catUrl then
        success(url, callback)
        coroutine.yield()
    else
        callback(url, {Name = "Failure"})
    end
end)
local timedWorkers, timedCompletions, deadline = schedule(timed)
assert(#timedCalls == 0 and #timedCompletions == 0 and timed:status().state == "loading")
for _, worker in timedWorkers do resume(worker) end
assert(#timedCalls == 3 and #timedCompletions == 0 and timed:get("laranja") == nil)
assert(timedLabels[1].destroyed == 0 and timedLabels[2].destroyed == 0 and timedLabels[3].destroyed == 1)
deadline()
assert(#timedCompletions == 1)
local timedStatus = timedCompletions[1]
assert(timedStatus.ready and timedStatus.reason == "TIMEOUT")
assert(timedStatus.details == "acoes[77043415733797]=Failure; gatos[126565124649473]=Success; quarto[113875577604914]=TimedOut")
assert(timed:get("laranja").url == catUrl and timed:get("quarto") == nil and timed:get("comida") == nil)
resume(timedWorkers[1])
resume(timedWorkers[2])
assert(#timedCompletions == 1 and timed:status().details == timedStatus.details and timed:get("quarto") == nil)
assertDestroyed(timedLabels)

local removed, pendingLabels, pendingCalls = fixture(function(url, callback)
    coroutine.yield()
    success(url, callback)
end)
local destroyed, disconnected = 0, 0
removed:track({Destroy = function() destroyed += 1 end})
removed:connect({Disconnect = function() disconnected += 1 end})
local pending, removedCompletions, removedDeadline = schedule(removed)
resume(pending[1])
local cleaned = removed:cleanup()
assert(cleaned.state == "cleaned" and destroyed == 1 and disconnected == 1 and not cleaned.ready)
assert(#pendingLabels == 1 and pendingLabels[1].destroyed == 1)
removedDeadline()
for _, worker in pending do resume(worker) end
assert(#pendingCalls == 1 and #removedCompletions == 0 and removed:get("quarto") == nil)
assertDestroyed(pendingLabels)
print("PASS: Cozy manifest, atlas preload, fallback and cleanup")
