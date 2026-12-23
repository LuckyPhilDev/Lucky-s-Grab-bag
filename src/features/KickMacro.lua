-- Lucky's Grab-bag: Create a class-appropriate kick macro in character slots
LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.KickMacro = {}

local MAX_ACCOUNT_MACROS = 120

local MACRO_BODY = table.concat({
    "#showtooltip %s",
    "/cast [@focus,exists,nodead,harm] %s",
    "/stopmacro [@focus,exists,nodead,harm]",
    "/focus target",
    "/cleartarget",
    "/targetenemy",
    "/cast %s",
    "/target focus",
    "/clearfocus",
    "/startattack",
}, "\n")

-- By ID, so the macro names the spell in the client's own language.
local PUMMEL, REBUKE, KICK, WIND_SHEAR, COUNTERSPELL = 6552, 96231, 1766, 57994, 2139
local SPEAR_HAND_STRIKE, SKULL_BASH, DISRUPT, MIND_FREEZE, QUELL = 116705, 106839, 183752, 47528, 351338
local MUZZLE, COUNTER_SHOT, AXE_TOSS, SPELL_LOCK, SILENCE = 187707, 147362, 89766, 19647, 15487

local function GetInterruptSpellID()
    local _, classToken = UnitClass("player")
    local specIndex = C_SpecializationInfo.GetSpecialization()
    local specID = specIndex and select(1, C_SpecializationInfo.GetSpecializationInfo(specIndex))

    if classToken == "HUNTER" then
        -- Survival (255) uses Muzzle; Beast Mastery (253) and Marksmanship (254) use Counter Shot
        return (specID == 255) and MUZZLE or COUNTER_SHOT
    elseif classToken == "WARLOCK" then
        -- Demonology (266) uses Axe Toss via Felguard; others use Spell Lock via Felhunter
        return (specID == 266) and AXE_TOSS or SPELL_LOCK
    elseif classToken == "PRIEST" then
        -- Only Shadow (258) has an interrupt
        return (specID == 258) and SILENCE or nil
    end

    local spells = {
        WARRIOR     = PUMMEL,
        PALADIN     = REBUKE,
        ROGUE       = KICK,
        SHAMAN      = WIND_SHEAR,
        MAGE        = COUNTERSPELL,
        MONK        = SPEAR_HAND_STRIKE,
        DRUID       = SKULL_BASH,
        DEMONHUNTER = DISRUPT,
        DEATHKNIGHT = MIND_FREEZE,
        EVOKER      = QUELL,
    }
    return spells[classToken]
end

local function MacroExists(name)
    local numGeneral, numCharacter = GetNumMacros()
    for i = 1, numGeneral do
        if GetMacroInfo(i) == name then return true end
    end
    for i = MAX_ACCOUNT_MACROS + 1, MAX_ACCOUNT_MACROS + numCharacter do
        if GetMacroInfo(i) == name then return true end
    end
    return false
end

function LuckyGrabbag.KickMacro:Create()
    local S = LuckyGrabbag.Strings
    local prefix = S.addon.prefix

    if InCombatLockdown() then
        print(prefix .. " " .. S.kickMacro.inCombat)
        return
    end

    local spellID = GetInterruptSpellID()
    local spell = spellID and C_Spell.GetSpellName(spellID)
    if not spell then
        print(prefix .. " " .. S.kickMacro.noInterrupt)
        return
    end

    if MacroExists("Kick") then
        print(prefix .. " " .. S.kickMacro.alreadyExists)
        return
    end

    local body = string.format(MACRO_BODY, spell, spell, spell)
    local idx = CreateMacro("Kick", "INV_Misc_QuestionMark", body, true)
    if not idx or idx == 0 then
        print(prefix .. " " .. S.kickMacro.slotsFull)
    else
        print(prefix .. " " .. string.format(S.kickMacro.created, spell))
    end
end
