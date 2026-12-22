-- luacheck: globals C_Timer C_Traits C_Spell C_SpecializationInfo CreateFrame LuckyGrabbag GetSpecializationInfoByID print
--
-- Each specialization keeps its own runes, whichever order the game sends the
-- rune and specialization events in.

local specID, rune = 1, 101
local fired, later
CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function(_, _, fn) fired = fn end }
end
C_Timer = { After = function(_, fn) later = fn end }
C_Spell = { GetSpellLink = function() end }
C_SpecializationInfo = {
    GetSpecialization = function() return 1 end,
    GetSpecializationInfo = function() return specID end,
}
GetSpecializationInfoByID = function(id) return id, "Spec " .. id end
C_Traits = {
    GetConfigIDByTreeID = function() return 7 end,
    GetTreeNodes = function() return { 1 } end,
    GetNodeInfo = function(_, id) return { ID = id, activeEntry = { entryID = rune }, entryIDs = { 101, 102 } } end,
    ConfigHasStagedChanges = function() return false end,
    SetSelection = function(_, _, entryID) rune = entryID; return true end,
    CommitConfig = function() return true end,
    GetEntryInfo = function() end,
}
LuckyGrabbag = {
    PREFIX = "", Logger = function() return function() end end,
    Strings = { omniumFolio = { restored = "%s %s", unknownRune = "rune" } },
}
dofile("src/TraitUtils.lua")
dofile("src/features/OmniumFolio.lua")

local realPrint = print
print = function() end
local charDB = { omniumFolioBySpec = { [2] = { [1] = 102 } } }
LuckyGrabbag.OmniumFolio:Init({ omniumFolioPerSpec = true }, charDB)
fired(nil, "PLAYER_ENTERING_WORLD")
assert(charDB.omniumFolioBySpec[1][1] == 101, "the runes in use are saved for the current spec")

specID = 2
fired(nil, "TRAIT_CONFIG_UPDATED", 7)
assert(charDB.omniumFolioBySpec[2][1] == 102, "the new spec's runes must survive an update sent before the spec change")
fired(nil, "PLAYER_SPECIALIZATION_CHANGED", "player")
later()
assert(rune == 102, "and be put back after it")

rune = 101
fired(nil, "TRAIT_CONFIG_UPDATED", 7)
assert(charDB.omniumFolioBySpec[2][1] == 101, "a rune picked by hand is remembered")
realPrint("OmniumFolio: all checks passed")
