-- luacheck: globals LuckyGrabbag C_Timer C_Item C_Container C_CurrencyInfo C_QuestLog CreateFrame GetInstanceInfo
-- luacheck: globals GetTime InCombatLockdown PlayerHasToy UnitLevel GetMaxLevelForPlayerExpansion

-- The flare gun's cooldown brings the button back through one timer. Cooldown
-- events arrive on every cast, so a timer for each would pile up by the hundred.

local DELVE, DUNGEON = 208, 8
local difficulty, layouts, live = DELVE, 0, 0
local cooldownStart, cooldownLength = 0, 0
local onEvent

local function button()
    return setmetatable({
        Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end,
    }, { __index = function() return function() end end })
end
local flare

LuckyGrabbag = {
    Logger = function() return function() end end,
    GetPlayerBagIDs = function() return {} end,
    CreateIconButton = function(opts)
        local made = button()
        if opts.name == "LGB_DelveFlareGunButton" then flare = made end
        return made
    end,
    DelveBar = { Add = function() end, Layout = function() layouts = layouts + 1 end },
}
C_Timer = {
    After = function() live = live + 1 end,
    NewTimer = function()
        live = live + 1
        return { Cancel = function() live = live - 1 end }
    end,
}
C_Item = {
    GetItemCooldown = function() return cooldownStart, cooldownLength end,
    GetItemIconByID = function() return 1 end,
}
C_CurrencyInfo = { GetCurrencyInfo = function() return { quantity = 0 } end }
C_QuestLog = { IsQuestFlaggedCompleted = function() return false end }
function CreateFrame()
    return { RegisterEvent = function() end, SetScript = function(_, _, handler) onEvent = handler end }
end
function GetInstanceInfo() return "Somewhere", "scenario", difficulty end
function GetTime() return 100 end
function InCombatLockdown() return false end
function PlayerHasToy() return true end
function UnitLevel() return 90 end
function GetMaxLevelForPlayerExpansion() return 90 end

dofile("src/features/DelveMap.lua")
LuckyGrabbag.DelveMap:Init({ showDelveFlareGun = true })

onEvent(nil, "SPELL_UPDATE_COOLDOWN")
assert(flare.shown, "a ready flare gun shows in a delve")

cooldownStart, cooldownLength = 90, 60
for _ = 1, 50 do onEvent(nil, "SPELL_UPDATE_COOLDOWN") end
assert(not flare.shown, "a flare gun on cooldown is hidden")
assert(live == 1, "fifty cooldown events leave one timer, got " .. live)

difficulty, layouts = DUNGEON, 0
onEvent(nil, "SPELL_UPDATE_COOLDOWN")
assert(layouts == 0, "a cast outside a delve does no work")
onEvent(nil, "BAG_UPDATE_DELAYED")
assert(layouts == 1, "other events still refresh outside a delve")

print("DelveMapTest: all checks passed")
