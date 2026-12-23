-- The kick macro names the interrupt in the player's language and waits for combat to end.
-- Run from the addon root: lua tests/KickMacroTest.lua
local class, spec, combat, made, said = "WARRIOR", 71, false, nil, nil
function UnitClass() return class, class end
function InCombatLockdown() return combat end
function GetNumMacros() return 0, 0 end
function GetMacroInfo() end
function CreateMacro(_, _, body) made = body; return 121 end
C_SpecializationInfo = {
    GetSpecialization = function() return 1 end,
    GetSpecializationInfo = function() return spec end,
}
C_Spell = { GetSpellName = function(id) return "Zauber" .. id end }
local realPrint = print
print = function(text) said = text end

LuckyGrabbag = { Strings = { addon = { prefix = "" }, kickMacro = {
    inCombat = "combat", noInterrupt = "none", alreadyExists = "exists", slotsFull = "full", created = "made %s",
} } }
dofile("src/features/KickMacro.lua")

local function create(newClass, newSpec)
    class, spec, made, said = newClass, newSpec, nil, nil
    LuckyGrabbag.KickMacro:Create()
end

create("WARRIOR", 71)
assert(made:find("/cast Zauber6552", 1, true), "the macro uses the client's own spell name")
create("HUNTER", 255)
assert(made:find("Zauber187707", 1, true), "Survival has its own interrupt")
create("PRIEST", 256)
assert(not made and said == " none", "a specialization with no interrupt gets no macro")
combat = true
create("WARRIOR", 71)
assert(not made and said == " combat", "no macro is made in combat")

realPrint("KickMacroTest passed")
