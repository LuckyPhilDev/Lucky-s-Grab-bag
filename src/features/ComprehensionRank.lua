-- luacheck: globals C_SkillInfo C_Texture
if not LuckyUtils.IsForever() then return end

LuckyGrabbag.ComprehensionRank = {}

local ComprehensionRank = LuckyGrabbag.ComprehensionRank

local COMPREHEND_SCROLL_SPELL_ID = 1296017

-- Four cards fill the row Blizzard gives three; widths keep Blizzard's 6px overlap.
local CARD_WIDTH, CARD_HEIGHT, CARD_OVERLAP = 170, 275, -6
local BAR_WIDTH = 136
local BLIZZARD_CARD_WIDTH, BLIZZARD_BAR_WIDTH, BLIZZARD_TEXT_WIDTH = 225, 190, 175

-- Sizes are the 1x atlas sizes: atlas info reports the 2x texture on high-resolution screens.
-- The Research art is cropped around its illustration so it fills the card like Cooking's, and has no gold frame, so the frame of Blizzard's plain card is laid over it; the inset keeps it inside that frame's see-through rim.
local RESEARCH_ART = { atlas = "Profession-background-card-Research", width = 360, height = 484, left = 92, top = 76, right = 338, bottom = 484, inset = 5 }
local CARD_FRAME = { atlas = "Profession-overview-Card", width = 664, height = 142, edge = 10, frameOnly = true }
local BAR_BORDER_EDGE = 8
local BLIZZARD_CARDS = {
    SecondaryProfession1 = { atlas = "Profession-overview-card-generic-Cooking", width = 225, height = 275, edge = 16 },
    SecondaryProfession2 = { atlas = "Profession-overview-card-generic-Fishing", width = 225, height = 275, edge = 16 },
    SecondaryProfession3 = { atlas = "Profession-overview-card-generic-FirstAid", width = 225, height = 275, edge = 16 },
}

local db
local card
local narrowed = false
local skillID
local slices = {}
local events = CreateFrame("Frame")

-- Blizzard hides the Class Skills category from every skill list, so the line is found by the name its spell carries.
local function FindSkill()
    if skillID then return C_SkillInfo.GetSkillLineInfoByID(skillID) end
    local name = C_Spell.GetSpellSubtext(COMPREHEND_SCROLL_SPELL_ID)
    if not name or name == "" then return end
    for index = 1, C_SkillInfo.GetNumSkillLines() do
        local info = C_SkillInfo.GetSkillLineInfo(index)
        if info and not info.isHeader and info.name == name then
            skillID = info.skillID
            return info
        end
    end
end

-- Border edges keep their size; the middle is cropped when the card is smaller than the art and stretched when larger.
local function Spans(size, artSize, edge)
    local middle = math.min(size, artSize) - 2 * edge
    local start = (artSize - middle) / 2
    return {
        { from = 0, to = edge, at = 0, size = edge },
        { from = start, to = start + middle, at = edge, size = size - 2 * edge, middle = true },
        { from = artSize - edge, to = artSize, at = size - edge, size = edge },
    }
end

