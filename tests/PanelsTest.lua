-- luacheck: globals LuckyGrabbag CreateFrame UIParent GameTooltip InCombatLockdown

-- Builds the floating panels and list windows on a stand-in client, so a helper
-- they share cannot break one of them unseen, and drags one around the screen.

local frames = {}
local Region = {}
-- Anything not modelled does nothing, so the test only fails on the addon.
Region.__index = function(_, key)
    return Region[key] or (type(key) == "string" and key:match("^[A-Z]") and function() end) or nil
end
function Region:Show() self.shown = true end
function Region:Hide() self.shown = false end
function Region:IsShown() return self.shown end
function Region:SetText(text) self.text = text end
function Region:SetPoint(...) self.point = { ... } end
function Region:GetPoint() return table.unpack(self.point) end
function Region:SetScript(script, handler) self.scripts[script] = handler end
function Region:StartMoving() self.moving = true end
function Region:StopMovingOrSizing() self.moving = false end
function Region:IsProtected() return self.protected or false end
function Region:GetFrameLevel() return 1 end
function Region:GetWidth() return 42 end
local function newRegion(parent)
    return setmetatable({ shown = true, scripts = {}, parent = parent }, Region)
end
function Region:CreateFontString() return newRegion(self) end
function Region:CreateTexture() return newRegion(self) end

function CreateFrame(_, name, parent)
    local frame = newRegion(parent)
    frame.name = name
    frames[#frames + 1] = frame
    return frame
end
local function named(name)
    for _, frame in ipairs(frames) do
        if frame.name == name then return frame end
    end
    error("no frame named " .. name, 2)
end

UIParent = CreateFrame("Frame", "UIParent")
GameTooltip = CreateFrame("GameTooltip")
local inCombat = false
function InCombatLockdown() return inCombat end

local colour = setmetatable({}, { __index = function() return { 1, 1, 1, 1 } end })
_G.LuckyUI = {
    C = colour, BODY_FONT = "body", TITLE_FONT = "title",
    CreateWindow = function(name)
        local window = CreateFrame("Frame", name, UIParent)
        return window, CreateFrame("Frame", nil, window)
    end,
    CreateButton = function(parent) return CreateFrame("Button", nil, parent) end,
    CreateInput = function(parent) return CreateFrame("EditBox", nil, parent) end,
}
_G.LuckyLog = { New = function() return function() end end }
_G.LuckyStrings = { New = function(_, tbl) return tbl end }
_G.Enum = { BagIndex = { ReagentBag = 5 } }

dofile("src/Strings.lua")
dofile("src/UIHelpers.lua")

-- A frame starts at its default place and comes back where it was dropped.
LuckyGrabbag.db = {}
local closed = false
local function openPanel()
    return LuckyGrabbag.CreateOverlayPanel({
        name = "Panel", title = "Title", padding = 10, dbKey = "panelPos",
        point = "RIGHT", x = -260, y = 100, onClose = function() closed = true end,
    })
end
local panel = openPanel()
assert(panel.point[1] == "RIGHT" and panel.point[4] == -260 and panel.point[5] == 100, "opens at its default place")
assert(panel.shown == false, "and stays hidden until it is wanted")
panel.scripts.OnDragStart(panel)
assert(panel.moving, "a right-drag moves it")
panel.point = { "TOPLEFT", UIParent, "BOTTOMLEFT", 12, 34 }
panel.scripts.OnDragStop(panel)
assert(not panel.moving and LuckyGrabbag.db.panelPos.x == 12, "and dropping it is remembered")
local reopened = openPanel()
assert(reopened.point[1] == "TOPLEFT" and reopened.point[3] == "BOTTOMLEFT" and reopened.point[5] == 34,
    "so it comes back there")
for _, frame in ipairs(frames) do
    if frame.parent == panel and frame.scripts.OnClick then frame.scripts.OnClick(frame) end
end
assert(closed, "the x closes it")

-- The game refuses to move a frame holding secure buttons in combat.
local bar, handle = CreateFrame("Frame"), CreateFrame("Button")
LuckyGrabbag.EnableScreenDrag(handle, bar, "barPos")
bar.protected, inCombat = true, true
handle.scripts.OnDragStart(handle)
bar.point = { "TOP", UIParent, "TOP", 1, 2 }
handle.scripts.OnDragStop(handle)
assert(not bar.moving and not LuckyGrabbag.db.barPos, "a protected bar stays put in combat")
inCombat = false
handle.scripts.OnDragStart(handle)
assert(bar.moving, "and moves once the fight is over")
bar.protected, inCombat, bar.moving = false, true, false
handle.scripts.OnDragStart(handle)
assert(bar.moving, "a bar without secure buttons moves any time")
inCombat = false

-- The delve bar used to be a lone map button, whose place it still honours.
LuckyGrabbag.db = { delveMapPos = { point = "TOP", relPoint = "TOP", x = 5, y = -6 } }
dofile("src/features/DelveBar.lua")
local button = CreateFrame("Button")
LuckyGrabbag.DelveBar:Add(button)
local delveBar = named("LGB_DelveBar")
assert(delveBar.point[1] == "TOP" and delveBar.point[4] == 5, "an old map button's place carries over")
button.scripts.OnDragStart(button)
delveBar.point = { "LEFT", UIParent, "LEFT", 7, 8 }
button.scripts.OnDragStop(button)
assert(LuckyGrabbag.db.delveBarPos.x == 7 and LuckyGrabbag.db.delveMapPos.x == 5, "a drag saves the bar's own")

local window, titleBar = _G.LuckyUI.CreateWindow("Window")
local body, desc = LuckyGrabbag.CreateWindowBody(window, titleBar, "What this lists", "Subtitle")
assert(body.parent == window and desc.parent == body and desc.text == "What this lists", "a window gets its body")

print("PanelsTest: all checks passed")
