-- The only developer-product grant path. Roblox supplies the receipt, never a remote command.
local shared = if script then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Catalog = require(if shared then shared:WaitForChild("PremiumCatalog") else "../shared/PremiumCatalog")

local ReceiptHandler = {}
ReceiptHandler.__index = ReceiptHandler
ReceiptHandler.PURCHASE_GRANTED = if script then Enum.ProductPurchaseDecision.PurchaseGranted else "PurchaseGranted"
ReceiptHandler.NOT_PROCESSED_YET = if script then Enum.ProductPurchaseDecision.NotProcessedYet else "NotProcessedYet"

function ReceiptHandler.new(deps)
    return setmetatable({
        _entitlements = deps.entitlements,
        _resolveSession = deps.resolveSession,
        _onGranted = deps.onGranted,
    }, ReceiptHandler)
end

function ReceiptHandler:process(receiptInfo)
    if type(receiptInfo) ~= "table" then return false, "INVALID_RECEIPT" end
    local purchaseId, playerId, productId = receiptInfo.PurchaseId, receiptInfo.PlayerId, receiptInfo.ProductId
    if type(purchaseId) ~= "string" or #purchaseId == 0 or #purchaseId > 128 or purchaseId:find("%c")
        or not Catalog.isPlatformId(playerId) or not Catalog.isPlatformId(productId)
    then
        return false, "INVALID_RECEIPT"
    end
    if not self._entitlements:receiptProduct(productId) then return false, "INVALID_PRODUCT" end
    local session = self._resolveSession(playerId)
    if not session or type(session.profile) ~= "table" then return false, "UNAVAILABLE" end
    if session.userId ~= playerId then return false, "NOT_AUTHORIZED" end
    local ok, reason = self._entitlements:grantReceipt(session, purchaseId, productId)
    if ok and reason == "GRANTED" and self._onGranted then
        -- A delivery failure cannot undo a durable grant or change the Roblox acknowledgement.
        pcall(self._onGranted, session, reason)
    end
    return ok, reason
end

function ReceiptHandler:processReceipt(receiptInfo)
    local ok = self:process(receiptInfo)
    return if ok then ReceiptHandler.PURCHASE_GRANTED else ReceiptHandler.NOT_PROCESSED_YET
end

function ReceiptHandler:bind(marketplace)
    if self._bound or not marketplace or not self._entitlements:hasReceiptProducts() then return end
    -- ProcessReceipt is a single server callback. Main owns exactly one adapter.
    marketplace.ProcessReceipt = function(receiptInfo)
        return self:processReceipt(receiptInfo)
    end
    self._bound = true
end

return ReceiptHandler