local function SliceArt(frame, art, width, height)
    local info = C_Texture.GetAtlasInfo(art.atlas)
    local made = {}
    if not info then return made end
    local u = (info.rightTexCoord - info.leftTexCoord) / art.width
    local v = (info.bottomTexCoord - info.topTexCoord) / art.height
    local sublevel = art.frameOnly and 1 or 0
    for _, col in ipairs(Spans(width, art.width, art.edge)) do
        for _, row in ipairs(Spans(height, art.height, art.edge)) do
            if not (art.frameOnly and col.middle and row.middle) then
                local tex = frame:CreateTexture(nil, "BACKGROUND", nil, sublevel)
                tex:SetTexture(info.file)
                tex:SetTexCoord(info.leftTexCoord + col.from * u, info.leftTexCoord + col.to * u,
                    info.topTexCoord + row.from * v, info.topTexCoord + row.to * v)
                tex:SetSize(col.size, row.size)
                tex:SetPoint("TOPLEFT", frame, "TOPLEFT", col.at, -row.at)
                made[#made + 1] = tex
            end
        end
    end
    return made
end

local function CropArt(frame, art)
    local info = C_Texture.GetAtlasInfo(art.atlas)
    if not info then return end
    local u = (info.rightTexCoord - info.leftTexCoord) / art.width
    local v = (info.bottomTexCoord - info.topTexCoord) / art.height
    local tex = frame:CreateTexture(nil, "BACKGROUND")
    tex:SetTexture(info.file)
    tex:SetTexCoord(info.leftTexCoord + art.left * u, info.leftTexCoord + art.right * u,
        info.topTexCoord + art.top * v, info.topTexCoord + art.bottom * v)
    tex:SetPoint("TOPLEFT", art.inset, -art.inset)
    tex:SetPoint("BOTTOMRIGHT", -art.inset, art.inset)
end

local function FitBar(bar, width)
    bar:SetWidth(width)
    bar.Background:SetWidth(width)
    bar.Border:SetWidth(width)
    -- Squeezed whole, the border's 1px end lines fall between screen pixels and vanish, so its ends keep their size.
    bar.Border:SetTextureSliceMargins(BAR_BORDER_EDGE, 0, BAR_BORDER_EDGE, 0)
    -- The bar only resizes its fill when the skill changes, so a bar already drawn needs it redone here.
    if bar.ratio then bar.Mask:SetWidth(bar:GetMaskWidth(bar.ratio)) end
end

local function SetBlizzardCards(content, narrow)
    for key, art in pairs(BLIZZARD_CARDS) do
        local blizzardCard = content[key]
        if narrow and not slices[key] then slices[key] = SliceArt(blizzardCard, art, CARD_WIDTH, CARD_HEIGHT) end
        blizzardCard:SetWidth(narrow and CARD_WIDTH or BLIZZARD_CARD_WIDTH)
        blizzardCard.Background:SetShown(not narrow)
        for _, tex in ipairs(slices[key] or {}) do tex:SetShown(narrow) end
        blizzardCard.missingText:SetWidth(narrow and CARD_WIDTH - 50 or BLIZZARD_TEXT_WIDTH)
        FitBar(blizzardCard.StatusBar, narrow and BAR_WIDTH or BLIZZARD_BAR_WIDTH)
    end
    narrowed = narrow
end

local function CreateRankBar(parent)
    local bar = CreateFrame("Frame", nil, parent, "ProfessionsRankBarTemplate")
    -- Same settings Blizzard gives the secondary profession bars; ownerManagesEvents stops it tracking the open trade skill.
    bar.overrideBorderAtlas = "Profession-ProgressBar-frame"
    bar.overrideBackgroundAtlas = "Profession-ProgressBar-BG"
    bar.overrideWidth = BAR_WIDTH
    bar.overrideFillAnchorLeft = 2
    bar.overrideMaskRightOffset = -5
    bar.ownerManagesEvents = true
    bar:OnLoad()
    bar:UnregisterAllEvents()
    bar:SetFrameStrata("HIGH")
    -- The template's rank text frame has a fixed level that sits under the bar art when built from Lua.
    bar.Rank:SetFrameLevel(bar:GetFrameLevel() + 5)
    bar.ExpansionDropdownButton:Hide()
    FitBar(bar, BAR_WIDTH)
    bar:SetPoint("TOP", parent, "TOP", 0, -47)
    return bar
end

local function CreateSpellButton(parent)
    local button = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate")
    button:SetSize(40, 40)
    button:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 20, 25)
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "spell")
    button:SetAttribute("spell", COMPREHEND_SCROLL_SPELL_ID)

    local icon = button:CreateTexture(nil, "BORDER")
    icon:SetAllPoints()
    icon:SetTexture(C_Spell.GetSpellTexture(COMPREHEND_SCROLL_SPELL_ID))
    local mask = button:CreateMaskTexture()
    mask:SetAtlas("SquareMask")
    mask:SetPoint("TOPLEFT", 3, -3)
    mask:SetPoint("BOTTOMRIGHT", -3, 3)
    icon:AddMaskTexture(mask)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetAtlas("Professions-Slot-Frame")
    border:SetAllPoints()
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local label = button:CreateFontString(nil, "BORDER", "GameFontNormal")
    label:SetWidth(100)
    label:SetJustifyH("LEFT")
    label:SetPoint("LEFT", button, "RIGHT", 5, 0)
    label:SetText(C_Spell.GetSpellName(COMPREHEND_SCROLL_SPELL_ID))

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(COMPREHEND_SCROLL_SPELL_ID)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
end

local function CreateCard(content)
    card = CreateFrame("Frame", nil, content)
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    card:SetPoint("TOPLEFT", content.SecondaryProfession3, "TOPRIGHT", CARD_OVERLAP, 0)
    CropArt(card, RESEARCH_ART)
    SliceArt(card, CARD_FRAME, CARD_WIDTH, CARD_HEIGHT)
    card.Name = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.Name:SetPoint("TOP", card, "TOP", 0, -25)
    card.Bar = CreateRankBar(card)
    CreateSpellButton(card)
end

local function UpdateCard()
    local info = card and card:IsShown() and FindSkill()
    if not info then return end
    card.Name:SetText(info.name)
    -- profession must be non-nil: the bar only sets its fill art when this changes, and its default is nil.
    card.Bar:Update({
        profession     = "comprehension",
        professionName = info.name,
        skillLevel     = info.rank,
        maxSkillLevel  = info.maxRank,
        skillModifier  = info.modifier,
    })
    -- The card title already names the skill, so the bar drops it when the full text would overrun the bar.
    local text = card.Bar.Rank.Text
    if text:GetStringWidth() > BAR_WIDTH - 12 then text:SetText(("%d/%d"):format(info.rank, info.maxRank)) end
end

-- The card holds a secure button and Blizzard's cards hold secure spell buttons, so layout waits for combat to end.
local function ApplyLayout()
    local page = ProfessionsFrame and ProfessionsFrame.BookPage
    if not page then return end
    if InCombatLockdown() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local content = page.ProfessionsContentFrame
    local show = db.showComprehensionRank and FindSkill() ~= nil
    if show and not card then CreateCard(content) end
    if show ~= narrowed then SetBlizzardCards(content, show) end
    if card then card:SetShown(show) end
    UpdateCard()
end

events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        events:UnregisterEvent(event)
        ApplyLayout()
    else
        UpdateCard()
    end
end)

local function HookBookPage()
    local page = ProfessionsFrame.BookPage
    page:HookScript("OnShow", function()
        events:RegisterEvent("SKILL_LINES_CHANGED")
        ApplyLayout()
    end)
    page:HookScript("OnHide", function() events:UnregisterEvent("SKILL_LINES_CHANGED") end)
    -- Narrowing before the page first shows lets Blizzard size its bars for the new width.
    ApplyLayout()
end

function ComprehensionRank:ApplySetting()
    if card or db.showComprehensionRank then ApplyLayout() end
end

function ComprehensionRank:Init(database)
    db = database
    if select(2, UnitClass("player")) ~= "MAGE" then return end
    EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", HookBookPage)
end
