-- Roblox integration point. Only the authenticated command, server purchase signal and receipt callback enter here.
local EntitlementService = require(if script then script.Parent.EntitlementService else "./EntitlementService")
local ReceiptHandler = require(if script then script.Parent.ReceiptHandler else "./ReceiptHandler")
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("PremiumCatalog") else "../shared/PremiumCatalog")

local PremiumService = {}
PremiumService.__index = PremiumService

-- Resolvers return the current, loaded session; persist returns true plus the Save.write-confirmed
-- candidate, or false plus the failure code. The caller shares its persistence gate with autosave.
function PremiumService.new(deps)
    local self = setmetatable({
        _entitlements = EntitlementService.new(deps),
        _marketplace = deps.marketplace,
        _persist = deps.persist,
        _resolveSession = deps.resolveSession,
        _notify = deps.notify,
    }, PremiumService)
    self._receiptHandler = ReceiptHandler.new({
        entitlements = self._entitlements,
        resolveSession = function(userId)
            local session = if deps.resolveReceiptSession then deps.resolveReceiptSession(userId) else nil
            return if session and self:_session(session.player) == session then session else nil
        end,
        onGranted = function(session, reason)
            self:_notifyOwner(session.player, session, reason)
        end,
    })
    return self
end

function PremiumService:_session(player)
    if not player then return nil end
    local session = self._resolveSession(player)
    if not session or session.failed or session.player ~= player or type(session.profile) ~= "table"
        or not Catalog.isPlatformId(session.userId) or session.userId ~= player.UserId
    then
        return nil
    end
    return session
end

function PremiumService:_commandCheck(player, session, generation)
    local current = self:_session(player)
    if not current or current ~= session then return "NOT_AUTHORIZED" end
    local cat = session.profile.cat
    if not cat or cat.phase ~= "care" then return "INVALID_PHASE" end
    if generation ~= cat.generation then return "STALE_GENERATION" end
    return nil
end

function PremiumService:_notifyOwner(player, session, reason)
    if self._notify and self:_session(player) == session then
        self._notify(player, session, reason)
    end
end

function PremiumService:_ownership(player, passId)
    -- UserOwnsGamePassAsync and prompt success can both include free trials. Only
    -- the permanent Owned field is sufficient for saving an entitlement.
    local ok, ownership = pcall(function()
        return self._marketplace:GetPassOwnershipAsync(player, passId)
    end)
    return if ok and type(ownership) == "table" and type(ownership.Owned) == "boolean" then ownership.Owned else nil
end

function PremiumService:_finished(player, passId, wasPurchased)
    local session = self:_session(player)
    if not session then return end
    local pending = session.premiumPrompt
    if not pending or not pending.opened or passId ~= pending.passId then return end
    pending.opened = false
    local entry = self._entitlements:gamePass(pending.itemId)
    local reason
    if wasPurchased == true and self._entitlements:isEnabled() and entry and entry.platformId == passId
        and not self._entitlements:owns(session, pending.itemId)
    then
        local owned = self:_ownership(player, passId)
        local current = self._entitlements:gamePass(pending.itemId)
        if self:_session(player) == session and self._entitlements:isEnabled()
            and current and current.platformId == passId
        then
            if owned == true then
                local _, result = self._entitlements:grantVerifiedPass(session, pending.itemId)
                if result ~= "REPLAY" then reason = result end
            elseif owned == nil then
                reason = "UNAVAILABLE"
            end
        end
    end
    session.premiumPrompt = nil
    if reason then self:_notifyOwner(player, session, reason) end
end

function PremiumService:bind()
    if self._bound then return end
    self._bound = true
    local marketplace = self._marketplace
    if not marketplace or type(self._persist) ~= "function" then return end
    self._receiptHandler:bind(marketplace)
    if not self._entitlements:isEnabled() or #self._entitlements:gamePasses() == 0 then return end
    local ok, connection = pcall(function()
        if type(marketplace.GetPassOwnershipAsync) ~= "function" or type(marketplace.PromptGamePassPurchase) ~= "function" then
            return nil
        end
        return marketplace.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
            self:_finished(player, passId, wasPurchased)
        end)
    end)
    if ok then self._passConnection = connection end
