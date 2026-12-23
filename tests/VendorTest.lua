-- luacheck: ignore 111 112 113 121 122 131 142 143
-- Buying at a vendor: orders must stay with the vendor they were made at, a second click must not
-- order the same decor twice, and bundled goods must be ordered by the item, not by the bundle.
-- Run from the addon root: lua tests/VendorTest.lua

local function noop() end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end

local widgets = {}
local widgetMeta = {}
widgetMeta.__index = function(self, key)
    if key == "RegisterEvent" then return function(w, event) w.events[event] = true end end
    if key == "SetScript" or key == "HookScript" then return function(w, name, fn) w.scripts[name] = fn end end
    if key == "GetScript" then return function(w, name) return w.scripts[name] end end
    if key == "Show" then return function(w) w.shown = true end end
    if key == "Hide" then
        return function(w)
            local was = w.shown
            w.shown = false
            if was and w.scripts.OnHide then w.scripts.OnHide(w) end
        end
    end
    if key == "IsShown" then return function(w) return w.shown end end
    if key == "GetID" then return function(w) return w.id end end
    if key == "GetWidth" or key == "GetHeight" or key == "GetTextWidth" then return function() return 10 end end
    if type(key) == "string" and key:find("^Create") then return function() return Widget() end end
    if type(key) == "string" and key:find("^%u") then return noop end
    return rawget(self, key)
