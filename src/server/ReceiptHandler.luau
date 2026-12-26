-- Roblox ProcessReceipt adapter. Developer Products are deliberately absent from
-- the default allowlist; a future product must be passed explicitly by a gated,
-- server-owned configuration.
local EntitlementService = require(if script then script.Parent.EntitlementService else "../server/EntitlementService")

local ReceiptHandler = {}
ReceiptHandler.__index = ReceiptHandler
ReceiptHandler.PURCHASE_GRANTED = "PurchaseGranted"
ReceiptHandler.NOT_PROCESSED_YET = "NotProcessedYet"

local function validId(value)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
        and value % 1 == 0
        and value > 0
end

local function productFor(products, productId)
    if type(products) ~= "table" then return nil end
    return products[productId] or products[tostring(productId)]
end

function ReceiptHandler.new(deps)
    deps = deps or {}
    local service = deps.entitlementService or deps.entitlements
    if service == nil then
        service = EntitlementService.new(deps)
    end
    return setmetatable({
        _entitlements = service,
        -- Empty by default. This is intentionally not PremiumCatalog: Roblox
        -- Game Passes are entitlements, not ProcessReceipt products.
        _products = deps.developerProducts or deps.products or {},
        _getSession = deps.getSession,
        _sessions = deps.sessions,
        _enabled = deps.enabled,
        _granted = deps.purchaseGranted or ReceiptHandler.PURCHASE_GRANTED,
        _pending = deps.notProcessedYet or ReceiptHandler.NOT_PROCESSED_YET,
    }, ReceiptHandler)
end

function ReceiptHandler:isAllowlisted(productId)
    local entry = productFor(self._products, productId)
    return type(entry) == "table"
        and entry.allowlisted ~= false
        and entry.kind == "developer_product"
        and type(entry.itemId) == "string"
        and entry.itemId ~= ""
        and (entry.productId == nil or entry.productId == productId)
end

function ReceiptHandler:_session(receiptInfo, supplied)
    if type(supplied) == "table" then return supplied end
    if type(receiptInfo) ~= "table" then return nil end
    if type(receiptInfo.session) == "table" then return receiptInfo.session end
    local playerId = receiptInfo.PlayerId or receiptInfo.playerId
    if type(self._getSession) == "function" then
        local ok, session = pcall(self._getSession, playerId)
        if ok and type(session) == "table" then return session end
    end
    if type(self._sessions) == "table" then
        return self._sessions[playerId] or self._sessions[tostring(playerId)]
    end
    return nil
end

function ReceiptHandler:process(receiptInfo, suppliedSession)
    if type(receiptInfo) ~= "table" then return false, "INVALID_RECEIPT" end
    local purchaseId = receiptInfo.PurchaseId or receiptInfo.purchaseId
    local playerId = receiptInfo.PlayerId or receiptInfo.playerId
    local productId = receiptInfo.ProductId or receiptInfo.productId
    if type(purchaseId) ~= "string" or purchaseId == "" or #purchaseId > 128 then
        return false, "INVALID_RECEIPT"
    end
    if not validId(playerId) or not validId(productId) then return false, "INVALID_RECEIPT" end
    if not self:isAllowlisted(productId) then return false, "INVALID_PRODUCT" end
    local session = self:_session(receiptInfo, suppliedSession)
    if not session then return false, "UNAVAILABLE" end
    local ownerId = session.userId or session.playerId or session.PlayerId
    if ownerId ~= nil and ownerId ~= playerId then return false, "NOT_AUTHORIZED" end
    if self._enabled == false then
        -- Existing ledger entries remain replayable so a retried Roblox receipt
        -- cannot be lost just because the presentation flag was rolled back.
        local profile = if type(session.profile) == "table" then session.profile else session
        local ledger = if type(profile.receiptLedger) == "table" then profile.receiptLedger else nil
        if not ledger or ledger[purchaseId] == nil then return false, "UNAVAILABLE" end
    end
    local entry = productFor(self._products, productId)
    local ok, reason = self._entitlements:grantReceipt(session, purchaseId, productId, entry)
    return ok, reason
end

function ReceiptHandler:processReceipt(receiptInfo, suppliedSession)
    local ok = self:process(receiptInfo, suppliedSession)
    return if ok then self._granted else self._pending
end

function ReceiptHandler:callback()
    return function(receiptInfo)
        return self:processReceipt(receiptInfo)
    end
end

return ReceiptHandler
