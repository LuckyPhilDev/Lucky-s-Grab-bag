-- luacheck: ignore 111 112 113 121 122 131
-- Combat logging the addon started has to stop when you leave, even after a /reload inside the raid,
-- and logging you started yourself has to be left alone.
-- Run from the addon root: lua tests/AutoCombatLogTest.lua

local logging, inRaid = false, false
function LoggingCombat(on)
    if on ~= nil then logging = on end
    return logging
end
function GetInstanceInfo()
    if inRaid then return "Raid", "raid", 16, "Mythic" end
    return "World", "none", 0, ""
end
C_Timer = { After = function() end }
local onEvent
function CreateFrame()
    return { RegisterEvent = function() end, SetScript = function(_, _, fn) onEvent = fn end }
end
LuckyGrabbag = {
    Logger = function() return function() end end,
    Strings = { addon = { prefix = "" }, autoCombatLog = { started = "%s", stopped = "" } },
}
local realPrint = print
print = function() end

local db = { autoCombatLog = true, autoCombatLogRaids = true, autoCombatLogMythicRaid = true }
local function LoadScreen() onEvent(nil, "PLAYER_ENTERING_WORLD") end
local function Reload()
    LuckyGrabbag.AutoCombatLog = nil
    dofile("src/features/AutoCombatLog.lua")
    LuckyGrabbag.AutoCombatLog:Init(db)
    LoadScreen()
end
local function Travel(raid)
    inRaid = raid
    LoadScreen()
end

Reload()
Travel(true)
assert(logging, "entering a raid starts logging")
Reload()
Travel(false)
assert(not logging, "leaving after a reload stops the logging the addon started")

LoggingCombat(true)
Reload()
Travel(true)
Travel(false)
assert(logging, "logging the player started is left running")

-- Logging does not outlive the game client, so quitting inside a raid is not the player switching it off.
logging = false
Travel(true)
logging = false
Reload()
assert(logging, "logging starts again after quitting inside a raid")

LoggingCombat(false)
LoadScreen()
LoadScreen()
assert(not logging, "logging the player switched off mid-raid stays off")

realPrint("AutoCombatLogTest: all checks passed")