end
function Widget(name)
    local w = setmetatable({ events = {}, scripts = {}, shown = true, name = name }, widgetMeta)
    widgets[#widgets + 1] = w
    if name then _G[name] = w end
    return w
end
function CreateFrame(_, name) return Widget(name) end
local function Fire(event)
    for _, w in ipairs(widgets) do
        if w.events[event] and w.scripts.OnEvent then w.scripts.OnEvent(w, event) end
    end
end

UIParent, MerchantFrame, GameTooltip = Widget(), Widget(), Widget()
MerchantFrame.selectedTab, MerchantFrame.page = 1, 1
MERCHANT_ITEMS_PER_PAGE = 10
for i = 1, 12 do Widget("MerchantItem" .. i .. "ItemButton").id = i end



Enum = {
    ContentTrackingType = { Decor = 1 }, HousingCatalogEntryType = { Decor = 1 },
    BagIndex = { Backpack = 0, ReagentBag = 1 },
}
StaticPopupDialogs = {}
local popups = {}
function StaticPopup_Show(which, text) popups[which] = { text = text } return popups[which] end
function StaticPopup_Hide(which) popups[which] = nil end
local function Accept(which)
    local dialog = popups[which]
    if dialog then popups[which] = nil StaticPopupDialogs[which].OnAccept(dialog) end
end

local tickers = {}
C_Timer = { NewTicker = function(_, fn)
    local ticker = { fn = fn, Cancel = function(self) self.dead = true end }
    tickers[#tickers + 1] = ticker
    return ticker
end }
local function Tick()
    for _, ticker in ipairs(tickers) do if not ticker.dead then ticker.fn() end end
end

-- What is bought only shows up as owned once the server says so.
local bought, owned, vendor = {}, {}, {}
local mostAtOnce, vendorLimit = 0, 20
function BuyMerchantItem(index, amount)
    mostAtOnce = math.max(mostAtOnce, amount or 1)
    bought[index] = (bought[index] or 0) + (amount or 1)
end
local function Deliver()
    for index, amount in pairs(bought) do owned[vendor[index].id] = amount end
end
local money = 10 ^ 12
function GetMoney() return money end
function GetMoneyString(copper) return tostring(copper) end
function GetMerchantNumItems() return #vendor end
function GetMerchantItemLink(index) return vendor[index] and "item:" .. vendor[index].id end
function GetMerchantItemMaxStack() return vendorLimit end
C_MerchantFrame = { GetItemInfo = function(index)
    local v = vendor[index]
    return v and { name = v.name, stackCount = v.bundle or 1, price = v.price, numAvailable = -1 }
end }
C_Item = {
    GetItemInfo = function() return "name", nil, nil, nil, nil, nil, nil, 20 end,
    GetItemFamily = function() return 0 end,
}
C_Container = {
    GetContainerNumFreeSlots = function() return 30, 0 end,
    GetContainerNumSlots = function() return 0 end,
}
C_TooltipInfo = { GetItemByID = function() end }
C_HousingCatalog = {
    GetCatalogEntryInfoByItem = function(link) return { recordID = tonumber(link:match("%d+")) } end,
    GetCatalogEntryInfoByRecordID = function(_, id)
        return { recordID = id, entryType = 1, name = "d" .. id, totalNumStored = owned[id] or 0, remainingRedeemable = 0 }
    end,
    GetAllVariantInfosForEntry = function() return {} end,
}
C_AddOns = { IsAddOnLoaded = function() return false end }
bit = { band = function() return 0 end }
local held = {}
function IsShiftKeyDown() return held.shift end
function IsAltKeyDown() return held.alt end
function IsControlKeyDown() return false end
function GetCurrentKeyBoardFocus() end
function MerchantItemButton_OnModifiedClick() end
function MerchantFrame_UpdateMerchantInfo() end
function MerchantFrame_UpdateBuybackInfo() end
function MerchantItemButton_OnEnter() end
hooksecurefunc = noop

LuckySettings, LuckyUI, SOUNDKIT = { Rich = {} }, { C = {} }, {}
LuckyUI.CreateIconButton = function() return Widget() end
local strings = setmetatable({}, { __index = function() return "%s" end })
LuckyGrabbag = {
    PREFIX = "", Logger = function() return noop end,
    Strings = setmetatable({}, { __index = function() return strings end }),
    EnableGroupDrag = function(frame) frame.RegisterDraggable, frame.RestorePosition = noop, noop end,
}
local realPrint = print
local printed = 0
print = function() printed = printed + 1 end

dofile("src/MerchantBuyQueue.lua")
dofile("src/features/DecorTracking.lua")
dofile("src/features/BulkBuy.lua")
dofile("src/features/VendorShoppingList.lua")
local db = {
    decorList = {}, highlightTrackedDecor = true, decorAutoBuy = true,
    bulkBuy = true, bulkBuyConfirm = true, vendorShoppingList = true,
}
LuckyGrabbag.DecorTracking:Init(db)
LuckyGrabbag.BulkBuy:Init(db)
LuckyGrabbag.VendorShoppingList:Init(db)

local passed, failed = 0, 0
local function check(ok, message)
    if ok then passed = passed + 1 return end
    failed = failed + 1
    realPrint("FAIL: " .. message)
end
local function Visit(items)
    vendor, bought = items, {}
    MerchantFrame:Show()
    LuckyGrabbag.DecorTracking:Refresh()
    Fire("MERCHANT_SHOW")
end
local function Leave()
    MerchantFrame:Hide()
    Fire("MERCHANT_CLOSED")
end
local function BuyAll() LGB_DecorBuyAllButton.scripts.OnClick(LGB_DecorBuyAllButton) end

-- Decor: a second click while the order is still going out.
db.decorList = { [1] = 45, [2] = 3 }
Visit({ { id = 1, name = "Chair", price = 1 }, { id = 2, name = "Lamp", price = 1 } })
BuyAll()
BuyAll()
for _ = 1, 10 do
    Tick()
    Deliver()
    BuyAll()
end
check(bought[1] == 45 and bought[2] == 3, "more clicks on Buy All do not order anything again")
owned = {}

-- Decor: the confirmation belongs to the vendor it was asked at.
db.decorList = { [1] = 2 }
Visit({ { id = 1, name = "Throne", price = 10 ^ 9 } })
BuyAll()
check(popups.LUCKYGB_DECOR_BUY_ALL, "an expensive order asks first")
Leave()
Visit({ { id = 9, name = "Mammoth", price = 10 ^ 9 } })
Accept("LUCKYGB_DECOR_BUY_ALL")
check(not next(bought), "leaving the vendor takes the decor question with it")

-- Queue: walking to another vendor between two purchases.
Leave()
Visit({ { id = 1, name = "Chair", price = 1 } })
LuckyGrabbag.QueueMerchantPurchase(1, 60)
Leave()
Visit({ { id = 9, name = "Mammoth", price = 1 } })
for _ = 1, 5 do Tick() end
check(not next(bought), "an order does not carry on at the next vendor")

-- Queue: the vendor's filter renumbers its list while an order is going out.
Leave()
Visit({ { id = 1, name = "Chair", price = 1 }, { id = 9, name = "Mammoth", price = 1 } })
LuckyGrabbag.QueueMerchantPurchase(1, 60)
table.remove(vendor, 1)
for _ = 1, 5 do Tick() end
check(bought[1] == 20, "an order stops when its slot holds something else")

-- The same while the decor question is open.
Leave()
Visit({ { id = 1, name = "Chair", price = 10 ^ 9 } })
BuyAll()
check(popups.LUCKYGB_DECOR_BUY_ALL, "the question is open")
vendor[1] = { id = 9, name = "Mammoth", price = 10 ^ 9 }
Accept("LUCKYGB_DECOR_BUY_ALL")
for _ = 1, 5 do Tick() end
check(not next(bought), "saying yes does not buy what has taken the slot since")

-- Bulk buy: the same for its single-item question, and for picking another item with a question open.
Leave()
Visit({ { id = 5, name = "Flour", price = 1 }, { id = 6, name = "Gold Bar", price = 1000 } })
held.shift = true
MerchantItemButton_OnModifiedClick(MerchantItem1ItemButton, "LeftButton")
LGB_BulkBuyFrame.scripts.OnChar(LGB_BulkBuyFrame, "9")
LGB_BulkBuyFrame.scripts.OnChar(LGB_BulkBuyFrame, "0")
LGB_BulkBuyFrame.scripts.OnKeyDown(LGB_BulkBuyFrame, "ENTER")
check(popups.LUCKYGB_BULK_BUY_CONFIRM, "ninety of something asks first")
MerchantItemButton_OnModifiedClick(MerchantItem2ItemButton, "LeftButton")
Accept("LUCKYGB_BULK_BUY_CONFIRM")
for _ = 1, 10 do Tick() end
check(not bought[2], "picking another item drops the question about the first")

-- The vendor refuses a call for more than it sells at once, which can be less than a full stack.
vendorLimit, mostAtOnce = 5, 0
Leave()
Visit({ { id = 5, name = "Flour", price = 1 } })
MerchantItemButton_OnModifiedClick(MerchantItem1ItemButton, "LeftButton")
LGB_BulkBuyFrame.scripts.OnChar(LGB_BulkBuyFrame, "1")
LGB_BulkBuyFrame.scripts.OnChar(LGB_BulkBuyFrame, "2")
LGB_BulkBuyFrame.scripts.OnKeyDown(LGB_BulkBuyFrame, "ENTER")
for _ = 1, 10 do Tick() end
check(bought[1] == 12, "a bulk order buys the amount typed")
check(mostAtOnce == 5, "in purchases no larger than the vendor allows")
vendorLimit = 20
MerchantItemButton_OnModifiedClick(MerchantItem1ItemButton, "LeftButton")

local realLink = GetMerchantItemLink
GetMerchantItemLink = function() end
MerchantItemButton_OnModifiedClick(MerchantItem1ItemButton, "LeftButton")
GetMerchantItemLink = realLink
check(popups.LUCKYGB_BULK_BUY_CONFIRM_ONE, "an item with no link asks first")
Leave()
Visit({ { id = 9, name = "Mammoth", price = 1 } })
Accept("LUCKYGB_BULK_BUY_CONFIRM_ONE")
check(not next(bought), "leaving the vendor takes the single item question with it")
held.shift = false

-- Shopping list: 12 vials wanted, sold five at a time, is three bundles and so fifteen vials.
Leave()
local rowButtons = {}
LuckyUI.CreateIconButton = function() local b = Widget() rowButtons[#rowButtons + 1] = b return b end
AUCTIONATOR_SHOPPING_LISTS = { { items = { '"Vial";;;;;;;;;;;12' } } }
Visit({ { id = 7, name = "Vial", price = 5, bundle = 5 } })
rowButtons[2].scripts.OnClick()
for _ = 1, 5 do Tick() end
check(bought[1] == 15, "bundled goods are ordered by the item, got " .. tostring(bought[1]))

-- Repairs: the guild pays only when it can, and nothing is claimed that did not happen.
LuckyUtils = { FormatMoney = tostring }
local repaired, guild = nil, { may = true, allowance = -1, money = 0 }
function GetRepairAllCost() return 100, true end
function CanGuildBankRepair() return guild.may end
function GetGuildBankWithdrawMoney() return guild.allowance end
function GetGuildBankMoney() return guild.money end
function RepairAllItems(useGuild) repaired = useGuild and "guild" or "own" end
dofile("src/features/AutoRepair.lua")
LuckyGrabbag.AutoRepair:Init({ autoRepair = true, autoRepairUseGuildFunds = true })
local function Repair() repaired, printed = nil, 0 Fire("MERCHANT_SHOW") return repaired end
check(Repair() == "own", "an empty guild bank leaves the repair to the player")
guild.money = 1000
check(Repair() == "guild", "no withdrawal limit uses guild funds")
guild.allowance = 50
check(Repair() == "own", "an allowance below the cost leaves the repair to the player")
guild.allowance, money = 100, 0
check(Repair() == "guild", "an allowance that covers the cost uses guild funds")
guild.may = false
Repair()
check(printed == 0, "a repair nobody can pay for is not reported as done")

realPrint(("VendorTest: %d passed, %d failed"):format(passed, failed))
if failed > 0 then os.exit(1) end
