-- luacheck: globals LuckyGrabbag Enum AMMO_DAMAGE_TEMPLATE C_Item C_TooltipInfo

-- Covers features/EnchantStats.lua: the quality icon is lifted out of the name
-- so it can sit in its own column.
--
-- Run from the addon root: lua tests/EnchantStatsTest.lua

LuckyGrabbag = { EnchantStatsData = {}, Logger = function() return function() end end }
dofile("src/EnglishItemNames.lua")
dofile("src/features/EnchantStats.lua")

local Without = LuckyGrabbag.EnchantStats.WithoutQualityIcon
local ICON = "|A:Professions-ChatIcon-Quality-Tier3:17:15::1|a"

local text, found = Without("|cff0070ddEnchant Helm|r " .. ICON, ICON)
assert(text == "|cff0070ddEnchant Helm|r" and found)

text, found = Without("Enchant Helm", "")
assert(text == "Enchant Helm" and not found)

text, found = Without("Enchant Helm", ICON)
assert(text == "Enchant Helm" and not found)

-- With the icon on the left, anything else put in front of the name goes after it.
local Lead = LuckyGrabbag.EnchantStats.QualityLead
local SPACER = "|TInterface\\Common\\spacer:14:20|t"

local lead, rest, width = Lead({ luckyQualitySide = "left" }, SPACER .. "Enchant Helm")
assert(lead == SPACER and rest == "Enchant Helm" and width == 20)

lead, rest, width = Lead({ luckyQualitySide = "right" }, "Enchant Helm")
assert(lead == "" and rest == "Enchant Helm" and width == 0)

lead, rest, width = Lead({}, "Plain Cloth")
assert(lead == "" and rest == "Plain Cloth" and width == 0)

dofile("src/features/EnchantStatsData.lua")
local Data = LuckyGrabbag.EnchantStatsData
local SLOT = "Interface\\AddOns\\Luckys_Grab_Bag\\media\\icons\\enchant-slots\\"

assert(Data:SlotIcon(nil, "Enchant Ring - Thalassian Haste |A:Professions-ChatIcon-Quality-Tier3:17:15::1|a") == SLOT .. "ring")
assert(Data:SlotIcon(nil, "Sunfire Silk Spellthread") == SLOT .. "legs")
assert(Data:SlotIcon(nil, "Forest Hunter's Armor Kit") == SLOT .. "legs")
assert(Data:SlotIcon(nil, "Enchant Cloak - Anything") == nil)
assert(Data:SlotIcon(nil, "Quick Peridot") == nil)

-- In other languages the item ID gives the name to look up.
assert(Data:Resolve(240855, "Schneller Peridot") == "H", "a gem is recognised by its ID")
assert(Data:SlotIcon(240094, "Sonnenfeuerseidenzauberfaden") == SLOT .. "legs")
assert(Data:Resolve(1, "Quick Peridot") == "H", "an item not listed still goes by its name")
assert(LuckyGrabbag.EnglishItemName(1, "Wolle") == "Wolle" and LuckyGrabbag.EnglishItemName(nil, "Wolle") == "Wolle")

-- Every name a feature matches on has at least one listed item.
local listed = {}
for line in io.lines("src/EnglishItemNames.lua") do
    local name = line:match('^    %[%d+%] = "(.+)",$')
    if name then listed[#listed + 1] = name end
end
local function Listed(matches)
    for _, name in ipairs(listed) do if matches(name) then return true end end
end
for key in pairs(Data.byName) do
    assert(Listed(function(name) return Data:KeyFor(name) == key end), key .. " needs tools/generate_item_names.py run")
end
dofile("src/features/UseItemsData.lua")
for _, pattern in ipairs(LuckyGrabbag.UseItemsData.itemNamePatterns) do
    assert(Listed(function(name) return name:find(pattern, 1, true) end), pattern .. " needs tools/generate_item_names.py run")
end
assert(LuckyGrabbag.EnglishItemName(245755, "Abhandlung"):find(LuckyGrabbag.UseItemsData.treatisePattern, 1, true))
assert(LuckyGrabbag.EnglishItemName(256963, "Holz"):find("Lumber", 1, true))

Enum = { ItemClass = { Projectile = 6 } }
AMMO_DAMAGE_TEMPLATE = "Adds %s damage per second"
local ITEMS = {
    [2512] = { class = 6, lines = { "Rough Arrow", "Projectile", "Arrow", "Adds 1.5 damage per second" } },
    [9999] = { class = 6, lines = { "Odd Pellet", "Projectile" } },
    [2589] = { class = 7, lines = { "Linen Cloth", "Adds 1.5 damage per second" } },
}
C_Item = { GetItemInfoInstant = function(id) return nil, nil, nil, nil, nil, ITEMS[id].class end }
C_TooltipInfo = { GetItemByID = function(id)
    local lines = {}
    for i, line in ipairs(ITEMS[id].lines) do lines[i] = { leftText = line } end
    return { lines = lines }
end }
assert(Data:AmmoBonus(2512) == "+1.5")
assert(Data:AmmoBonus(9999) == nil)
assert(Data:AmmoBonus(2589) == nil)
assert(Data:AmmoBonus(nil) == nil)

print("EnchantStatsTest passed")