end

function PremiumService:_prompt(player, session, entry, generation)
    local itemId = entry.itemId
    if self._entitlements:owns(session, itemId) then return true, "ALREADY_OWNED" end
    if not self._passConnection or not session.store then return false, "UNAVAILABLE" end
    if session.premiumPrompt then return false, "CONFLICT" end
    local pending = {itemId = itemId, passId = entry.platformId}
    session.premiumPrompt = pending
    local owned = self:_ownership(player, pending.passId)
    local reason = self:_commandCheck(player, session, generation)
    local current = self._entitlements:gamePass(itemId)
    local ok
    if not reason and (not self._entitlements:isEnabled() or current ~= entry or current.platformId ~= pending.passId) then
        reason = "UNAVAILABLE"
    end
    if reason or owned == nil then
        reason = reason or "UNAVAILABLE"
    elseif self._entitlements:owns(session, itemId) then
        ok, reason = true, "ALREADY_OWNED"
    elseif owned then
        ok, reason = self._entitlements:grantVerifiedPass(session, itemId)
    else
        pending.opened = true
        if pcall(function() self._marketplace:PromptGamePassPurchase(player, pending.passId) end) then
            return true, "PROMPTED"
        end
        reason = "UNAVAILABLE"
    end
    session.premiumPrompt = nil
    return ok == true, reason
end

function PremiumService:handle(player, session, input, generation)
    if type(input) ~= "table" or not session or self:_session(player) ~= session then
        return false, if type(input) == "table" then "NOT_AUTHORIZED" else "INVALID_INPUT"
    end
    for key in input do
        if key ~= "operation" and key ~= "itemId" then return false, "INVALID_INPUT" end
    end
    local operation, itemId = input.operation, input.itemId
    if operation == "list" then
        if itemId ~= nil then return false, "INVALID_INPUT" end
    elseif (operation ~= "prompt" and operation ~= "equip") or not Catalog.isItemId(itemId) then
        return false, "INVALID_INPUT"
    end
    if not self._entitlements:isEnabled() then return false, "UNAVAILABLE" end
    if operation == "list" then
        if not self._passConnection or not session.store then return false, "UNAVAILABLE" end
        local items = {}
        for _, entry in self._entitlements:gamePasses() do
            items[#items + 1] = {itemId = entry.itemId, label = entry.label}
        end
        if #items == 0 then return false, "UNAVAILABLE" end
        return true, {items = items}
    end
    local reason = self:_commandCheck(player, session, generation)
    if reason then return false, reason end
    if operation == "equip" then return self._entitlements:equip(session, itemId) end
    local entry = self._entitlements:gamePass(itemId)
    if not entry then return false, "UNAVAILABLE" end
    return self:_prompt(player, session, entry, generation)
end

function PremiumService:reconcile(player)
    local session = self:_session(player)
    if not session or not session.store or not self._entitlements:isEnabled() or not self._marketplace then
        return false, "UNAVAILABLE"
    end
    local entries = self._entitlements:gamePasses()
    if #entries == 0 then return false, "UNAVAILABLE" end
    local changed, failed = false, false
    for _, entry in entries do
        if self:_session(player) ~= session or not self._entitlements:isEnabled() then
            failed = true
            break
        end
        if not self._entitlements:owns(session, entry.itemId) then
            local passId = entry.platformId
            local owned = self:_ownership(player, passId)
            local current = self._entitlements:gamePass(entry.itemId)
            if self:_session(player) ~= session or not self._entitlements:isEnabled() then
                failed = true
                break
            end
            if not current or current.platformId ~= passId or owned == nil then
                failed = true
            elseif owned == true then
                local ok, reason = self._entitlements:grantVerifiedPass(session, entry.itemId)
                changed = changed or (ok and reason == "GRANTED")
                failed = failed or not ok
            end
        end
    end
    if changed then self:_notifyOwner(player, session, "GRANTED") end
    return not failed, if failed then "UNAVAILABLE" else "RECONCILED"
end

return PremiumService
