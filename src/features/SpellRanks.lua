if not LuckyUtils.IsForever() then return end

LuckyGrabbag.SpellRanks = {}

local SpellRanks = LuckyGrabbag.SpellRanks
local db
local highestRank, labels = {}, {}

-- Subtexts are localized ("Rank 3"), but every locale carries the number.
local function RankOf(subtext)
    return tonumber(subtext and subtext:match("%d+"))
end

local function ScanSpellBook()
    wipe(highestRank)
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        for index = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
            local item = C_SpellBook.GetSpellBookItemInfo(index, bank)
            local rank = item and RankOf(item.subName)
            if rank and rank > (highestRank[item.name] or 0) then highestRank[item.name] = rank end
        end
    end
end

local function Label(button)
    if labels[button] then return labels[button] end
    local fs = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmallOutline")
    fs:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 2, 2)
    fs:SetDrawLayer("OVERLAY", 7)
    labels[button] = fs
    return fs
end

local function UpdateButton(button, kind, id)
    local rank = db.showSpellRanks and kind == "spell" and RankOf(C_Spell.GetSpellSubtext(id))
    if rank and rank < (highestRank[C_Spell.GetSpellName(id)] or 0) then
        local fs = Label(button)
        fs:SetText(LuckyGrabbag.Strings.spellRanks.badge:format(rank))
        fs:Show()
    elseif labels[button] then
        labels[button]:Hide()
    end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function()
    ScanSpellBook()
    LuckyGrabbag.ActionButtons.Refresh()
end)

function SpellRanks:ApplySetting()
    if db.showSpellRanks then
        events:RegisterEvent("SPELLS_CHANGED")
        ScanSpellBook()
    else
        events:UnregisterEvent("SPELLS_CHANGED")
    end
    LuckyGrabbag.ActionButtons.Refresh()
end

function SpellRanks:Init(database)
    db = database
    LuckyGrabbag.ActionButtons.Watch(UpdateButton)
    self:ApplySetting()
end
