local Cozy = require("../src/shared/CozyCatalog")
local Presenter = require("../src/client/CozyPresenter")

local valid, reason = Cozy.validateManifest()
assert(valid, reason)
assert(#Cozy.inventory() == 15)
local copy = Cozy.inventory()
copy[1] = "changed.png"
assert(Cozy.files[1] == "quarto.png")

local fallback = Cozy.resolve("laranja")
assert(fallback and fallback.fallback == "3d" and fallback.assetId == nil)
assert(Cozy.resolve("not-a-sprite") == nil)
assert(not Cozy.validateAssetId(0) and not Cozy.validateAssetId(123))

local presenter = Presenter.new({catalog = Cozy})
local initial = presenter:status()
assert(initial.fallback and initial.reason == "NOT_CONFIGURED")
local noIds = presenter:preload({"laranja", "comida"})
assert(noIds.fallback and noIds.reason == "NO_APPROVED_ASSETS")

local fakeCatalog = {
    inventory = function() return {"laranja"} end,
    resolve = function() return {assetId = 42} end,
}
local calls = 0
local fakeProvider = {
    PreloadAsync = function(_, urls)
        calls += 1
        assert(#urls == 1 and urls[1] == "rbxassetid://42")
    end,
}
local loaded = Presenter.new({catalog = fakeCatalog, contentProvider = fakeProvider, timeout = 5})
local ready = loaded:preload()
assert(ready.ready and ready.state == "ready" and calls == 1)
local destroyed, disconnected = 0, 0
loaded:track({Destroy = function() destroyed += 1 end})
loaded:connect({Disconnect = function() disconnected += 1 end})
local cleaned = loaded:cleanup()
assert(cleaned.state == "cleaned" and destroyed == 1 and disconnected == 1 and not cleaned.ready)
print("PASS: Cozy manifest, Roblox-ID fallback, preload and cleanup")
