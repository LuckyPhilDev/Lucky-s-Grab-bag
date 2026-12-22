-- Lucky's Grab-bag: Shared utilities and UI helpers
LuckyGrabbag = LuckyGrabbag or {}

LuckyGrabbag.PREFIX = LuckyGrabbag.Strings.addon.prefix

local function IsDevMode()
    local db = LuckyGrabbag.db
    return db and db.devMode
end

local _devLog = LuckyLog:New(LuckyGrabbag.PREFIX, IsDevMode)

--- Extra arguments are passed to msg:format() only when dev mode is on, so hot
--- paths can log without building strings for nobody.
---@param tag string
---@param msg string
function LuckyGrabbag.DevLog(tag, msg, ...)
    if not IsDevMode() then return end
    if select("#", ...) > 0 then msg = msg:format(...) end
    _devLog("|cffaaaaaa[" .. tag .. "]|r " .. msg)
end

--- Returns a DevLog bound to one feature's tag, for the one-liner at the top
--- of each feature file: local DevLog = LuckyGrabbag.Logger("FeatureName")
---@param tag string
---@return fun(msg: string, ...: any)
function LuckyGrabbag.Logger(tag)
    return function(msg, ...) LuckyGrabbag.DevLog(tag, msg, ...) end
end

function LuckyGrabbag.IsMerchantItemButton(frame)
    local name = frame and frame.GetName and frame:GetName()
    return name and (
        name:match("^MerchantItem%d+ItemButton$") -- Blizzard
        or name:match("^KrowiEVU_MerchantItem%d+ItemButton$") -- Krowi's Extended Vendor UI
    ) ~= nil
end

local GROUP_INSTANCE_TYPES = { party = true, raid = true, scenario = true }

--- Instance type for windows that only make sense in group content, or nil
--- when the player is somewhere else. An allowlist, so new game modes stay out
--- until they are added deliberately.
---
--- GetInstanceInfo and IsInInstance can disagree, and hybrid content is where
--- it bites: a housing Decor Duel reports "pvp" from the first and "scenario"
--- from the second. Both have to agree before content counts.
---@return string|nil
function LuckyGrabbag.GroupInstanceType()
    local _, infoType = GetInstanceInfo()
    local _, inInstanceType = IsInInstance()
    if infoType ~= inInstanceType then return nil end
    return GROUP_INSTANCE_TYPES[infoType] and infoType or nil
end

local REAGENT_BAG = Enum.BagIndex.ReagentBag

