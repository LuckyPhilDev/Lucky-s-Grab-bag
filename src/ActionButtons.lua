-- Bar addons build their buttons differently (Blizzard's template keeps the slot in .action,
-- LibActionButton in _state_action), so find them by those fields rather than by addon.
LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.ActionButtons = {}

local ActionButtons = LuckyGrabbag.ActionButtons
local buttons, listeners = {}, {}

local function ActionSlot(button)
    if button._state_type then
        return button._state_type == "action" and tonumber(button._state_action) or nil
    end
    return tonumber(button.action)
end

-- ponytail: walks every frame, so only on entering the world; bars built later are picked up on the next load screen.
local function Collect()
    wipe(buttons)
    local frame = EnumerateFrames()
    while frame do
        if frame.icon and frame.GetObjectType and frame:GetObjectType() == "CheckButton" and ActionSlot(frame) then
            buttons[#buttons + 1] = frame
        end
        frame = EnumerateFrames(frame)
    end
end

local function Notify()
    for _, button in ipairs(buttons) do
        local kind, id = GetActionInfo(ActionSlot(button) or 0)
        for _, listener in ipairs(listeners) do listener(button, kind, id) end
    end
end

local queued = false

function ActionButtons.Refresh()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        Notify()
    end)
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then Collect() end
    ActionButtons.Refresh()
end)

function ActionButtons.Watch(listener)
    listeners[#listeners + 1] = listener
    if #listeners > 1 then return end
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    events:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
    events:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
end
