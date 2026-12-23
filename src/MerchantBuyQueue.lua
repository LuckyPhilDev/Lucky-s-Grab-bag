LuckyGrabbag = LuckyGrabbag or {}

local BUY_THROTTLE = 0.5 -- seconds between purchases, below this the server reports the item busy

local buyQueue = {}
local buyTicker

local function StopBuying()
    if buyTicker then
        buyTicker:Cancel()
        buyTicker = nil
    end
end

--- BuyMerchantItem only buys one stack per call, and calls sent back to back
--- fail with "Item is busy", so orders go out as a spaced run of stack-sized
--- purchases. Spacing and approach follow BuyEmAll.
local function ProcessBuyQueue()
    local job = buyQueue[1]
    if not job or not MerchantFrame:IsShown() then
        wipe(buyQueue)
        StopBuying()
        return
    end

    -- The vendor's filter renumbers its list, so the slot can now hold something else.
    if GetMerchantItemLink(job.index) ~= job.itemLink then
        table.remove(buyQueue, 1)
        return
    end

    local amount = math.min(job.remaining, job.perCall)
    BuyMerchantItem(job.index, amount)
    job.remaining = job.remaining - amount
    if job.remaining < 1 then table.remove(buyQueue, 1) end
    if #buyQueue == 0 then StopBuying() end
end

-- Orders are by merchant slot, which means something else at the next vendor.
local events = CreateFrame("Frame")
events:RegisterEvent("MERCHANT_CLOSED")
events:SetScript("OnEvent", function()
    wipe(buyQueue)
    StopBuying()
end)

--- Whether an order for a merchant item is still going out.
function LuckyGrabbag.IsMerchantPurchaseQueued(index)
    for _, job in ipairs(buyQueue) do
        if job.index == index then return true end
    end
    return false
end

---@param index number merchant item index
---@param quantity number total items to buy
---@param itemLink string|nil what the player chose, when the slot was read earlier than now
function LuckyGrabbag.QueueMerchantPurchase(index, quantity, itemLink)
    -- The vendor refuses a call for more than this, which can be less than a full stack.
    local perCall = math.max(GetMerchantItemMaxStack(index) or 1, 1)
    buyQueue[#buyQueue + 1] = { index = index, remaining = quantity, perCall = perCall,
        itemLink = itemLink or GetMerchantItemLink(index) }
    if buyTicker then return end

    ProcessBuyQueue() -- the first purchase goes out now, the rest are spaced
    if #buyQueue > 0 then
        buyTicker = C_Timer.NewTicker(BUY_THROTTLE, ProcessBuyQueue)
    end
end
