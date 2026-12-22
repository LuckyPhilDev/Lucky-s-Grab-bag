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

print(string.format("%d AutoDepositUtils tests passed", passed))
