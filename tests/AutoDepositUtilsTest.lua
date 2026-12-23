-- luacheck: globals LuckyGrabbag C_Container C_Bank C_Timer ItemLocation Enum NUM_BAG_SLOTS ClearCursor

-- Covers AutoDepositUtils.DepositableOnly: a deposit queue keeps only what the
-- Warband Bank will take, so a soulbound item is never queued and retried on
-- every bank open. Also that TryDepositItem leaves alone a slot whose contents
-- changed after it was picked.
--
-- Run from the addon root: lua tests/AutoDepositUtilsTest.lua

NUM_BAG_SLOTS = 0
Enum = { BankType = { Account = 2 }, BagIndex = { ReagentBag = 5 } }
C_Timer = { After = function() end }
local bankEvent
function CreateFrame()
    return { RegisterEvent = function() end, SetScript = function(_, _, fn) bankEvent = fn end }
end

-- Bag 0 slot contents; bound stacks are the ones the bank refuses.
local slots = {
    { itemID = 1, stackCount = 20, bound = true },   -- soulbound only
    { itemID = 2, stackCount = 5, bound = true },    -- mixed
    { itemID = 2, stackCount = 3 },
    { itemID = 3, stackCount = 4 },                  -- free to move
    { itemID = 4, stackCount = 2 },                  -- vetoed by a slot filter
}

C_Container = {
    GetContainerNumSlots = function(bag) return bag == 0 and #slots or 0 end,
    GetContainerItemInfo = function(bag, slot) return bag == 0 and slots[slot] or nil end,
}
ItemLocation = { CreateFromBagAndSlot = function(_, bag, slot) return { bag = bag, slot = slot } end }
C_Bank = {
    IsItemAllowedInBankType = function(_, loc) return not slots[loc.slot].bound end,
}

dofile("src/AutoDepositUtils.lua")
LuckyGrabbag.GetPlayerBagIDs = function() return { 0, 1, 2, 3, 4, 5 } end
local Utils = LuckyGrabbag.AutoDepositUtils

local passed = 0
local function check(cond, label)
    if not cond then error(label, 2) end
    passed = passed + 1
end

local queue = Utils.DepositableOnly({
    { itemID = 1, amount = 20 },
    { itemID = 2, amount = 8 },
    { itemID = 3, amount = 4 },
    { itemID = 4, amount = 2, slotFilter = function() return false end },
})

local byID = {}
for _, entry in ipairs(queue) do byID[entry.itemID] = entry end

check(byID[1] == nil, "an item with only soulbound copies is never queued")
check(byID[2] and byID[2].amount == 3, "a mixed item is capped at the copies the bank takes")
check(byID[3] and byID[3].amount == 4, "a free item keeps its amount")
check(byID[4] == nil, "an item whose every stack is vetoed by its slot filter is dropped")
check(queue[1].itemID == 2 and queue[2].itemID == 3, "queue order is kept")

-- Timers run by hand from here, so the bags can change between two moves.
local pending, pickedUp = {}, {}
C_Timer.After = function(_, fn) table.insert(pending, fn) end
C_Bank.CanViewBank = function() return true end
C_Bank.FetchPurchasedBankTabIDs = function() return {} end
C_Container.PickupContainerItem = function(_, slot) table.insert(pickedUp, slots[slot].itemID) end
function ClearCursor() end
function GetCursorInfo() return "item", pickedUp[#pickedUp] end
local function Deposit(change)
    slots = { { itemID = 3, stackCount = 4 }, { itemID = 3, stackCount = 6 } }
    pickedUp = {}
    local finished = false
    Utils.TryDepositItem(3, 10, function() finished = true end)
    change()
    while #pending > 0 do table.remove(pending, 1)() end
    check(finished, "the run reaches its end")
    return pickedUp
end
check(#Deposit(function() end) == 2, "both stacks are deposited")
local moved = Deposit(function() slots[1] = { itemID = 9, stackCount = 1 } end)
check(#moved == 1 and moved[1] == 3, "another item in the slot is left in the bags")
check(#Deposit(function() slots[1].isLocked = true end) == 1, "a locked stack is skipped")
check(#Deposit(function() slots[1] = nil end) == 1, "an emptied slot is skipped")

-- A cursor and a bank tab with real stacks, for what happens to a remainder.
local TAB, bank, cursor = 13, nil, nil
C_Item = { DoesItemExist = function() return true end, GetItemMaxStackSize = function() return 20 end }
C_Bank.FetchPurchasedBankTabIDs = function() return { TAB } end
C_Container.GetContainerNumSlots = function(bag) return bag == 0 and #slots or bag == TAB and 2 or 0 end
C_Container.GetContainerItemInfo = function(bag, slot) return (bag == TAB and bank or bag == 0 and slots or {})[slot] end
C_Container.GetContainerFreeSlots = function() return not bank[1] and { 1 } or not bank[2] and { 2 } or {} end
function GetCursorInfo() if cursor then return "item", cursor.itemID end end
function ClearCursor() cursor = nil end
C_Container.PickupContainerItem = function(bag, slot)
    local held = bag == TAB and bank or slots
    if not cursor then cursor = held[slot] return end
    held[slot] = held[slot] or { itemID = cursor.itemID, stackCount = 0 }
    local moved = math.min(cursor.stackCount, 20 - held[slot].stackCount)
    held[slot].stackCount, cursor.stackCount = held[slot].stackCount + moved, cursor.stackCount - moved
    if cursor.stackCount == 0 then cursor = nil end
end
local function Bank(stack, contents, beforePlace)
    slots, bank, cursor = { { itemID = 3, stackCount = stack } }, contents, nil
    Utils.TryDepositItem(3, stack)
    while #pending > 0 do
        if cursor and beforePlace then beforePlace() end
        table.remove(pending, 1)()
    end
end
Bank(10, { { itemID = 3, stackCount = 15 } })
check(bank[1].stackCount == 20 and bank[2] and bank[2].stackCount == 5, "what does not fit a stack goes in an empty slot")
check(cursor == nil, "and nothing is left on the cursor")
Bank(10, { { itemID = 3, stackCount = 15 }, { itemID = 8, stackCount = 1 } })
check(cursor == nil, "with no empty slot the rest goes back to the bags")
Bank(10, { { itemID = 3, stackCount = 15 } }, function() cursor = nil end)
check(cursor == nil and bank[1].stackCount == 15, "an item lost from the cursor does not pick up the bank's own stack")

-- The player takes something else in hand before the held stack is placed.
Bank(10, {}, function() cursor = { itemID = 8, stackCount = 1 } end)
check(cursor and cursor.itemID == 8 and not bank[1], "an item the player picked up is not put in the bank")

-- The bank closes and opens again between two steps, so it looks open throughout.
Bank(10, {}, function() bankEvent(nil, "BANKFRAME_CLOSED") end)
check(not bank[1] and cursor == nil, "a run from before the bank closed does not carry on")

print(string.format("%d AutoDepositUtils tests passed", passed))