-- Every bag an item you carry can be in, the reagent bag included when one is equipped.
function LuckyGrabbag.GetPlayerBagIDs()
    local ids = {}
    for bag = 0, NUM_BAG_SLOTS do ids[#ids + 1] = bag end
    if (C_Container.GetContainerNumSlots(REAGENT_BAG) or 0) > 0 then
        ids[#ids + 1] = REAGENT_BAG
    end
    return ids
end

-- opts: parent, name, template, size, texture, and tooltip(button) filling GameTooltip.
function LuckyGrabbag.CreateIconButton(opts)
    local tooltip = opts.tooltip
    return LuckyUI.CreateActionButton(opts.parent, {
        name     = opts.name,
        template = opts.template,
        size     = opts.size,
        texture  = opts.texture,
        tooltip  = tooltip and function(_, button) tooltip(button) end,
    })
end

--- Makes a container frame draggable via right-click on its child buttons.
--- Position is saved relative to an anchor frame so buttons follow the window.
---
--- After calling this, use `container:RegisterDraggable(button)` on each child.
--- Call `container:RestorePosition()` when the anchor frame is shown, to re-anchor
--- after the anchor moves (e.g. when the Auction House reopens).
---
---@param container Frame       the group container to move
---@param anchorFrame Frame     the window to anchor relative to (e.g. AuctionHouseFrame)
---@param dbKey string          key in LuckyGrabbagDB for the saved offset table {x, y}
---@param defaultX number       default x offset from anchor's TOPRIGHT
---@param defaultY number       default y offset from anchor's TOPRIGHT
function LuckyGrabbag.EnableGroupDrag(container, anchorFrame, dbKey, defaultX, defaultY)
    container:SetMovable(true)
    container:SetClampedToScreen(true)

    local function Restore()
        container:ClearAllPoints()
        local pos = LuckyGrabbag.db and LuckyGrabbag.db[dbKey]
        container:SetPoint("TOPLEFT", anchorFrame, "TOPRIGHT",
            pos and pos.x or defaultX,
            pos and pos.y or defaultY)
    end

    local function Save()
        if not LuckyGrabbag.db then return end
        local left = container:GetLeft()
        local top  = container:GetTop()
        local aRight = anchorFrame:GetRight()
        local aTop   = anchorFrame:GetTop()
        if left and top and aRight and aTop then
            LuckyGrabbag.db[dbKey] = { x = left - aRight, y = top - aTop }
        end
    end

    function container:RestorePosition()
        Restore()
    end

    function container:RegisterDraggable(button)
        button:RegisterForDrag("RightButton")
        button:HookScript("OnDragStart", function() container:StartMoving() end)
        button:HookScript("OnDragStop", function()
            container:StopMovingOrSizing()
            Save()
            Restore() -- re-anchor so the group continues to follow the window
        end)
    end

    Restore()
end

--- Remembers where on screen the player left a frame, under dbKey.
function LuckyGrabbag.SavePosition(frame, dbKey)
    local point, _, relPoint, x, y = frame:GetPoint()
    LuckyGrabbag.db[dbKey] = { point = point, relPoint = relPoint, x = x, y = y }
end

--- Puts a frame where the player left it, or at the given spot the first time.
function LuckyGrabbag.RestorePosition(frame, dbKey, point, x, y)
    local pos = LuckyGrabbag.db[dbKey]
    if pos then
        frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    else
        frame:SetPoint(point, UIParent, point, x, y)
    end
end

--- Lets a right-drag on handle (the frame itself, or a button on it) move the
--- frame around the screen, and remembers where it was dropped.
function LuckyGrabbag.EnableScreenDrag(handle, frame, dbKey)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    handle:RegisterForDrag("RightButton")
    local moving = false
    handle:SetScript("OnDragStart", function()
        -- A frame holding secure buttons cannot be moved in combat.
        if frame:IsProtected() and InCombatLockdown() then return end
        frame:StartMoving()
        moving = true
    end)
    handle:SetScript("OnDragStop", function()
        if not moving then return end
        moving = false
        frame:StopMovingOrSizing()
        LuckyGrabbag.SavePosition(frame, dbKey)
    end)
end

--- The small dark gold-edged panel that floats over the game, with a title and
--- a close button. opts: name, title, padding, dbKey, point, x, y (where it
--- starts out) and onClose.
function LuckyGrabbag.CreateOverlayPanel(opts)
    local C = LuckyUI.C
    local f = CreateFrame("Frame", opts.name, UIParent, "BackdropTemplate")
    LuckyGrabbag.RestorePosition(f, opts.dbKey, opts.point, opts.x, opts.y)
    f:SetBackdrop({
        bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets   = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f:SetBackdropColor(C.bgDark[1], C.bgDark[2], C.bgDark[3], 0.92)
    f:SetBackdropBorderColor(C.goldAccent[1], C.goldAccent[2], C.goldAccent[3], 1)
    f:EnableMouse(true)
    LuckyGrabbag.EnableScreenDrag(f, f, opts.dbKey)
    f:SetFrameStrata("LOW")
    f:Hide()

    local title = f:CreateFontString(nil, "OVERLAY")
    title:SetFont(LuckyUI.TITLE_FONT, 11, "")
    title:SetPoint("TOPLEFT", opts.padding, -opts.padding)
    title:SetTextColor(C.goldPrimary[1], C.goldPrimary[2], C.goldPrimary[3])
    title:SetText(opts.title)

    local close = CreateFrame("Button", nil, f)
    close:SetSize(16, 16)
    close:SetPoint("TOPRIGHT", -4, -4)
    local highlight = close:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(C.highlight[1], C.highlight[2], C.highlight[3], C.highlight[4])
    local label = close:CreateFontString(nil, "OVERLAY")
    label:SetFont(LuckyUI.BODY_FONT, 13, "")
    label:SetAllPoints()
    label:SetJustifyH("CENTER")
    label:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
    label:SetText("x")
    close:SetScript("OnClick", opts.onClose)
    close:SetScript("OnEnter", function()
        label:SetTextColor(C.textLight[1], C.textLight[2], C.textLight[3])
    end)
    close:SetScript("OnLeave", function()
        label:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
    end)
    return f
end

--- Fills a LuckyUI window under its title bar: a body frame with a two-line
--- description at the top, and optionally a subtitle in the title bar. Returns
--- the body and the description, which the rest of the window hangs from.
function LuckyGrabbag.CreateWindowBody(window, titleBar, description, subtitle)
    local C = LuckyUI.C
    if subtitle then
        local text = titleBar:CreateFontString(nil, "OVERLAY")
        text:SetFont(LuckyUI.BODY_FONT, 11, "")
        text:SetPoint("RIGHT", -36, 0)
        text:SetText(subtitle)
        text:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
    end

    local body = CreateFrame("Frame", nil, window)
    body:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    body:SetPoint("BOTTOMRIGHT", 0, 0)

    local desc = body:CreateFontString(nil, "OVERLAY")
    desc:SetFont(LuckyUI.BODY_FONT, 12, "")
    desc:SetTextColor(C.textLight[1], C.textLight[2], C.textLight[3])
    desc:SetSpacing(3)
    desc:SetPoint("TOPLEFT", 14, -14)
    desc:SetPoint("TOPRIGHT", -14, -14)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetHeight(34)
    desc:SetText(description)
    return body, desc
end
