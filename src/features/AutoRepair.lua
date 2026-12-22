-- Lucky's Grab-bag: Auto-repair gear at vendors
LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.AutoRepair = {}

local db

local DevLog = LuckyGrabbag.Logger("AutoRepair")

local FormatCost = LuckyUtils.FormatMoney

-- The guild pays the whole bill or none of it. A withdrawal limit of -1 is no limit.
local function GuildCanPay(cost)
    if not CanGuildBankRepair() then return false end
    local allowance = GetGuildBankWithdrawMoney()
    return (allowance == -1 or allowance >= cost) and GetGuildBankMoney() >= cost
end

local function TryRepair()
    if not db.autoRepair then return end

    local cost, canRepair = GetRepairAllCost()
    if not canRepair or cost == 0 then
        DevLog("Nothing to repair (cost=" .. tostring(cost) .. " canRepair=" .. tostring(canRepair) .. ")")
        return
    end

    local useGuild = db.autoRepairUseGuildFunds and GuildCanPay(cost)
    RepairAllItems(useGuild)
    -- The game shows its own error for this.
    if not useGuild and GetMoney() < cost then return end

    local S = LuckyGrabbag.Strings.autoRepair
    local source = useGuild and S.guildFunds or S.personalFunds
    print(LuckyGrabbag.PREFIX .. " " .. string.format(S.repaired, FormatCost(cost), source))
    DevLog("Repaired for " .. FormatCost(cost) .. " from " .. source)
end

function LuckyGrabbag.AutoRepair:Init(database)
    db = database
    DevLog("Init called")

    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("MERCHANT_SHOW")
    eventFrame:SetScript("OnEvent", function(_, event)
        DevLog("Event: " .. event)
        TryRepair()
    end)
end
