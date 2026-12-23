-- Lucky's Grab-bag: Auto-Deposit Utilities
-- Shared infrastructure for depositing items to the warband bank.
-- Used by ReagentMains, WarboundAutoDeposit, and other auto-deposit features.

LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.AutoDepositUtils = {}

local Utils = LuckyGrabbag.AutoDepositUtils

-- Deposit pacing — same values as Warband Stockist's bank pipeline.
Utils.pickupDelay  = 0.1
Utils.placeDelay   = 0.05
Utils.depositDelay = 0.1
Utils.perItemDelay = 0.25


-- Warband Stockist 2.0 runs Reagent Mains, Lumber, the whitelist and the
-- treatise as sets of its own, so those features stand down while it is on.
function Utils.StockistOwnsBank()
    return LuckyDeps:IsEnabled("Luckys_Warbank_Stockist", "2.0.0")
end

-- Deposits run on timer chains that outlive the bank window; every link checks
-- this so closing (or walking away from) the bank halts the run.
local function BankIsOpen()
    return C_Bank.CanViewBank(Enum.BankType.Account)
end

-- Counts closings, so a run from before one stops even when the bank is open
-- again by its next step. Two runs at once would share the cursor.
local closings = 0
local events = CreateFrame("Frame")
events:RegisterEvent("BANKFRAME_CLOSED")
events:SetScript("OnEvent", function() closings = closings + 1 end)

-- The player can pick up something of their own between two steps of a run.
local function IsHolding(itemID)
    local kind, heldID = GetCursorInfo()
    return kind == "item" and heldID == itemID
end

local function DropHeld(itemID)
    if IsHolding(itemID) then ClearCursor() end
end


function Utils.ScanInventory()
    local inventory = {}  -- itemID → total count in player bags
    for _, bag in ipairs(LuckyGrabbag.GetPlayerBagIDs()) do
        local numSlots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                inventory[info.itemID] = (inventory[info.itemID] or 0) + (info.stackCount or 1)
            end
        end
    end
    return inventory
end

function Utils.FindStackableBankSlot(itemID)
    local function slotMax(bag, slot)
        if ItemLocation and ItemLocation.CreateFromBagAndSlot then
            local loc = ItemLocation:CreateFromBagAndSlot(bag, slot)
            if loc and C_Item.DoesItemExist(loc) then
                local m = C_Item.GetItemMaxStackSize(loc)
                if m and m > 0 then return m end
            end
        end
        return select(8, C_Item.GetItemInfo(itemID))
    end
    local tabIDs = C_Bank.FetchPurchasedBankTabIDs(Enum.BankType.Account)
    if type(tabIDs) ~= "table" then return nil, nil end
    for _, bagID in ipairs(tabIDs) do
        local numSlots = C_Container.GetContainerNumSlots(bagID)
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bagID, slot)
            if info and info.itemID == itemID then
                local maxStack = slotMax(bagID, slot)
                if maxStack and (info.stackCount or 0) < maxStack then
                    return bagID, slot
                end
            end
        end
    end
    return nil, nil
end

function Utils.FindEmptyBankSlot()
    local tabIDs = C_Bank.FetchPurchasedBankTabIDs(Enum.BankType.Account)
    if type(tabIDs) ~= "table" then return nil, nil end
    for _, bankBag in ipairs(tabIDs) do
        local freeSlots = C_Container.GetContainerFreeSlots(bankBag)
        if freeSlots and #freeSlots > 0 then
            return bankBag, freeSlots[1]
        end
    end
    return nil, nil
end

-- slotFilter(bag, slot, info) may veto individual stacks; without it every
-- stack the Warband Bank accepts (anything not soulbound) is depositable.
local function IsDepositable(bag, slot, info, slotFilter)
    return C_Bank.IsItemAllowedInBankType(Enum.BankType.Account, ItemLocation:CreateFromBagAndSlot(bag, slot))
        and (not slotFilter or slotFilter(bag, slot, info))
end

