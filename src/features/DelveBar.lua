LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.DelveBar = {}

local BUTTON_SIZE = 42
local SPACING = 4

local bar
local buttons = {}

local function GetBar()
    if bar then return bar end
    bar = CreateFrame("Frame", "LGB_DelveBar", UIParent)
    bar:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    bar:SetFrameStrata("HIGH")
    -- Falls back to where the lone map button used to sit.
    local key = LuckyGrabbag.db.delveBarPos and "delveBarPos" or "delveMapPos"
    LuckyGrabbag.RestorePosition(bar, key, "CENTER", 0, 200)
    return bar
end

function LuckyGrabbag.DelveBar:Add(btn)
    btn:SetParent(GetBar())
    LuckyGrabbag.EnableScreenDrag(btn, bar, "delveBarPos")
    btn:Hide()
    buttons[#buttons + 1] = btn
end

-- Anchoring secure buttons is protected, so only call this out of combat.
function LuckyGrabbag.DelveBar:Layout()
    local x = 0
    for _, btn in ipairs(buttons) do
        if btn:IsShown() then
            btn:ClearAllPoints()
            btn:SetPoint("LEFT", bar, "LEFT", x, 0)
            x = x + btn:GetWidth() + SPACING
        end
    end
    bar:SetWidth(math.max(BUTTON_SIZE, x - SPACING))
end
