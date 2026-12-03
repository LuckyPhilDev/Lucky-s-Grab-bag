-- Lucky's Grab-bag: Settings panel
LuckyGrabbag = LuckyGrabbag or {}
LuckyGrabbag.Settings = {}

function LuckyGrabbag.Settings:Init(db, charDB)
    local S = LuckyGrabbag.Strings
    local SS = S.settings
    local SH = S.stockistHandover
    -- Built before Warband Stockist loads, so this asks whether it is enabled.
    local stockistBank = LuckyGrabbag.AutoDepositUtils.StockistOwnsBank()

    local panel = LuckySettings:NewRichPanel(S.addon.title, {
        addonFolder    = "Luckys_Grab_Bag",
        imagesRoot     = "images",
        minVersion     = LuckyGrabbag.WHATS_NEW_MIN_VERSION,
        devMode        = {
            label    = SS.devMode.label,
            desc     = SS.devMode.desc,
            checked  = function() return db.devMode end,
            onToggle = function(checked) db.devMode = checked end,
        },
        minimapButton  = {
            label    = SS.minimapButton.label,
            desc     = SS.minimapButton.desc,
            checked  = function() return not (db.minimap or {}).hide end,
            onToggle = function(checked)
                if LuckyGrabbag.minimapButton then
                    LuckyGrabbag.minimapButton:SetShown_Persisted(checked)
                end
            end,
        },
    })
    self.category = panel.category
    self.panel = panel

    -- On WoW Forever, rows for systems it lacks are held back and shown greyed
    -- out in one group at the bottom, under a heading naming their usual group.
    local forever = not LuckyUtils.IsMainline()
    local unavailableRows = {}
    local unavailableByTitle = {}

    local function mainlineOnly(g, title)
        if not forever then return g end
        if not unavailableByTitle[title] then
            unavailableRows[#unavailableRows + 1] = { "Section", title }
            -- Each original group's own sections are dropped; its heading is enough.
            unavailableByTitle[title] = setmetatable({}, { __index = function(_, method)
                return function(_, opts)
                    if method ~= "Section" then unavailableRows[#unavailableRows + 1] = { method, opts } end
                end
            end })
        end
        return unavailableByTitle[title]
    end

    local function mainlineGroup(title)
        return forever and mainlineOnly(nil, title) or panel:Group(title)
    end

    -- Only Toggle and Select rows can be locked on their own; the rest are left
    -- out unless they sit under a locked row that locks them.
    local function addUnavailableGroup()
        if #unavailableRows == 0 then return end
        local g = panel:Group(SS.groups.notOnForever)
        for _, entry in ipairs(unavailableRows) do
            local method, opts = entry[1], entry[2]
            if method == "Section" then
                g:Section(opts)
            elseif opts.parent and g.byLabel[opts.parent] then
                g[method](g, opts)
            elseif method == "Toggle" or method == "Select" then
                opts.parent, opts.disabled = nil, true
                g[method](g, opts)
            end
        end
    end

    SLASH_LUCKYGB1 = "/grabbag"
    SLASH_LUCKYGB2 = "/gb"
    SlashCmdList["LUCKYGB"] = function(msg)
        local command, args = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
        command = command:lower()
        local itemsSubcommand, itemsArgs = args:match("^(%S*)%s*(.-)$")
        if command == "items" and LuckyGrabbag.UseItems:HandleCustomCommand(itemsSubcommand:lower(), itemsArgs) then
            return
        elseif command == "decor" and not forever then
            LuckyGrabbag.DecorTracking:OpenList()
        elseif command == "disenchant" then
            LuckyGrabbag.MassDisenchant:Open()
        elseif command == "items" then
            local anywhere = LuckyGrabbag.UseItems:ToggleOutsideRestAreas()
            print(LuckyGrabbag.PREFIX .. " " .. (anywhere and S.useItems.shownAnywhere or S.useItems.restedOnly))
            if InCombatLockdown() then
                print(LuckyGrabbag.PREFIX .. " " .. S.useItems.inCombat)
            end
        else
            panel:Open()
        end
    end

    -- Dev Mode and the minimap button live in the title bar now, so General
    -- exists to host the What's New list.
    panel:Group(SS.groups.general)

    -- The button belongs to the Auction House and the quests belong to Professions,
    -- so the pair is offered on both pages against the same saved values. byLabel
    -- is per group, so the child row nests correctly in each.
    --
    -- Buying reads the item id off Auctionator's own result rows, so without it the
    -- button can only ever search. Name and description both say so rather than
    -- promising a buy that will not happen, and the child row locks itself.
    --
    -- Deliberately the same Check the `requires` field runs, so the name, the
    -- description and the child's greying can never disagree with each other.
    local AUCTIONATOR = { addon = "Auctionator" }

    local function questShoppingToggles(g)
        local canBuy = LuckyDeps:Check(AUCTIONATOR.addon)
        local label = canBuy and SS.questShopping.label or SS.questShopping.labelNoAuctionator

        g:Toggle({
            label     = label,
            desc      = canBuy and SS.questShopping.desc or SS.questShopping.descNoAuctionator,
            checked   = function() return db.questShopping end,
            image     = canBuy and "auction-house/quest-item-search"
                or "auction-house/quest-item-find",
            imageSize = canBuy and { 477, 198 } or { 377, 183 },
            since     = "1.24.0",
            onToggle  = function(checked)
                db.questShopping = checked
                LuckyGrabbag.QuestShopping:ApplySetting()
            end,
        })

        g:Toggle({
            label     = SS.questShoppingAutoBuy.label,
            desc      = SS.questShoppingAutoBuy.desc,
            checked   = function() return db.questShoppingAutoBuy end,
            parent    = label,
            requires  = AUCTIONATOR,
            image     = "auction-house/quest-item-buy",
            imageSize = { 489, 208 },
            since     = "1.24.0",
            onToggle  = function(checked) db.questShoppingAutoBuy = checked end,
        })
    end

    ---------------------------------------------------------------------------
    -- Vendors
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.vendors)

        g:Section(SS.sections.automation)

        g:Toggle({
            label    = SS.autoRepair.label,
            desc     = SS.autoRepair.desc,
            checked  = db.autoRepair,
            image    = "vendors/auto-repair",
            onToggle = function(checked) db.autoRepair = checked end,
        })

        g:Toggle({
            label    = SS.useGuildFunds.label,
            desc     = SS.useGuildFunds.desc,
            checked  = db.autoRepairUseGuildFunds,
            parent   = SS.autoRepair.label,
            onToggle = function(checked) db.autoRepairUseGuildFunds = checked end,
        })

        g:Toggle({
            label    = SS.autoSellJunk.label,
            desc     = SS.autoSellJunk.desc,
            checked  = db.autoSellJunk,
            since    = "1.14.0",
            onToggle = function(checked) db.autoSellJunk = checked end,
        })

        g:Toggle({
            label    = SS.autoSortBags.label,
            desc     = SS.autoSortBags.desc,
            checked  = db.autoSortBags,
            since    = "1.41.2",
            onToggle = function(checked) db.autoSortBags = checked end,
        })

        g:Toggle({
            label    = SS.autoSortBagsForeverOnly.label,
            desc     = SS.autoSortBagsForeverOnly.desc,
            checked  = db.autoSortBagsForeverOnly,
            parent   = SS.autoSortBags.label,
            since    = "1.41.2",
            onToggle = function(checked) db.autoSortBagsForeverOnly = checked end,
        })

        g:Toggle({
            label    = SS.autoSortBagsControllerOnly.label,
            desc     = SS.autoSortBagsControllerOnly.desc,
            checked  = db.autoSortBagsControllerOnly,
            parent   = SS.autoSortBags.label,
            since    = "1.41.2",
            onToggle = function(checked) db.autoSortBagsControllerOnly = checked end,
        })

        g:Section(SS.sections.purchasing)

        g:Toggle({
            label     = SS.confirmPurchase.label,
            desc      = SS.confirmPurchase.desc,
            checked   = db.showConfirmPurchase,
            image     = "vendors/confirm-purchase-overlay",
            imageSize = { 979, 340 },
            onToggle  = function(checked)
                db.showConfirmPurchase = checked
                LuckyGrabbag.ConfirmPurchase:ApplySetting()
            end,
        })

        g:Toggle({
            label     = SS.confirmPurchaseOnSide.label,
            desc      = SS.confirmPurchaseOnSide.desc,
            checked   = db.confirmPurchaseOnSide,
            parent    = SS.confirmPurchase.label,
            image     = "vendors/confirm-purchase",
            imageSize = { 1072, 431 },
            onToggle  = function(checked)
                db.confirmPurchaseOnSide = checked
                LuckyGrabbag.ConfirmPurchase:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.bulkBuy.label,
            desc     = SS.bulkBuy.desc,
            checked  = db.bulkBuy,
            since    = "1.36.0",
            onToggle = function(checked) db.bulkBuy = checked end,
        })

        g:Toggle({
            label    = SS.bulkBuyConfirm.label,
            desc     = SS.bulkBuyConfirm.desc,
            checked  = db.bulkBuyConfirm,
            parent   = SS.bulkBuy.label,
            since    = "1.36.0",
            onToggle = function(checked) db.bulkBuyConfirm = checked end,
        })

        g:Toggle({
            label    = SS.vendorShoppingList.label,
            desc     = SS.vendorShoppingList.desc,
            checked  = db.vendorShoppingList,
            requires = AUCTIONATOR,
            since    = "1.34.0",
            onToggle = function(checked)
                db.vendorShoppingList = checked
                LuckyGrabbag.VendorShoppingList:ApplySetting()
            end,
        })

        local retail = mainlineOnly(g, SS.groups.vendors)

        retail:Toggle({
            label    = SS.highlightTrackedDecor.label,
            desc     = SS.highlightTrackedDecor.desc,
            checked  = db.highlightTrackedDecor,
            since    = "1.20.0",
            onToggle = function(checked)
                db.highlightTrackedDecor = checked
                LuckyGrabbag.DecorTracking:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.decorAutoBuy.label,
            desc     = SS.decorAutoBuy.desc,
            checked  = db.decorAutoBuy,
            parent   = SS.highlightTrackedDecor.label,
            since    = "1.20.0",
            onToggle = function(checked)
                db.decorAutoBuy = checked
                LuckyGrabbag.DecorTracking:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.decorVendorPreview.label,
            desc     = SS.decorVendorPreview.desc,
            checked  = db.decorVendorPreview,
            since    = "1.27.0",
            onToggle = function(checked)
                db.decorVendorPreview = checked
                LuckyGrabbag.DecorPreview:ApplySetting()
            end,
        })
    end

    ---------------------------------------------------------------------------
    -- Auction House
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.auctionHouse)
        local retail = mainlineOnly(g, SS.groups.auctionHouse)

        g:Toggle({
            label     = SS.quickbuy.label,
            desc      = SS.quickbuy.desc,
            checked   = db.showQuickbuy,
            image     = "auction-house/craftsim-quickbuy",
            imageSize = { 330, 153 },
            requires  = LuckyGrabbag.Quickbuy and LuckyGrabbag.Quickbuy.requires,
            onToggle  = function(checked)
                db.showQuickbuy = checked
                db.showQuickbuyAutoDefault = false
                LuckyGrabbag.Quickbuy:ApplySetting()
            end,
        })

        questShoppingToggles(retail)

        g:Toggle({
            label    = SS.testflightBuy.label,
            desc     = SS.testflightBuy.desc,
            checked  = db.showTestflightBuy,
            requires = LuckyGrabbag.TestflightBuy and LuckyGrabbag.TestflightBuy.requires,
            onToggle = function(checked)
                db.showTestflightBuy = checked
                db.showTestflightBuyAutoDefault = false
                LuckyGrabbag.TestflightBuy:ApplySetting()
            end,
        })

        local qualityIconImages = {
            off   = { "auction-house/quality-icons-off",   { 628, 233 } },
            left  = { "auction-house/quality-icons-left",  { 621, 238 } },
            right = { "auction-house/quality-icons-right", { 631, 227 } },
        }

        -- A row carries one image, so it is swapped to match the chosen option.
        local function showQualityIconImage()
            local setting = g.byLabel[SS.ahQualityIcons.label]
            setting.image, setting.imageSize = unpack(qualityIconImages[db.ahQualityIcons])
        end

        retail:Select({
            label     = SS.ahQualityIcons.label,
            desc      = SS.ahQualityIcons.desc,
            image     = qualityIconImages[db.ahQualityIcons][1],
            imageSize = qualityIconImages[db.ahQualityIcons][2],
            since     = "1.34.0",
            newLine   = true,
            options  = {
                { key = "off",   label = SS.ahQualityIcons.off },
                { key = "left",  label = SS.ahQualityIcons.left },
                { key = "right", label = SS.ahQualityIcons.right },
            },
            value    = function() return db.ahQualityIcons end,
            onSelect = function(side)
                db.ahQualityIcons = side
                showQualityIconImage()
                LuckyGrabbag.EnchantStats:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.rankPriceFlag.label,
            desc     = SS.rankPriceFlag.desc,
            checked  = db.rankPriceFlag,
            since    = "1.34.0",
            onToggle = function(checked)
                db.rankPriceFlag = checked
                LuckyGrabbag.RankPriceCheck:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.rankPriceConfirm.label,
            desc     = SS.rankPriceConfirm.desc,
            checked  = db.rankPriceConfirm,
            since    = "1.34.0",
            onToggle = function(checked) db.rankPriceConfirm = checked end,
        })
    end

    ---------------------------------------------------------------------------
    -- Crafting
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.crafting)
        local retail = mainlineOnly(g, SS.groups.crafting)

        if LuckyUtils.IsForever() then
            g:Toggle({
                label    = SS.comprehensionRank.label,
                desc     = SS.comprehensionRank.desc,
                checked  = db.showComprehensionRank,
                since    = "1.43.0",
                onToggle = function(checked)
                    db.showComprehensionRank = checked
                    LuckyGrabbag.ComprehensionRank:ApplySetting()
                end,
            })
        end

        retail:Section(SS.sections.quests)

        retail:Toggle({
            label    = SS.professionQuestAutoAccept.label,
            desc     = SS.professionQuestAutoAccept.desc,
            checked  = db.professionQuestAutoAccept,
            note     = SS.professionQuestAutoAccept.note,
            since    = "1.24.0",
            onToggle = function(checked) db.professionQuestAutoAccept = checked end,
        })

        retail:Toggle({
            label    = SS.professionQuestAutoTurnIn.label,
            desc     = SS.professionQuestAutoTurnIn.desc,
            checked  = db.professionQuestAutoTurnIn,
            note     = SS.professionQuestAutoTurnIn.note,
            since    = "1.24.0",
            onToggle = function(checked) db.professionQuestAutoTurnIn = checked end,
        })

        -- The Auction House group already holds these rows on Forever.
        if not forever then questShoppingToggles(g) end

        g:Section(SS.sections.craftingWindow)

        g:Toggle({
            label     = SS.cookingButtons.label,
            desc      = SS.cookingButtons.desc,
            checked   = db.showCookingButtons,
            image     = "crafting/cooking-buttons",
            imageSize = { 307, 159 },
            onToggle  = function(checked) db.showCookingButtons = checked end,
        })

        retail:Toggle({
            label    = SS.recipeSearchFilter.label,
            desc     = SS.recipeSearchFilter.desc,
            checked  = db.searchSelectedExpansionOnly,
            since    = "1.19.4",
            onToggle = function(checked) db.searchSelectedExpansionOnly = checked end,
        })

        retail:Toggle({
            label    = SS.concentrationView.label,
            desc     = SS.concentrationView.desc,
            checked   = db.showConcentration,
            since     = "1.12.0",
            image     = "crafting/concentration-view",
            imageSize = { 213, 243 },
            onToggle  = function(checked)
                db.showConcentration = checked
                LuckyGrabbag.ConcentrationView:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.spendToNextPerk.label,
            desc     = SS.spendToNextPerk.desc,
            checked  = db.spendToNextPerk,
            since    = "1.10.0",
            onToggle = function(checked) db.spendToNextPerk = checked end,
        })

        g:Section(SS.sections.disenchanting)

        g:Toggle({
            label    = SS.altClickDisenchant.label,
            desc     = SS.altClickDisenchant.desc,
            checked  = db.altClickDisenchant,
            since    = "1.40.0",
            onToggle = function(checked) db.altClickDisenchant = checked end,
        })

        g:Toggle({
            label    = SS.massDisenchantAutoOpen.label,
            desc     = SS.massDisenchantAutoOpen.desc,
            checked  = db.massDisenchantAutoOpen,
            since    = "1.30.0",
            onToggle = function(checked) db.massDisenchantAutoOpen = checked end,
        })

        retail:Section(SS.sections.altsWarband)

        if stockistBank then
            retail:Notice({ text = SH.treatiseNotice })
        else
            retail:Toggle({
                label    = SS.treatise.label,
                desc     = SS.treatise.desc,
                checked  = db.showTreatise,
                image    = "crafting/treatise",
                onToggle = function(checked) db.showTreatise = checked end,
            })
        end

        retail:Toggle({
            label    = SS.autoTipAlt.label,
            desc     = SS.autoTipAlt.desc,
            checked  = db.autoTipAlt,
            since    = "1.10.0",
            onToggle = function(checked) db.autoTipAlt = checked end,
        })

        retail:Toggle({
            label    = SS.craftingOrderAlts.label,
            desc     = SS.craftingOrderAlts.desc,
            checked  = db.craftingOrderAlts,
            since    = "1.28.0",
            onToggle = function(checked) db.craftingOrderAlts = checked end,
        })
    end

    ---------------------------------------------------------------------------
    -- Auto-Deposit
    ---------------------------------------------------------------------------
    if not stockistBank then
        local g = mainlineGroup("Auto-Deposit")

        g:Section("Reagents")

        g:Toggle({
            label    = SS.reagentMains.label,
            desc     = SS.reagentMains.desc,
            checked  = db.reagentMainsEnabled,
            image    = "crafting/reagent-mains",
            since    = "1.5.0",
            onToggle = function(checked) db.reagentMainsEnabled = checked end,
        })

        g:Toggle({
            label    = SS.reagentMainsCurrentExpOnly.label,
            desc     = SS.reagentMainsCurrentExpOnly.desc,
            checked  = db.reagentMainsCurrentExpOnly,
            parent   = SS.reagentMains.label,
            onToggle = function(checked) db.reagentMainsCurrentExpOnly = checked end,
        })

        g:Button({
            label    = SS.configureMains.label,
            desc     = SS.configureMains.desc,
            parent   = SS.reagentMains.label,
            onClick  = function() LuckyGrabbag.ReagentMains:OpenPopup() end,
        })

        g:Toggle({
            label    = SS.warboundDepositLumber.label,
            desc     = SS.warboundDepositLumber.desc,
            checked  = db.warboundDepositLumber,
            since    = "1.11.0",
            onToggle = function(checked) db.warboundDepositLumber = checked end,
        })

        g:Section("Gear")

        g:Toggle({
            label    = SS.warboundAutoDeposit.label,
            desc     = SS.warboundAutoDeposit.desc,
            checked  = db.warboundAutoDepositEnabled,
            image    = "crafting/reagent-mains",
            since    = "1.11.0",
            onToggle = function(checked) db.warboundAutoDepositEnabled = checked end,
        })

        g:Toggle({
            label    = SS.warboundDepositArmor.label,
            desc     = SS.warboundDepositArmor.desc,
            checked  = db.warboundDepositArmor,
            parent   = SS.warboundAutoDeposit.label,
            onToggle = function(checked) db.warboundDepositArmor = checked end,
        })

        g:Toggle({
            label    = SS.warboundDepositWeapons.label,
            desc     = SS.warboundDepositWeapons.desc,
            checked  = db.warboundDepositWeapons,
            parent   = SS.warboundAutoDeposit.label,
            onToggle = function(checked) db.warboundDepositWeapons = checked end,
        })

        g:Toggle({
            label    = SS.warboundDepositTokens.label,
            desc     = SS.warboundDepositTokens.desc,
            checked  = db.warboundDepositTokens,
            parent   = SS.warboundAutoDeposit.label,
            onToggle = function(checked) db.warboundDepositTokens = checked end,
        })

        g:Section("Whitelist")

        g:Toggle({
            label    = SS.warboundItemWhitelist.label,
            desc     = SS.warboundItemWhitelist.desc,
            checked  = db.warboundItemWhitelist and true or false,
            parent   = SS.warboundAutoDeposit.label,
            since    = "1.11.0",
            onToggle = function(checked)
                if checked and not db.warboundItemWhitelist then
                    db.warboundItemWhitelist = {}
                end
            end,
        })

        g:Button({
            label    = SS.configureWhitelist.label,
            desc     = SS.configureWhitelist.desc,
            parent   = SS.warboundAutoDeposit.label,
            onClick  = function() LuckyGrabbag.WarboundAutoDeposit:OpenPopup() end,
        })
    end

    ---------------------------------------------------------------------------
    -- Inventory
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.inventory)
        local retail = mainlineOnly(g, SS.groups.inventory)

        if LuckyUtils.IsForever() then
            g:Toggle({
                label = SS.controllerBags.label,
                desc = SS.controllerBags.desc,
                checked = db.controllerBags,
                onToggle = function(checked)
                    db.controllerBags = checked
                    LuckyGrabbag.ControllerBags.ApplySetting()
                end,
            })
        end

        g:Toggle({
            label     = SS.useItems.label,
            desc      = SS.useItems.desc,
            checked   = db.showUseItems,
            image     = "inventory/use-items-popup",
            imageSize = { 400, 119 },
            onToggle  = function(checked)
                db.showUseItems = checked
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Toggle({
            label     = SS.useItemsCityOnly.label,
            desc      = SS.useItemsCityOnly.desc,
            checked   = db.useItemsCityOnly,
            parent    = SS.useItems.label,
            image     = "inventory/use-items-popup",
            imageSize = { 400, 119 },
            onToggle  = function(checked)
                db.useItemsCityOnly = checked
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Toggle({
            label     = SS.useItemsShowCombinable.label,
            desc      = SS.useItemsShowCombinable.desc,
            checked   = db.useItemsShowCombinable,
            parent    = SS.useItems.label,
            onToggle  = function(checked)
                db.useItemsShowCombinable = checked
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        retail:Toggle({
            label     = SS.useItemsShowDecor.label,
            desc      = SS.useItemsShowDecor.desc,
            checked   = db.useItemsShowDecor,
            parent    = SS.useItems.label,
            since     = "1.31.0",
            onToggle  = function(checked)
                db.useItemsShowDecor = checked
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Select({
            label    = SS.useItemsGrow.label,
            desc     = SS.useItemsGrow.desc,
            parent   = SS.useItems.label,
            since    = "1.39.0",
            width    = 100,
            options  = {
                { key = "right", label = SS.useItemsGrow.right },
                { key = "left",  label = SS.useItemsGrow.left },
                { key = "down",  label = SS.useItemsGrow.down },
                { key = "up",    label = SS.useItemsGrow.up },
            },
            value    = function() return db.useItemsGrow end,
            onSelect = function(direction)
                db.useItemsGrow = direction
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Slider({
            label     = SS.useItemsScale.label,
            key       = "UseItemsScale",
            desc      = SS.useItemsScale.desc,
            min       = 50,
            max       = 200,
            step      = 5,
            value     = db.useItemsScale,
            suffix    = SS.useItemsScale.suffix,
            parent    = SS.useItems.label,
            since     = "1.39.0",
            onChanged = function(val)
                db.useItemsScale = val
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Slider({
            label     = SS.useItemsMaxButtons.label,
            key       = "UseItemsMaxButtons",
            desc      = SS.useItemsMaxButtons.desc,
            min       = 1,
            max       = 24,
            value     = db.useItemsMaxButtons,
            parent    = SS.useItems.label,
            since     = "1.39.0",
            onChanged = function(val)
                db.useItemsMaxButtons = val
                LuckyGrabbag.UseItems:ApplySetting()
            end,
        })

        g:Button({
            label    = SS.useItemsCustom.label,
            desc     = SS.useItemsCustom.desc,
            parent   = SS.useItems.label,
            onClick  = function() LuckyGrabbag.UseItems:OpenCustomWindow() end,
        })

        g:Toggle({
            label     = SS.massDelete.label,
            desc      = SS.massDelete.desc,
            checked   = db.massDelete,
            image     = "inventory/mass-delete",
            imageSize = { 782, 445 },
            since     = "1.22.0",
            onToggle  = function(checked) db.massDelete = checked end,
        })

        g:Toggle({
            label    = SS.comprehendScroll.label,
            desc     = SS.comprehendScroll.desc,
            checked  = db.comprehendScroll,
            since    = "1.40.0",
            onToggle = function(checked) db.comprehendScroll = checked end,
        })

        g:Toggle({
            label    = SS.comprehendScrollNoAlt.label,
            desc     = SS.comprehendScrollNoAlt.desc,
            checked  = db.comprehendScrollNoAlt,
            parent   = SS.comprehendScroll.label,
            since    = "1.43.0",
            onToggle = function(checked) db.comprehendScrollNoAlt = checked end,
        })

        g:Toggle({
            label    = SS.mailSendAll.label,
            desc     = SS.mailSendAll.desc,
            checked  = db.mailSendAll,
            requires = LuckyGrabbag.MailSendAll and LuckyGrabbag.MailSendAll.requires,
            since    = "1.22.0",
            onToggle = function(checked) db.mailSendAll = checked end,
        })

        g:Section(SS.sections.itemIcons)

        if not forever then
            LuckyGrabbag.EnchantStats:BuildPreview(g:Frame(LuckyGrabbag.EnchantStats:PreviewHeight()), SS.itemIconPreview)
        end

        retail:Toggle({
            label    = SS.enchantSlotIcons.label,
            desc     = SS.enchantSlotIcons.desc,
            checked  = db.showEnchantSlotIcons,
            since    = "1.34.0",
            onToggle = function(checked)
                db.showEnchantSlotIcons = checked
                LuckyGrabbag.EnchantStats:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.enchantBadges.label,
            desc     = SS.enchantBadges.desc,
            checked  = db.showEnchantBadges,
            image     = "inventory/enchant-stat-badges",
            imageSize = { 109, 81 },
            since     = "1.15.0",
            onToggle = function(checked)
                db.showEnchantBadges = checked
                LuckyGrabbag.EnchantStats:ApplySetting()
            end,
        })

        retail:Toggle({
            label    = SS.enchantBadgesAH.label,
            desc     = SS.enchantBadgesAH.desc,
            checked  = db.enchantBadgesAH,
            parent   = SS.enchantBadges.label,
            onToggle = function(checked)
                db.enchantBadgesAH = checked
                LuckyGrabbag.EnchantStats:ApplySetting()
            end,
        })

        g:Section(SS.sections.bankQueue)
        -- Stockist owns the mode once it is a version that has the setting. It
        -- loads after this panel is built, so ask whether it is enabled rather
        -- than loaded.
        LuckyBankRun:AddModeSetting(g, {
            since   = "1.29.0",
            ownedBy = LuckyDeps:IsEnabled("Luckys_Warbank_Stockist", "1.13.0") and "Warband Stockist" or nil,
        })
        LuckyBankRun:AddSettingsToggle(g, "1.29.0")
    end

    ---------------------------------------------------------------------------
    -- Combat
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.combat)

        if LuckyUtils.IsForever() then
            g:Toggle({
                label    = SS.spellRanks.label,
                desc     = SS.spellRanks.desc,
                checked  = db.showSpellRanks,
                since    = "1.43.0",
                onToggle = function(checked)
                    db.showSpellRanks = checked
                    LuckyGrabbag.SpellRanks:ApplySetting()
                end,
            })
        end

        g:Toggle({
            label     = SS.combatPrep.label,
            desc      = SS.combatPrep.desc,
            checked   = db.showCombatPrep,
            image     = "combat/combat-prep-window",
            imageSize = { 292, 63 },
            onToggle  = function(checked)
                db.showCombatPrep = checked
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.combatPrepReadyCheck.label,
            desc     = SS.combatPrepReadyCheck.desc,
            checked  = db.combatPrepReadyCheck,
            parent   = SS.combatPrep.label,
            onToggle = function(checked)
                db.combatPrepReadyCheck = checked
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.combatPrepPingTarget.label,
            desc     = SS.combatPrepPingTarget.desc,
            checked  = db.combatPrepPingTarget,
            parent   = SS.combatPrep.label,
            since    = "1.30.2",
            onToggle = function(checked)
                db.combatPrepPingTarget = checked
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.combatPrepAssignTanks.label,
            desc     = SS.combatPrepAssignTanks.desc,
            checked  = db.combatPrepAssignTanks,
            parent   = SS.combatPrep.label,
            since    = "1.32.0",
            onToggle = function(checked)
                db.combatPrepAssignTanks = checked
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Slider({
            label    = SS.pullTimerMythic.label,
            key      = "CombatPrepTimerMythic",
            desc     = SS.pullTimerMythic.desc,
            min      = 3,
            max      = 30,
            value    = db.combatPrepTimerMythic,
            suffix   = SS.pullTimerMythic.suffix,
            parent   = SS.combatPrep.label,
            onChanged = function(val)
                db.combatPrepTimerMythic = val
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Slider({
            label    = SS.pullTimerRaid.label,
            key      = "CombatPrepTimerRaid",
            desc     = SS.pullTimerRaid.desc,
            min      = 3,
            max      = 30,
            value    = db.combatPrepTimerRaid,
            suffix   = SS.pullTimerRaid.suffix,
            parent   = SS.combatPrep.label,
            onChanged = function(val)
                db.combatPrepTimerRaid = val
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Slider({
            label    = SS.breakTimer.label,
            key      = "CombatPrepBreakTimer",
            desc     = SS.breakTimer.desc,
            min      = 1,
            max      = 15,
            value    = db.combatPrepBreakTimer,
            suffix   = SS.breakTimer.suffix,
            parent   = SS.combatPrep.label,
            onChanged = function(val)
                db.combatPrepBreakTimer = val
                LuckyGrabbag.CombatPrep:ApplySetting()
            end,
        })

        g:Toggle({
            label     = SS.rotationGlow.label,
            desc      = SS.rotationGlow.desc,
            checked   = db.showRotationGlow,
            image     = "combat/rotation-glow",
            imageSize = { 415, 91 },
            onToggle  = function(checked)
                db.showRotationGlow = checked
                LuckyGrabbag.RotationGlow:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.piPicker.label,
            desc     = SS.piPicker.desc,
            checked  = db.showPIPicker,
            since    = "1.13.0",
            onToggle = function(checked)
                db.showPIPicker = checked
                LuckyGrabbag.PowerInfusion:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.piFocusFirst.label,
            desc     = SS.piFocusFirst.desc,
            checked  = db.piFocusFirst,
            parent   = SS.piPicker.label,
            onToggle = function(checked)
                db.piFocusFirst = checked
                LuckyGrabbag.PowerInfusion:UpdateMacro()
            end,
        })

        g:Toggle({
            label    = SS.autoCombatLog.label,
            desc     = SS.autoCombatLog.desc,
            checked  = db.autoCombatLog,
            since    = "1.13.0",
            onToggle = function(checked)
                db.autoCombatLog = checked
                LuckyGrabbag.AutoCombatLog:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.autoCombatLogMythicPlus.label,
            desc     = SS.autoCombatLogMythicPlus.desc,
            checked  = db.autoCombatLogMythicPlus,
            parent   = SS.autoCombatLog.label,
            onToggle = function(checked)
                db.autoCombatLogMythicPlus = checked
                LuckyGrabbag.AutoCombatLog:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.autoCombatLogRaids.label,
            desc     = SS.autoCombatLogRaids.desc,
            checked  = db.autoCombatLogRaids,
            parent   = SS.autoCombatLog.label,
            onToggle = function(checked)
                db.autoCombatLogRaids = checked
                LuckyGrabbag.AutoCombatLog:ApplySetting()
            end,
        })

        local logRaidKeyToField = {
            lfr    = "autoCombatLogLFR",
            normal = "autoCombatLogNormalRaid",
            heroic = "autoCombatLogHeroicRaid",
            mythic = "autoCombatLogMythicRaid",
        }
        g:MultiSelect({
            label     = SS.autoCombatLogRaidDifficulties.label,
            desc      = SS.autoCombatLogRaidDifficulties.desc,
            parent    = SS.autoCombatLogRaids.label,
            options   = {
                { key = "lfr",    label = SS.autoCombatLogRaidDifficulties.optLFR },
                { key = "normal", label = SS.autoCombatLogRaidDifficulties.optNormal },
                { key = "heroic", label = SS.autoCombatLogRaidDifficulties.optHeroic },
                { key = "mythic", label = SS.autoCombatLogRaidDifficulties.optMythic },
            },
            isChecked = function(key) return db[logRaidKeyToField[key]] end,
            onToggle  = function(key, checked)
                db[logRaidKeyToField[key]] = checked
                LuckyGrabbag.AutoCombatLog:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.autoCombatLogCurrentSeason.label,
            desc     = SS.autoCombatLogCurrentSeason.desc,
            checked  = db.autoCombatLogCurrentSeasonOnly,
            parent   = SS.autoCombatLog.label,
            onToggle = function(checked)
                db.autoCombatLogCurrentSeasonOnly = checked
                LuckyGrabbag.AutoCombatLog:ApplySetting()
            end,
        })

        g:Button({
            label   = SS.kickMacro.label,
            desc    = SS.kickMacro.desc,
            since   = "1.5.0",
            onClick = function() LuckyGrabbag.KickMacro:Create() end,
        })

        mainlineOnly(g, SS.groups.combat):Toggle({
            label    = SS.omniumFolio.label,
            desc     = SS.omniumFolio.desc,
            checked  = db.omniumFolioPerSpec,
            since    = "1.19.0",
            onToggle = function(checked)
                db.omniumFolioPerSpec = checked
                LuckyGrabbag.OmniumFolio:ApplySetting()
            end,
        })
    end

    ---------------------------------------------------------------------------
    -- Delves
    ---------------------------------------------------------------------------
    do
        local g = mainlineGroup(SS.groups.delves)
        self.delvesGroup = g

        g:Toggle({
            label    = SS.delveMap.label,
            desc     = SS.delveMap.desc,
            checked  = db.showDelveMap,
            image    = "delves/trovehunters-bounty-map",
            onToggle = function(checked)
                db.showDelveMap = checked
                LuckyGrabbag.DelveMap:ApplySetting()
            end,
        })

        g:Slider({
            label    = SS.delveMapMinLevel.label,
            key      = "DelveMapMinLevel",
            desc     = SS.delveMapMinLevel.desc,
            min      = 1,
            max      = 11,
            value    = db.delveMapMinLevel,
            parent   = SS.delveMap.label,
            onChanged = function(val)
                db.delveMapMinLevel = val
                LuckyGrabbag.DelveMap:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.delveFlute.label,
            desc     = SS.delveFlute.desc,
            checked  = db.showDelveFlute,
            since    = "1.33.0",
            onToggle = function(checked)
                db.showDelveFlute = checked
                LuckyGrabbag.DelveMap:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.delveFlareGun.label,
            desc     = SS.delveFlareGun.desc,
            checked  = db.showDelveFlareGun,
            since    = "1.41.0",
            onToggle = function(checked)
                db.showDelveFlareGun = checked
                LuckyGrabbag.DelveMap:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.dundunFinder.label,
            desc     = SS.dundunFinder.desc,
            checked  = db.showDundunFinder,
            since    = "1.29.1",
            onToggle = function(checked)
                db.showDundunFinder = checked
                LuckyGrabbag.DundunFinder:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.delveBoons.label,
            desc     = SS.delveBoons.desc,
            checked  = function() return db.showDelveBoons end,
            since    = "1.39.0",
            onToggle = function(checked)
                db.showDelveBoons = checked
                LuckyGrabbag.DelveBoons:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.delveCompanion.label,
            desc     = SS.delveCompanion.desc,
            checked  = db.delveCompanionPerSpec,
            since    = "1.29.0",
            onToggle = function(checked)
                db.delveCompanionPerSpec = checked
                LuckyGrabbag.DelveCompanion:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.codexLoadouts.label,
            desc     = SS.codexLoadouts.desc,
            checked  = db.codexLoadouts,
            since    = "1.37.0",
            onToggle = function(checked)
                db.codexLoadouts = checked
                LuckyGrabbag.CodexLoadouts:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.autoEnterLabyrinth.label,
            desc     = SS.autoEnterLabyrinth.desc,
            checked  = db.autoEnterLabyrinth,
            since    = "1.37.0",
            onToggle = function(checked) db.autoEnterLabyrinth = checked end,
        })

        g:Toggle({
            label    = SS.legendaryCurios.label,
            desc     = SS.legendaryCurios.desc,
            checked  = db.legendaryCurios,
            since    = "1.36.0",
            requiresReload = true,
            onToggle = function(checked)
                db.legendaryCurios = checked
            end,
        })
    end

    ---------------------------------------------------------------------------
    -- Housing
    ---------------------------------------------------------------------------
    do
        local g = mainlineGroup(SS.groups.housing)

        g:Toggle({
            label    = SS.blueprintTrackMissing.label,
            desc     = SS.blueprintTrackMissing.desc,
            checked  = db.blueprintTrackMissing,
            since    = "1.20.0",
            onToggle = function(checked)
                db.blueprintTrackMissing = checked
                LuckyGrabbag.DecorTracking:ApplySetting()
            end,
        })

        g:Toggle({
            label    = SS.blueprintImportHistory.label,
            desc     = SS.blueprintImportHistory.desc,
            checked  = db.blueprintImportHistory,
            since    = "1.22.1",
            onToggle = function(checked)
                db.blueprintImportHistory = checked
                LuckyGrabbag.BlueprintImportHistory:ApplySetting()
            end,
        })

        g:Button({
            label   = SS.openDecorList.label,
            desc    = SS.openDecorList.desc,
            onClick = function() LuckyGrabbag.DecorTracking:OpenList() end,
        })
    end

    ---------------------------------------------------------------------------
    -- Social
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.social)
        local SF = SS.friendsOverlay
        local FO = LuckyGrabbag.FriendsOverlay
        local since = "1.42.0"
        local extrasSince = "1.44.1"
        local function apply() FO:Apply() end
        local function child(strings, opts)
            opts[1], opts.db, opts.parent = strings, db, SF.enabled
            opts.onToggle, opts.onChanged, opts.onSelect = apply, apply, apply
            return opts
        end

        g:Toggle({ SF.enabled, key = "friendsOverlay", db = db, since = since, onToggle = apply })
        g:Toggle(child(SF.unlocked, { key = "friendsOverlayUnlocked" }))
        g:Toggle(child(SF.hideInCombat, { key = "friendsOverlayHideInCombat" }))
        g:Toggle(child(SF.showBNet, { key = "friendsOverlayShowBNet" }))
        g:Toggle(child(SF.showOutOfGame, { key = "friendsOverlayShowOutOfGame" }))
        g:Toggle(child(SF.showCharacter, { key = "friendsOverlayShowCharacter" }))
        g:Toggle(child(SF.showGuild, { key = "friendsOverlayShowGuild", since = extrasSince }))
        g:Toggle(child(SF.sameVersionOnly, { key = "friendsOverlaySameVersionOnly", since = extrasSince }))
        g:Toggle(child(SF.hideOtherFaction, { key = "friendsOverlayHideOtherFaction", since = extrasSince }))
        g:Select(child(SF.order, {
            key      = "friendsOverlayOrder",
            width    = 160,
            options  = {
                { key = "bnetFirst",      label = SF.order.bnetFirst },
                { key = "characterFirst", label = SF.order.characterFirst },
            },
        }))
        g:Slider(child(SF.max, { key = "friendsOverlayMax", min = 1, max = 40 }))
        g:Toggle(child(SF.reverse, { key = "friendsOverlayReverse", since = extrasSince }))
        g:Select(child(SF.growth, {
            key      = "friendsOverlayGrowth",
            since    = extrasSince,
            width    = 160,
            options  = {
                { key = "down", label = SF.growth.down },
                { key = "up",   label = SF.growth.up },
            },
        }))
        g:Slider(child(SF.highlight, { key = "friendsOverlayHighlight", since = extrasSince, min = 0, max = 30, suffix = "s" }))
        g:MultiSelect(child(SF.fields, {
            options = {
                { key = "level",    label = SF.fields.level },
                { key = "class",    label = SF.fields.class },
                { key = "faction",  label = SF.fields.faction },
                { key = "location", label = SF.fields.location },
                { key = "game",     label = SF.fields.game },
            },
            keys = {
                level    = "friendsOverlayShowLevel",
                class    = "friendsOverlayShowClass",
                faction  = "friendsOverlayShowFaction",
                location = "friendsOverlayShowLocation",
                game     = "friendsOverlayShowGame",
            },
        }))
        g:Select(child(SF.font, {
            key      = "friendsOverlayFont",
            width    = 160,
            options  = FO.FontOptions(),
            onSelect = apply,
        }))
        g:Slider(child(SF.size, { key = "friendsOverlaySize", min = 8, max = 32 }))
        g:Slider(child(SF.opacity, { key = "friendsOverlayOpacity", min = 10, max = 100, step = 5, suffix = "%" }))
        g:Toggle(child(SF.shadow, { key = "friendsOverlayShadow" }))
        g:Button(child(SF.color, {
            onClick = function()
                local c = db.friendsOverlayColor
                local before = { r = c.r, g = c.g, b = c.b }
                local function setColor(r, gr, b)
                    c.r, c.g, c.b = r, gr, b
                    apply()
                end
                ColorPickerFrame:SetupColorPickerAndShow({
                    r = c.r, g = c.g, b = c.b,
                    swatchFunc = function() setColor(ColorPickerFrame:GetColorRGB()) end,
                    cancelFunc = function() setColor(before.r, before.g, before.b) end,
                })
            end,
        }))
        g:Toggle(child(SF.classColors, { key = "friendsOverlayClassColors" }))
        g:Toggle(child(SF.wholeLineClass, { key = "friendsOverlayWholeLineClass" }))
        g:Toggle(child(SF.factionColors, { key = "friendsOverlayFactionColors" }))
        g:Toggle(child(SF.levelColors, { key = "friendsOverlayLevelColors" }))
    end

    ---------------------------------------------------------------------------
    -- Reminders
    ---------------------------------------------------------------------------
    do
        local g = panel:Group(SS.groups.reminders)
        local retail = mainlineOnly(g, SS.groups.reminders)

        local function reminderToggle(key, target)
            target = target or g
            target:Toggle({
                label    = SS[key].label,
                desc     = SS[key].desc,
                checked  = db[key],
                parent   = key ~= "reminders" and SS.reminders.label or nil,
                since    = "1.34.0",
                onToggle = function(checked)
                    db[key] = checked
                    LuckyReminders:Refresh()
                end,
            })
        end

        reminderToggle("reminders")
        LuckyReminders:AddSettings(g, "1.34.0")

        g:Section(SS.sections.remindersGear)
        reminderToggle("remindRepair")
        reminderToggle("remindEnchants")
        g:MultiSelect({
            label     = SS.remindEnchantsIgnore.label,
            desc      = SS.remindEnchantsIgnore.desc,
            parent    = SS.remindEnchants.label,
            since     = "1.34.0",
            options   = LuckyGrabbag.Reminders.EnchantSlotOptions(),
            isChecked = function(key) return db.remindEnchantsIgnore[key] == true end,
            onToggle  = function(key, checked)
                db.remindEnchantsIgnore[key] = checked or nil
                LuckyReminders:Refresh()
            end,
        })
        reminderToggle("remindSockets")

        g:Section(SS.sections.remindersRewards)
        reminderToggle("remindGreatVault")
        reminderToggle("remindTradingPost", retail)
        retail:Toggle({
            label    = SS.remindTradingPostFullTrack.label,
            desc     = SS.remindTradingPostFullTrack.desc,
            checked  = db.remindTradingPostFullTrack,
            parent   = SS.remindTradingPost.label,
            since    = "1.34.3",
            onToggle = function(checked)
                db.remindTradingPostFullTrack = checked
                LuckyReminders:Refresh()
            end,
        })

        retail:Section(SS.sections.remindersHousing)
        reminderToggle("remindHouseUpgrade", retail)

        g:Section(SS.sections.remindersInventory)
        reminderToggle("remindBags")
        reminderToggle("remindMail")
    end

    ---------------------------------------------------------------------------
    -- Interface
    ---------------------------------------------------------------------------
    do
        local g = mainlineGroup(SS.groups.interface)

        g:Section(SS.sections.tradingPost)

        g:Toggle({
            label    = SS.rememberTradingPostAnimations.label,
            desc     = SS.rememberTradingPostAnimations.desc,
            checked  = db.rememberTradingPostAnimations,
            since    = "1.27.3",
            onToggle = function(checked) db.rememberTradingPostAnimations = checked end,
        })

        g:Section(SS.sections.worldMap)

        g:Toggle({
            label    = SS.dungeonPortals.label,
            desc     = SS.dungeonPortals.desc,
            checked  = db.dungeonPortals,
            since    = "1.26.0",
            onToggle = function(checked)
                db.dungeonPortals = checked
                LuckyGrabbag.DungeonPortals:ApplySetting()
            end,
        })

        for _, key in ipairs({ "dungeonPortalsDungeons", "dungeonPortalsClass", "dungeonPortalsToys" }) do
            g:Toggle({
                label    = SS[key].label,
                desc     = SS[key].desc,
                checked  = db[key],
                parent   = SS.dungeonPortals.label,
                since    = "1.26.2",
                onToggle = function(checked)
                    db[key] = checked
                    LuckyGrabbag.DungeonPortals:ApplySetting()
                end,
            })
        end

        g:Section(SS.sections.bonusRolls)

        local bonusRollMoved = LuckyGrabbag.BonusRoll.HandedOff()

        g:Toggle({
            label    = SS.bonusRoll.label,
            desc     = SS.bonusRoll.desc,
            note     = bonusRollMoved and SS.bonusRoll.noteMoved or SS.bonusRoll.note,
            warning  = SS.bonusRoll.warning,
            disabled = bonusRollMoved,
            checked  = charDB.bonusRollAutoDismiss,
            since    = "1.7.0",
            onToggle = function(checked) charDB.bonusRollAutoDismiss = checked end,
        })

        g:Toggle({
            label    = SS.bonusRollKeepInMythicPlus.label,
            desc     = SS.bonusRollKeepInMythicPlus.desc,
            checked  = charDB.bonusRollKeepInMythicPlus,
            parent   = SS.bonusRoll.label,
            onToggle = function(checked) charDB.bonusRollKeepInMythicPlus = checked end,
        })

        g:Slider({
            label     = SS.bonusRollMythicPlusMinLevel.label,
            key       = "BonusRollMythicPlusMinLevel",
            desc      = SS.bonusRollMythicPlusMinLevel.desc,
            min       = 2,
            max       = 10,
            value     = charDB.bonusRollMythicPlusMinLevel,
            parent    = SS.bonusRollKeepInMythicPlus.label,
            since     = "1.11.0",
            onChanged = function(val) charDB.bonusRollMythicPlusMinLevel = val end,
        })

        g:Toggle({
            label    = SS.bonusRollKeepInRaids.label,
            desc     = SS.bonusRollKeepInRaids.desc,
            checked  = charDB.bonusRollKeepInRaids,
            parent   = SS.bonusRoll.label,
            onToggle = function(checked) charDB.bonusRollKeepInRaids = checked end,
        })

        local raidKeyToField = {
            lfr    = "bonusRollKeepInLFR",
            normal = "bonusRollKeepInNormalRaid",
            heroic = "bonusRollKeepInHeroicRaid",
            mythic = "bonusRollKeepInMythicRaid",
        }
        g:MultiSelect({
            label     = SS.bonusRollRaidDifficulties.label,
            desc      = SS.bonusRollRaidDifficulties.desc,
            parent    = SS.bonusRollKeepInRaids.label,
            options   = {
                { key = "lfr",    label = SS.bonusRollRaidDifficulties.optLFR },
                { key = "normal", label = SS.bonusRollRaidDifficulties.optNormal },
                { key = "heroic", label = SS.bonusRollRaidDifficulties.optHeroic },
                { key = "mythic", label = SS.bonusRollRaidDifficulties.optMythic },
            },
            isChecked = function(key) return charDB[raidKeyToField[key]] end,
            onToggle  = function(key, checked) charDB[raidKeyToField[key]] = checked end,
        })

        g:Toggle({
            label    = SS.bonusRollKeepInDelve.label,
            desc     = SS.bonusRollKeepInDelve.desc,
            checked  = charDB.bonusRollKeepInDelve,
            parent   = SS.bonusRoll.label,
            onToggle = function(checked) charDB.bonusRollKeepInDelve = checked end,
        })

        g:Toggle({
            label    = SS.bonusRollKeepInDungeon.label,
            desc     = SS.bonusRollKeepInDungeon.desc,
            checked  = charDB.bonusRollKeepInDungeon,
            parent   = SS.bonusRoll.label,
            onToggle = function(checked) charDB.bonusRollKeepInDungeon = checked end,
        })

        g:Toggle({
            label    = SS.bonusRollKeepInHunts.label,
            desc     = SS.bonusRollKeepInHunts.desc,
            checked  = charDB.bonusRollKeepInHunts,
            parent   = SS.bonusRoll.label,
            onToggle = function(checked) charDB.bonusRollKeepInHunts = checked end,
        })
    end

    ---------------------------------------------------------------------------
    -- Graphics (WoW Forever only)
    ---------------------------------------------------------------------------
    if forever then
        local FG = LuckyGrabbag.ForeverGraphics
        local SG = SS.foreverGraphics
        local g = panel:Group(SS.groups.graphics)

        g:Notice({ text = SG.notice })

        local function addRow(row)
            local cvar = row.cvar
            local parent = row.parent and SG.cvars[row.parent].label
            local function current() return FG.Get(cvar) end
            if row.kind == "Toggle" then
                g:Toggle({
                    SG.cvars[cvar],
                    parent   = parent,
                    checked  = function() return current() == 1 end,
                    onToggle = function(checked) FG.Set(cvar, checked and 1 or 0) end,
                })
            elseif row.kind == "Slider" then
                g:Slider({
                    SG.cvars[cvar],
                    parent    = parent,
                    min       = row.min,
                    max       = row.max,
                    step      = row.step,
                    value     = current,
                    onChanged = function(value)
                        -- Opening the panel sets each slider clamped to its range, which must not overwrite a value set outside it.
                        local now = current()
                        if (now < row.min or now > row.max) and (value == row.min or value == row.max) then return end
                        FG.Set(cvar, value)
                    end,
                })
            else
                local options, listed = {}, false
                for i, choice in ipairs(row.choices) do
                    options[i] = { key = choice[1], label = SG.levels[choice[2]] }
                    listed = listed or choice[1] == current()
                end
                if not listed then
                    options[#options + 1] = { key = current(), label = SG.levels.custom:format(current()) }
                end
                g:Select({
                    SG.cvars[cvar],
                    parent   = parent,
                    width    = 150,
                    options  = options,
                    value    = current,
                    onSelect = function(value) FG.Set(cvar, value) end,
                })
            end
        end

        for _, section in ipairs(FG.SECTIONS) do
            g:Section(SG.sections[section.key])
            for _, row in ipairs(section.rows) do
                if FG.IsKnown(row.cvar) then addRow(row) end
            end
        end

        g:Button({
            SG.restore,
            onClick = function()
                FG.Restore()
                panel:Refresh()
            end,
        })
    end

    addUnavailableGroup()
    panel:Finalize()

    local target = panel.whatsNewGroup
    if target then
        LuckyPromo:AddToRichGroup(target, "Luckys_Grab_Bag")
    end
end

-- Opens the panel on a group with one of its settings described in the About column.
function LuckyGrabbag.Settings:OpenTo(group, label)
    self.panel:SetActiveGroup(group)
    self.panel:Open()
    self.panel:UpdateAbout(group.byLabel[label])
end