-- Puts the held item in the bank: onto a part-filled stack first, and whatever
-- does not fit there into an empty slot. onDone(placed) follows, with nothing of
-- ours left on the cursor.
local function PlaceCursorInBank(itemID, onDone)
    -- With an empty cursor, the click below would pick up the bank's own item.
    if not IsHolding(itemID) then onDone(false) return end
    local bag, slot = Utils.FindStackableBankSlot(itemID)
    if not bag then bag, slot = Utils.FindEmptyBankSlot() end
    if not BankIsOpen() or not bag then
        ClearCursor()
        onDone(false)
        return
    end
    C_Container.PickupContainerItem(bag, slot)
    C_Timer.After(Utils.placeDelay, function()
        if IsHolding(itemID) then
            bag, slot = Utils.FindEmptyBankSlot()
            if bag then C_Container.PickupContainerItem(bag, slot) else ClearCursor() end
        end
        onDone(true)
    end)
end

function Utils.TryDepositItem(itemID, amountToDeposit, callback, slotFilter)
    local bagSlots, visit = {}, closings

    for _, bag in ipairs(LuckyGrabbag.GetPlayerBagIDs()) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID == itemID and IsDepositable(bag, slot, info, slotFilter) then
                table.insert(bagSlots, { bag = bag, slot = slot, count = info.stackCount })
            end
        end
    end

    local function depositNext(index, remaining)
        if index > #bagSlots or remaining <= 0 then
            if callback then callback() end
            return
        end

        local entry = bagSlots[index]
        local bag, slot, stackCount = entry.bag, entry.slot, entry.count
        local toMove = math.min(stackCount, remaining)

        C_Timer.After(Utils.pickupDelay, function()
            if visit ~= closings or not BankIsOpen() then return end
            ClearCursor()
            -- A bag sort or the player can change the slot between moves, so
            -- check it still holds the stack that was picked.
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if not info or info.isLocked or info.itemID ~= itemID or info.stackCount ~= stackCount then
                depositNext(index + 1, remaining)
                return
            end

            local split = toMove < stackCount
            if split then
                C_Container.SplitContainerItem(bag, slot, toMove)
            else
                C_Container.PickupContainerItem(bag, slot)
            end
            C_Timer.After(split and Utils.placeDelay or Utils.depositDelay, function()
                if visit ~= closings then DropHeld(itemID) return end
                PlaceCursorInBank(itemID, function(placed)
                    C_Timer.After(Utils.perItemDelay, function()
                        depositNext(index + 1, placed and remaining - toMove or remaining)
                    end)
                end)
            end)
        end)
    end

    depositNext(1, amountToDeposit)
end

-- Trims a deposit queue to what the Warband Bank will take, in one pass over
-- the bags. A soulbound item never leaves the bags, so queueing it would retry
-- it on every bank open.
function Utils.DepositableOnly(queue)
    local entries = {}
    for _, entry in ipairs(queue) do entries[entry.itemID] = entry end

    local counts = {}
    for _, bag in ipairs(LuckyGrabbag.GetPlayerBagIDs()) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local entry = info and entries[info.itemID]
            if entry and IsDepositable(bag, slot, info, entry.slotFilter) then
                counts[info.itemID] = (counts[info.itemID] or 0) + (info.stackCount or 1)
            end
        end
    end

    local depositable = {}
    for _, entry in ipairs(queue) do
        local count = counts[entry.itemID]
        if count then
            entry.amount = math.min(entry.amount, count)
            depositable[#depositable + 1] = entry
        end
    end
    return depositable
end

-- The run half of a deposit job in the shared Lucky bank run: deposits a queue
-- its plan built with DepositableOnly, ticking each item off. Closing the bank
-- ends the run, so a queue that stops there has nothing to report.
function Utils.RunQueue(job, queue)
    local function depositFrom(index)
        if index > #queue then
            job:Done()
            return
        end
        if not BankIsOpen() then return end
        local entry = queue[index]
        Utils.TryDepositItem(entry.itemID, entry.amount, function()
            job:Tick()
            job:After(Utils.perItemDelay, function() depositFrom(index + 1) end)
        end, entry.slotFilter)
    end
    depositFrom(1)
end
