-- Lucky's Grab-bag: User-facing strings.
-- Centralised here so wording can be tweaked without hunting through feature files.
-- Format strings use Lua's standard %s / %d placeholders; pass through string.format at the call site.
LuckyGrabbag = LuckyGrabbag or {}

LuckyGrabbag.Strings = LuckyStrings.New("LuckyGrabbag.Strings", {
    addon = {
        title       = "Lucky's Grab-bag",
        prefix      = "|cff00cc00Lucky's Grab-bag:|r",
        errorPrefix = "|cffff0000Lucky's Grab-bag:|r",
    },

    minimap = {
        tooltipTitle  = "Lucky's Grab-bag",
        leftClick     = "Left-click: Open settings",
        rightClick    = "Right-click: Open settings",
        middleClick   = "Middle-click: Toggle dev mode",
        shiftDrag     = "Shift+drag: Move button",
        devModePrefix = "Dev mode ",
        devModeOn     = "ON",
        devModeOff    = "OFF",
    },

    dungeonPortals = {
        toggleTitle      = "Map Teleports",
        toggleDesc       = "Buttons on the map for every teleport you know: dungeon and raid entrances, class teleports, and teleport toys.",
        toggleRightClick = "Right-click to choose which teleports show",
        portalHint       = "Right-click to open the portal for your group",
        teleportHint     = "Right-click to teleport yourself",
        stateOn     = "|cff00cc00Shown|r",
        stateOff    = "|cffff4040Hidden|r",
    },

    autoRepair = {
        repaired      = "Repaired all items (%s from %s)",
        guildFunds    = "guild funds",
        personalFunds = "personal funds",
    },

    autoSellJunk = {
        soldOne  = "Sold 1 junk item for %s.",
        soldMany = "Sold %d junk items for %s.",
    },

    treatise = {
        withdrawn = "Withdrawn %s treatise.",
    },

    recipeSearchFilter = {
        allExpansions = "All Expansions",
    },

    concentrationView = {
        barLabel        = "Concentration",
        tooltipCurrent  = "Concentration: %d / %d",
        tooltipRecharge = "Full in %s",
        tooltipFull     = "Full",
    },

    auctionHouse = {
        quickbuyTooltip      = "CraftSim Quickbuy",
        testflightTooltip    = "TestFlight Buy Next",
        craftsimNotLoaded    = "CraftSim is not loaded.",
        testflightNotLoaded  = "TestFlight is not loaded.",
        clearFavouritesTooltip = "Clear all favourites",
        clearFavouritesConfirm = "Remove every item from your Auction House favourites?",
    },

    questShopping = {
        tooltip            = "Profession Quest Items",
        tooltipCycle       = "Click again for the next item",
        tooltipAuctionator = "Click to send every item to Auctionator",
        tooltipPrice       = "Click again to price up the next item",
        tooltipConfirm     = "Click again to buy %s for %s",
        priced             = "%s will cost %s. Click the button again to buy.",
        buying             = "Buying %s for %s.",
        tooltipPriceAuto   = "Click again to buy the next item outright",
        priceUnavailable   = "The Auction House would not price %s. Search again.",
        noListing          = "No listing found for %s. Search again.",
        notEnoughGold      = "Not enough gold to buy %s.",
        allBought          = "Bought everything on the list. Reopen the Auction House to shop again.",
        questCostsGold     = "That profession quest asks for gold, so it is left for you to finish.",
        questRewardChoice  = "That profession quest offers a choice of rewards, so it is left for you to finish.",
    },

    rankPriceCheck = {
        tooltip = "A higher rank of this item is available for %s",
        confirm = "A higher rank is listed for %s. You are about to buy a lower rank for %s.\n\nBuy the lower rank anyway?",
    },

    confirmPurchase = {
        tooltip = "Confirm Purchase",
    },

    bulkBuy = {
        max            = "Max",
        stack          = "Stack",
        confirm        = "Buy %d x %s?",
        stackPurchase  = "Stack purchase",
        stackSize      = "Stack size",
        partialStack   = "Partial stack",
        maxPurchase    = "Maximum purchase",
        canFit         = "You can fit",
        canAfford      = "You can afford",
        vendorHas      = "Vendor has",
    },

    vendorShoppingList = {
        tooltipNeeded = "Buy %d",
        tooltipStack  = "Buy %d stack (%d)",
        tooltipStacks = "Buy %d stacks (%d)",
    },

    transmogSets = {
        trackedOne     = "Now tracking %d appearance from %s.",
        trackedMany    = "Now tracking %d appearances from %s.",
        nothingToTrack = "Nothing new to track from %s.",
        skippedSuffix  = "%d could not be tracked.",
        trackedItem    = "Now tracking %s.",
        itemAlready    = "%s is already collected or being tracked.",
    },

    combatPrep = {
        readyCheck         = "Ready Check",
        readyCheckDesc     = "Asks everyone in the group whether they are ready.",
        readyCheckCaption  = "Ready",
        pullTimer          = "Pull Timer",
        pullTimerDesc      = "Starts a %d second countdown to the pull.",
        pullTimerValue     = "%ds",
        breakTimer         = "Break Timer",
        breakTimerDesc     = "Starts a %d minute break for the group.",
        breakTimerValue    = "%dm",
        cancelCaption      = "Stop",
        cancelPull         = "Cancel Pull Timer",
        cancelPullDesc     = "Stops the pull countdown for everyone.",
        cancelBreak        = "Cancel Break",
        cancelBreakDesc    = "Ends the break for everyone.",
        pingTargetFmt      = "Ping Target: %s",
        pingTargetDesc     = "Click to switch what your pings hit: everything, only the world, or only units.",
        pingTargets        = { [0] = "All", [1] = "World", [2] = "Units" },
        assignTanks        = "Assign Tanks",
        assignTanksDesc    = "Sets everyone in a tank role as a main tank.",
        assignTanksCaption = "Tanks",
        moveHint           = "Right-drag to move.",
        lock               = "Lock Position",
        lockDesc           = "Stops right-drag from moving the bar.",
        unlock             = "Unlock Position",
        unlockDesc         = "Lets you right-drag the bar to move it again.",
    },

    assignTanks = {
        assigned = "Main tank set for %s.",
        none     = "No tanks left to set as main tank.",
    },

    kickMacro = {
        created      = "Created 'Kick' macro using %s.",
        alreadyExists = "A macro named 'Kick' already exists.",
        slotsFull    = "Your character macro slots are full.",
        noInterrupt  = "No interrupt available for your current spec.",
        inCombat     = "Cannot create macros during combat.",
    },

    powerInfusion = {
        title        = "POWER INFUSION",
        currentFmt   = "Casts on: %s",
        noTarget     = "nobody yet",
        notInGroup   = "Join a party or raid to pick a target.",
        noRankings   = "Season 2 rankings are not available yet, so this is your group list.",
        targetSet    = "Power Infusion macro now casts on %s.",
        macroCreated = "Created the 'PI' macro and picked it up. Drop it onto your action bar.",
        slotsFull    = "Your macro slots are full. Free a slot and pick a target again.",
        inCombat     = "Cannot update macros during combat.",
    },

    autoCombatLog = {
        started = "Combat logging on (%s).",
        stopped = "Combat logging off.",
    },

    delveCompanion = {
        restored      = "Restored your delve companion loadout for %s: %s",
        restoreFailed = "Could not restore your delve companion loadout. Set it manually at the Delver's Supplies.",
        unknownChoice = "Unknown choice",
    },

    delveBoons = {
        title        = "Boons",
        turnedOff    = "Boons panel turned off. Turn it back on any time in %s.",
        settingsLink = "Settings",
        stats        = {
            "Maximum Health", "Movement Speed", "Primary Stat", "Haste",
            "Critical Strike", "Mastery", "Versatility", "Damage Reduction",
        },
    },

    dundunFinder = {
        tooltipTitle = "Find Dundun",
        tooltipBody  = "Targets Dundun, pings him and marks him with a star. Right-click and drag to move.",
    },

    omniumFolio = {
        restored      = "Restored Omnium Folio runes for %s: %s",
        restoreFailed = "Could not restore your Omnium Folio runes. Open the Omnium Folio and set them manually.",
        unknownRune   = "Unknown rune",
    },

    codexLoadouts = {
        title         = "Loadouts",
        save          = "Save",
        namePlaceholder = "Name this loadout",
        deleteHint    = "Right-click to delete",
        addedBy       = "Added by Lucky's Grab-bag",
        addedByTooltip = "Click to open this panel's setting",
        confirmDelete = "Delete the %s loadout?",
        empty         = "Pick your powers in the Codex, type a name above and click Save.",
        nothingActive = "Pick at least one power in the Corrosive Codex before saving a loadout.",
        loaded        = "Loaded your %s Codex loadout.",
        stuck         = "Could not finish loading your Codex loadout. Still to change: %s",
        interrupted   = "The Corrosive Codex closed before your loadout finished loading.",
    },

    decorTracking = {
        trackMissing        = "Track Missing",
        trackMissingTooltip = "Adds every decor piece this blueprint is missing to your decor shopping list, however many that is.",
        addedOne            = "1 decor piece added to your shopping list.",
        addedMany           = "%d decor pieces added to your shopping list.",
        raisedCounts        = "Raised the count on %d pieces already on your shopping list.",
        nothingMissing      = "Nothing missing to add, your shopping list already covers this blueprint.",

        listTitle           = "Decor Shopping List",
        listSubtitle        = "GRAB-BAG",
        listDescription     = "Decor you are short of. Available counts what a blueprint can use, so copies already placed in a house or dyed do not count. Any vendor selling one of these is flagged for you.",
        listEmpty           = "Nothing on the list yet. Open a blueprint's item list and press Track Missing.",
        headerDecor         = "Decor",
        headerAvailable     = "Available",
        clearAll            = "Clear All",
        clearCollected      = "Clear Collected",
        unknownDecor        = "Unknown decor",
        pinTooltipTitle     = "Find this piece",
        pinTooltip          = "Click to open the map where it can be found, and point the waypoint arrow at it. Blizzard's tracker holds 15 pieces at a time.",
        pinUntrackTooltip   = "Right-click to take it out of Blizzard's tracker.",
        locationPending     = "Still looking up where that comes from, try again in a moment.",
        locationUnknown     = "No known location for that piece.",
        blizzardFull        = "Blizzard's tracker is full at %d. Take something out of it first.",
        blizzardUntrackable = "Blizzard has no source to point you at for that piece.",

        vendorBuyHint       = "Alt-right-click to buy the %d you still need.",
        buyAll              = "Buy All Needed",
        buyAllWithCost      = "Buy All Needed (%s)",
        buyAllTooltip       = "Buys everything this vendor stocks that is on your shopping list, in the amounts you are short of. Right-click and drag to move this button.",
        buyAllConfirm       = "Buy %d decor pieces for %s?",
        buyAllOtherCost     = "Some are paid for with currency or items on top of that.",
        buying              = "Buying %d x %s.",
        cannotAfford        = "You cannot afford even one of those.",
    },

    blueprintImportHistory = {
        menuTitle           = "Recent Codes",
        buttonTooltip       = "Recent codes",
        buttonTooltipDetail = "The last blueprint codes you entered. Pick one to fill it in again.",
        buttonTooltipEmpty  = "Codes you enter are remembered here, the last ten of them.",
        deleteTooltip       = "Remove this code from the list.",
        renameTooltip       = "Give this code a name.",
        namePaneTitle       = "Name This Code",
        namePaneHint        = "Shows in the Recent Codes list in place of the raw code.",
    },

    craftingOrderAlts = {
        title   = "YOUR CRAFTERS",
        tooltip = "Click to fill in the To field with this character.",
    },

    stockistHandover = {
        moved           = "Reagent Mains, Lumber, Treatise and your Custom Item Whitelist now run from Warband Stockist. Your settings carried over as sets on its Sets page.",
        whitelistSet    = "Custom Item Whitelist",
        treatiseNotice  = "Treatise withdrawal now runs from Warband Stockist, as the Weekly Treatise set on its Sets page.",
    },

    warboundAutoDeposit = {
        movedToStockist = "Warbound gear deposit has moved to Warband Stockist. Your settings were carried over; find them on the Warbound tab in Warband Stockist's settings.",
        whitelistTitle  = "Whitelist",
        whitelistHint   = "Add item links or IDs to always auto-deposit them, or drag an item here from your bags. Right-click to remove.",
        addLabel        = "Add:",
        addButton       = "Add",
        listHeader      = "WHITELISTED ITEMS (right-click to remove)",
    },

    reagentMains = {
        title             = "Reagent Mains",
        subtitle          = "GRAB-BAG",
        description       = "Pick which characters keep each category. Anyone not listed deposits those reagents on opening the warband bank.",
        excludedLabel     = "Excluded characters",
        excludedTooltip   = "These characters are never asked to deposit anything, regardless of category assignments. Useful for bank alts.",
        detectButton      = "Detect Professions",
        detectTooltip     = "Re-scan the current character's professions and refresh hints.",
        headerCategory    = "Category",
        headerMain        = "Main",
        headerProfessions = "Professions",
        ddNone            = "None",
        ddAllOption       = "All (everyone keeps)",
        ddAllShort        = "All",
        ddMultiCharsFmt   = "%d characters",
    },

    -- Reagent category display names. Keys mirror LuckyGrabbag.ReagentMainsData.Categories keys.
    reagentCategories = {
        herb       = "Herbs",
        leather    = "Leather",
        cloth      = "Cloth",
        metalstone = "Metal & Stone",
        gems       = "Gems",
        enchanting = "Enchanting",
        cooking    = "Cooking",
        elemental  = "Elemental",
        crafting   = "Crafting Reagents",
        finishing  = "Finishing Reagents",
        other      = "Other",
    },

    mailSendAll = {
        notAtMailbox    = "Open the Send Mail tab at a mailbox first.",
        categoryChanged = "That category is no longer on screen. Alt-right-click it again.",
        noRecipient     = "Type a recipient in the To field first.",
        nothingToSend   = "Nothing in that category to send.",
        inCombat        = "Mail cannot be sent in combat.",
        defaultSubject  = "Items",
        starting        = "Sending to %s. Alt-right-click the category again to stop.",
        finished        = "Sent %d mails.",
        cancelled       = "Stopped after %d mails.",
        interrupted     = "Stopped after %d mails.",
        timedOut        = "That mail did not send, so the rest were left in your bags.",
        hitLimit        = "Stopped at the %d mail limit. Alt-right-click the category to carry on.",
    },

    enchantStats = {
        familiarTooltip = "+%d Intellect, 1 hour",
    },
    spellRanks = {
        badge = "R%d",
    },
    altClickSpells = {
        altClick         = "Alt Right-Click",
        plainClick       = "Right-Click",
        tooltipHint      = "%s to cast %s",
        tooltipHintBound = "%s or %s to cast %s",
        bindingHeader    = "Lucky's Grab-bag",
        bindingName      = "Disenchant or Comprehend Hovered Bag Item",
    },

    massDelete = {
        openButton  = "Mass Delete",
        openTooltip = "Puts this delete on hold and opens a list instead. Click items in your bags to queue them, then delete the lot from the list.",
        title       = "Mass Delete",
        hint        = "Click items in your bags to add them. Click a row to take it back out.",
        deleteNext  = "Delete next item (%d to go)",
        deleteLast  = "Delete the last item",
        deleteEmpty = "Nothing to delete",
        perClick    = "One deletion per click is a game rule, but every mouse wheel notch counts as a click, so hover here and spin the wheel to run the list down fast.",
        more        = "+%d more",
        finished    = "Deleted %d items.",
        finishedOne = "Deleted 1 item.",
        itemMoved   = "Skipped %s, it is not in your bags any more.",
    },

    massDisenchant = {
        title       = "Mass Disenchant",
        hint        = "Choose an item, then press Disenchant Next. Right-click an item to omit it for this session.",
        empty       = "No uncommon or rare weapons or armor in your bags.",
        destroyNext = "Disenchant Next",
        omitHint    = "Right-click to omit this item for this session.",
        inCombat    = "Cannot open Mass Disenchant in combat.",
        noSkill     = "Learn Enchanting's Disenchant spell first.",
    },

    useItems = {
        shownAnywhere = "Use Items Popup shown everywhere until you type /grabbag items again or reload.",
        restedOnly    = "Use Items Popup back to rest areas only.",
        inCombat      = "The popup updates once you leave combat.",
        customAdded     = "Added %s to the Use Items Popup. Its button shows once you hold %d.",
        customRemoved   = "Removed %s from the Use Items Popup.",
        customNotListed = "%s is not one of your added items.",
        customEmpty     = "You have not added any items. Type /grabbag items add followed by an item link or ID, and optionally how many you need before it shows.",
        customHeader    = "Your added items:",
        customEntry     = "  %s (%d), shows at %d",
        customUsage     = "Type /grabbag items add or remove, followed by an item link or ID. Add takes an optional count, such as /grabbag items add 12345 5.",
        customTitle       = "Your Use Items",
        customHint        = "Type an item ID, or drag an item here from your bags. Count is how many you need before its button shows, for items used in batches. Right-click an item to remove it.",
        customItemLabel   = "Item ID:",
        customCountLabel  = "Count:",
        customAddButton   = "Add",
        customRowCount    = "Shows at %d",
        customWindowEmpty = "No items added yet.",
    },

    friendsOverlay = {
        placeholder = "Friends Overlay: drag to move",
        fontLoading = "Loading font...",
        lock        = "Lock Position",
        lockDesc    = "Locks the overlay in place so the mouse passes through it. Unlock it again in settings under Social.",
        alliance    = "A",
        horde       = "H",
        games = {
            [1]   = "Retail",
            [2]   = "Classic",
            [5]   = "TBC Classic",
            [11]  = "Wrath Classic",
            [14]  = "Cata Classic",
            [18]  = "Forever",
            [19]  = "Mists Classic",
            other = "Other WoW",
        },
    },

    reminders = {
        repair       = "Repair your gear",
        repairDetail = "%d%%",
        houseUpgrade = "Upgrade your house",
        enchants     = "Missing enchants",
        slotCount    = "%d slots",
        sockets      = "Empty gem sockets",
        greatVault   = "Open the Great Vault",
        tradingPost  = "Collect your Trader's Tender",
        bags         = "Bags nearly full",
        bagsDetail   = "%d free",
        mail         = "You have mail",
    },

    settings = {
        controllerBags = {
            label = "Controller Bag Navigation",
            desc = "On WoW Forever, move between adjacent slots and bag buttons in the combined bags while using a controller.",
        },
        spellRanks = {
            label = "Lower Spell Rank Badges",
            desc = "On WoW Forever, action bar buttons holding a lower rank of a spell than the highest you know show that rank, like 'R1' on Frostbolt Rank 1.",
        },
        comprehensionRank = {
            label = "Comprehension Card",
            desc  = "Mages only, on WoW Forever. Adds a Comprehension card beside First Aid on the Professions overview, with your skill, its cap and a Comprehend Scroll button, since the game shows the skill nowhere else.",
        },
        groups = {
            general      = "General",
            vendors      = "Vendors",
            auctionHouse = "Auction House",
            crafting     = "Professions",
            inventory    = "Inventory",
            combat       = "Combat",
            delves       = "Delves",
            housing      = "Housing",
            reminders    = "Reminders",
            social       = "Social",
            interface    = "Interface",
            graphics     = "Graphics",
            notOnForever = "Not on WoW Forever",
        },
        sections = {
            automation     = "Automation",
            purchasing     = "Purchasing",
            tooltips       = "Tooltips",
            wardrobe       = "Wardrobe",
            bonusRolls     = "Bonus Rolls",
            worldMap       = "World Map",
            tradingPost    = "Trading Post",
            quests         = "Quests",
            craftingWindow = "Crafting Window",
            disenchanting  = "Disenchanting",
            altsWarband    = "Alts & Warband",
            bankQueue      = "Bank Queue",
            itemIcons      = "Item Icon Enhancements",
            remindersGear  = "Gear",
            remindersHousing = "Housing",
            remindersRewards = "Rewards",
            remindersInventory = "Inventory",
            friendsWho     = "Who's Listed",
            friendsLayout  = "Layout",
            friendsText    = "Text",
            friendsLines   = "Line Details",
        },
        devMode = {
            label = "Dev Mode",
            desc  = "Development logging and diagnostics. Has no visible effect for regular users.",
        },
        minimapButton = {
            label = "Minimap Button",
            desc  = "Shows the Grab-bag button on the minimap. Shift-drag to move.",
        },
        reminders = {
            label = "Reminders",
            desc  = "Opens the Reminders window when you log in or enter a city or inn, listing what needs doing. Turning this off silences every reminder on this page. Low stock from Lucky's Warband Stockist still shows, and is switched off per set there.",
        },
        remindRepair = {
            label = "Repair Reminder",
            desc  = "Adds a line to the Reminders window while a piece of your gear is below half durability.",
        },
        remindHouseUpgrade = {
            label = "House Upgrade Reminder",
            desc  = "Adds a line to the Reminders window once your house has earned enough House XP for its next level and you have not upgraded it yet.",
        },
        remindEnchants = {
            label = "Missing Enchants Reminder",
            desc  = "Adds a line to the Reminders window while a piece of your equipped gear that can take an enchant has none. Only at max level.",
        },
        remindEnchantsIgnore = {
            label = "Ignore Slots",
            desc  = "Slots the Missing Enchants Reminder leaves alone, for a slot you never enchant.",
        },
        remindSockets = {
            label = "Empty Sockets Reminder",
            desc  = "Adds a line to the Reminders window while your equipped gear has an empty gem socket. Only at max level.",
        },
        remindGreatVault = {
            label = "Great Vault Reminder",
            desc  = "Adds a line to the Reminders window while a reward is waiting for you in the Great Vault.",
        },
        remindTradingPost = {
            label = "Trading Post Reminder",
            desc  = "Adds a line to the Reminders window while Trader's Tender is waiting for you in the Collector's Cache at the Trading Post.",
        },
        remindTradingPostFullTrack = {
            label = "Only When the Chest Is Full",
            desc  = "Waits until the Collector's Cache is full before reminding you, so you collect your Trader's Tender in one trip.",
        },
        remindBags = {
            label = "Full Bags Reminder",
            desc  = "Adds a line to the Reminders window while you have fewer than 5 free bag slots. Reagent and profession bags are not counted.",
        },
        friendsOverlay = {
            enabled = {
                label = "Friends Overlay",
                desc  = "Lists your online friends on screen as plain text, with no window or background, so you can see who is on at a glance without opening the friends list.",
            },
            unlocked = {
                label = "Unlock to Move",
                desc  = "Shows a dark backing behind the overlay so you can drag it, with a lock button beside it to lock it again. While locked, the mouse passes straight through it.",
            },
            hideInCombat = {
                label = "Hide in Combat",
                desc  = "Hides the overlay while you are in combat.",
            },
            showBNet = {
                label = "Battle.net Friends",
                desc  = "Lists your online Battle.net friends, including those playing other games.",
            },
            showOutOfGame = {
                label = "Out of Game Friends",
                desc  = "Also lists Battle.net friends who are signed in to the Battle.net app or mobile app but not playing a game.",
            },
            showCharacter = {
                label = "Character Friends",
                desc  = "Lists your online character friends.",
            },
            showGuild = {
                label = "Guild Members",
                desc  = "Also lists your online guild members, after your friends. Anyone already listed as a friend is not repeated.",
            },
            sameVersionOnly = {
                label = "Only This Version of WoW",
                desc  = "Hides Battle.net friends who are not playing your version of WoW, such as Retail friends while you are on WoW Forever, or friends in other games.",
            },
            hideOtherFaction = {
                label = "Hide Opposite Faction",
                desc  = "Hides friends playing a character of the other faction.",
            },
            order = {
                label = "Order",
                desc  = "Which kind of friend is listed first.",
                bnetFirst      = "Battle.net first",
                characterFirst = "Character first",
            },
            max = {
                label = "Most Friends Shown",
                desc  = "The most friends the overlay lists. When more are online, your Battle.net favourites are kept first.",
            },
            reverse = {
                label = "Reverse Order",
                desc  = "Flips the list, so the friend normally listed first is listed last.",
            },
            growth = {
                label = "Grow Direction",
                desc  = "Which edge of the overlay stays where you placed it as the list grows. Down keeps the top edge, Up keeps the bottom edge. Turn on Reverse Order too to keep the first friend next to that edge.",
                down  = "Down",
                up    = "Up",
            },
            highlight = {
                label = "Highlight New Arrivals",
                desc  = "How many seconds a friend's line stays highlighted after they come online. Set to 0 to turn it off.",
            },
            fields = {
                label    = "Show",
                desc     = "What each line shows after the friend's name. Game appears when a friend is playing something other than your version of WoW.",
                level    = "Level",
                class    = "Class",
                faction  = "Faction",
                location = "Location",
                game     = "Game",
            },
            font = {
                label = "Font",
                desc  = "The overlay's font. Fonts from SharedMedia are listed too when you have it installed.",
            },
            size = {
                label = "Font Size",
                desc  = "How large the overlay's text is.",
            },
            opacity = {
                label = "Opacity",
                desc  = "How see-through the whole overlay is.",
            },
            shadow = {
                label = "Drop Shadow",
                desc  = "Adds a soft shadow behind the text so it stays readable over bright scenery.",
            },
            color = {
                label = "Text Colour",
                desc  = "The colour of any text not coloured by the options below.",
            },
            classColors = {
                label = "Class Colours",
                desc  = "Colours each character name and class in its class colour.",
            },
            wholeLineClass = {
                label = "Whole Line in Class Colour",
                desc  = "Colours a friend's entire line in their class colour.",
            },
            factionColors = {
                label = "Faction Colours",
                desc  = "Colours the faction letter blue for Alliance and red for Horde.",
            },
            levelColors = {
                label = "Level Difficulty Colours",
                desc  = "Colours each level the way quest levels are coloured, so friends near your level stand out.",
            },
        },
        remindMail = {
            label = "Mail Reminder",
            desc  = "Adds a line to the Reminders window while you have unread mail.",
        },
        autoRepair = {
            label = "Auto Repair",
            desc  = "Automatically repair all damaged gear when you open a vendor that can repair.",
        },
        useGuildFunds = {
            label = "Use Guild Funds",
            desc  = "Pays from the guild bank when allowed, otherwise your own gold.",
        },
        autoSellJunk = {
            label = "Auto Sell Junk",
            desc  = "Automatically sells grey-quality junk items when you open a vendor, and reports the total earned in chat.",
        },
        autoSortBags = {
            label = "Auto Sort Bags",
            desc  = "Sorts your bags after Auto Sell Junk finishes and when you close a vendor window.",
        },
        autoSortBagsForeverOnly = {
            label = "Only on WoW Forever",
            desc  = "Skips sorting on other versions of the game.",
        },
        autoSortBagsControllerOnly = {
            label = "Only When Using a Controller",
            desc  = "Skips sorting while you are playing with a keyboard and mouse.",
        },
        confirmPurchase = {
            label = "Easy Confirm Purchase",
            desc  = "Shows a large tick button on vendor currency, sell, 'no longer refundable', and 'bind on equip' popups, anchored on the item where possible.",
        },
        confirmPurchaseOnSide = {
            label = "Button on Side",
            desc  = "Floats the tick button next to the vendor window instead of overlaying the clicked item. Right-click drag to move.",
        },
        bulkBuy = {
            label = "Bulk Buy",
            desc  = "BuyEmAll's shift-click buying, built in. Shift-clicking an item at a vendor opens BuyEmAll's window to buy any amount, with Stack and Max buttons, instead of the default stack splitter. Stands down while BuyEmAll itself is installed.",
        },
        bulkBuyConfirm = {
            label = "Confirm Large Purchases",
            desc  = "Asks before buying more than one stack at once.",
        },
        vendorShoppingList = {
            label = "Vendor Shopping List",
            desc  = "Lists anything on your Auctionator shopping lists that the vendor sells in a panel to the right of the vendor window. Each item has a button to buy the amount the list asks for and a button to buy that amount rounded up to full stacks.",
        },
        quickbuy = {
            label = "CraftSim Quickbuy",
            desc  = "Adds a button next to the Auction House. Each click buys one row from your CraftSim shopping list.",
        },
        questShopping = {
            label = "Easy buy profession quest items",
            labelNoAuctionator = "Find profession quest items",
            desc  = "Adds a button next to the Auction House that sends every item your profession quests still need to Auctionator at once, filtered to the quality each quest asks for. Clicking again prices the first item, and once more buys it.",
            descNoAuctionator = "Adds a button next to the Auction House that searches for the items your profession quests still need, one per click. Buying needs Auctionator, and Blizzard's own search cannot filter on crafting quality, so every quality comes back and you pick the right one.",
        },
        questShoppingAutoBuy = {
            label = "Buy without confirming",
            desc  = "Skips the price check. The first item is bought the moment the Auction House prices it, with no second click and no chance to look at the total first.",
        },
        testflightBuy = {
            label = "TestFlight Buy Next",
            desc  = "Adds a button next to the Auction House that steps through Auctionator's purchase workflow — selecting, buying, and confirming each item in turn.",
        },
        professionQuestAutoAccept = {
            label = "Auto Accept profession quests",
            desc  = "Accepts a profession quest the moment its giver offers it. Every other quest is left alone.",
            note  = "Hold Shift as you talk to an NPC and both of these stand down for that visit, leaving the quest to you.",
        },
        professionQuestAutoTurnIn = {
            label = "Auto Hand in profession quests",
            desc  = "Hands a profession quest back as soon as you have what it asked for. One that offers a choice of rewards, or wants gold, is left for you.",
            note  = "Hold Shift as you talk to an NPC and both of these stand down for that visit, leaving the quest to you.",
        },
        treatise = {
            label = "Withdraw Treatise from Warbank",
            desc  = "Withdraws unused Thalassian Treatises for your professions when you open the warband bank.",
        },
        cookingButtons = {
            label = "Cooking Utility Buttons",
            desc  = "Adds Campfire, Chef's Hat and Pierre buttons next to the Cooking window. Pierre shows only if you have him.",
        },
        reagentMains = {
            label = "Reagent Mains",
            desc  = "Deposits reagents into the warband bank that belong to a different character.",
        },
        reagentMainsCurrentExpOnly = {
            label = "Only current expansion",
            desc  = "Only deposit reagents from the current expansion. Older expansion materials stay in your bags.",
        },
        configureMains = {
            label = "Configure mains…",
            desc  = "Assign reagent categories to characters.",
        },
        warboundAutoDeposit = {
            label = "Auto-Deposit Warbound Items",
            desc  = "Deposits warbound armor, weapons, and tokens into the warband bank when you open it.",
        },
        warboundDepositArmor = {
            label = "Warbound Armor",
            desc  = "Auto-deposit warbound armor.",
        },
        warboundDepositWeapons = {
            label = "Warbound Weapons",
            desc  = "Auto-deposit warbound weapons.",
        },
        warboundDepositTokens = {
            label = "Warbound Tokens",
            desc  = "Auto-deposit warbound tokens.",
        },
        warboundDepositLumber = {
            label = "Lumber",
            desc  = "Auto-deposit lumber.",
        },
        ahQualityIcons = {
            label = "Quality icon column",
            desc  = "Lines up the quality icons in the Auction House browse list in a column of their own, on either side of the item name, so an item's rank shows even when its name is too long to fit. Off leaves each icon at the end of its name.",
            off   = "Off",
            left  = "Icons on Left",
            right = "Icons on Right",
        },
        rankPriceFlag = {
            label = "Flag overpriced lower ranks",
            desc  = "Marks an item in the Auction House browse list when a higher rank of it is listed for the same price or less. Covers every ranked item from the current expansion, and works in Auctionator's shopping list too.",
        },
        rankPriceConfirm = {
            label = "Confirm buying an overpriced lower rank",
            desc  = "Asks before you buy a ranked item from the current expansion while a higher rank of it is listed for the same price or less. Applies to the Buy button in Blizzard's Auction House window.",
        },
        warboundItemWhitelist = {
            label = "Custom Item Whitelist",
            desc  = "Add specific items to always auto-deposit. Use with the button below.",
        },
        configureWhitelist = {
            label = "Configure whitelist…",
            desc  = "Add or remove items from the auto-deposit whitelist.",
        },
        useItems = {
            label = "Use Items Popup",
            desc  = "Floating buttons for Payouts, Glimmers/Flickers, and Treatises in your bags. Draggable; hides when empty.",
        },
        useItemsCustom = {
            label = "Your items…",
            desc  = "Add your own items to the popup by ID or by dragging them in, with how many you need before each button shows. Also /grabbag items add, remove or list.",
        },
        useItemsCityOnly = {
            label = "Only while rested",
            desc  = "Hides the popup outside rest areas.",
        },
        useItemsShowCombinable = {
            label = "Show finishing reagents",
            desc  = "Adds a button for finishing reagents that combine into a better one, such as 5 Multicraft Matrix into a Multicraft Manifold. Appears once you hold 5.",
        },
        useItemsGrow = {
            label = "Grow direction",
            desc  = "Which way the popup grows as buttons are added. The edge it grows from stays where you put it.",
            right = "Right",
            left  = "Left",
            down  = "Down",
            up    = "Up",
        },
        useItemsScale = {
            label  = "Scale",
            desc   = "Size of the popup and its buttons.",
            suffix = "%",
        },
        useItemsMaxButtons = {
            label = "Buttons shown",
            desc  = "Most buttons the popup shows at once. Extra items wait until one is used up.",
        },
        useItemsShowDecor = {
            label = "Show decor",
            desc  = "Adds one button for the decor in your bags. It uses one piece per click, and the next piece takes its place until your bags are clear.",
        },
        massDelete = {
            label = "Mass Delete",
            desc  = "Adds a Mass Delete button beside the popup that confirms deleting an item. It opens a list you fill by clicking items in your bags, then the Delete button clears the list, one item per click or mouse wheel notch, which is as fast as the game allows.",
        },
        comprehendScroll = {
            label = "Alt Right-Click to Comprehend Scrolls",
            desc  = "Mages only. Hold Alt and right-click an untranslated scroll in your bags to cast Comprehend Scroll on it. Does nothing in combat.",
        },
        comprehendScrollNoAlt = {
            label = "Without Alt",
            desc  = "Right-click an untranslated scroll to comprehend it without holding Alt. While you hover the scroll it can't be picked up or dragged.",
        },
        mailSendAll = {
            label = "Send a whole category by mail",
            desc  = "Right-clicking a Baganator category at the mailbox loads 12 items into the post, which is one mail's worth. Hold Alt while you right-click and it keeps refilling and sending until the category is empty. Fill in the To field first. Alt-right-click the category again to stop a run part way.",
        },
        combatPrep = {
            label = "Combat Prep Window",
            desc  = "Pull timer and ready check buttons while you are in a group in a dungeon, or leading or assisting a raid. Shows out of combat. Right-click drag to move.",
        },
        combatPrepReadyCheck = {
            label = "Ready Check Button",
            desc  = "Show the ready check button on the combat prep window.",
        },
        combatPrepPingTarget = {
            label = "Ping Target Button",
            desc  = "Show a button on the combat prep window that cycles what your pings hit: everything, only the world, or only units.",
        },
        combatPrepAssignTanks = {
            label = "Assign Tanks Button",
            desc  = "In a raid, show a button on the combat prep window that sets everyone in a tank role as a main tank. Blizzard only lets this happen from a click, so it cannot run on its own.",
        },
        pullTimerMythic = {
            label  = "Pull Timer (Mythic+)",
            desc   = "Pull countdown length in Mythic+.",
            suffix = "s",
        },
        pullTimerRaid = {
            label  = "Pull Timer (Raid)",
            desc   = "Pull countdown length in raids.",
            suffix = "s",
        },
        breakTimer = {
            label  = "Break Timer Duration",
            desc   = "Default break length. When DBM or BigWigs is installed, the break is sent through it so your whole group sees the timer. Otherwise a standard countdown is used.",
            suffix = "m",
        },
        kickMacro = {
            label = "Create Kick Macro",
            desc  = "Creates a 'Kick' macro using your class interrupt.\n\nIf you have a focus set, it interrupts that target — letting you kick a caster without switching away from your main target.\n\nWith no focus, it grabs the nearest enemy, kicks them, then clears focus so the next press does the same.",
        },
        rotationGlow = {
            label = "Rotation Glow",
            desc  = "Animates the next-cast spell on the Essential Cooldown Viewer. Enable the viewer in Edit Mode.",
        },
        omniumFolio = {
            label = "Per-Spec Omnium Folio Runes",
            desc  = "Remembers your Omnium Folio rune choices for each specialization and restores them when you switch specs. A chat message shows which runes were swapped back.",
        },
        dundunFinder = {
            label = "Dundun Finder",
            desc  = "Floating button inside a bountiful delve, once Delver's Journey rank 3 has unlocked the Shrine of Abundance. Clicking it targets Dundun, pings him and marks him with a star. Right-click and drag to reposition.",
        },
        delveBoons = {
            label = "Boons Panel",
            desc  = "Shows the stats your Boons buff grants in a small panel while you are in a delve, so you don't have to find the buff and hover it. Stats you have not collected yet are left out, and a stat shimmers when it goes up and stays highlighted until your next pickup. Loa-Spirit conduit buffs in the Labyrinth of Kindo'jan are listed too, with the time they have left. The game hides aura details in combat, so the panel dims until combat ends. Boons that raise health, movement speed, your primary stat or damage reduction still count up as you pick them up; the others show once combat ends. Right-click and drag to move, or click the X to turn it off.",
        },
        delveCompanion = {
            label = "Per-Spec Companion Loadout",
            desc  = "Remembers your delve companion's role and curios for each specialization. Refills any slot a delve hands back empty, and swaps the whole loadout when you switch specs. A slot you set yourself is left alone. A chat message shows what was restored.",
        },
        codexLoadouts = {
            label = "Corrosive Codex Loadouts",
            desc  = "Adds a window beside the Corrosive Codex where you save the powers you have picked as a named loadout, then swap to any saved loadout with one click. Loadouts are shared by every character on your account.",
        },
        autoEnterLabyrinth = {
            label = "Auto-enter Labyrinth Chambers",
            desc  = "Skips the confirmation when you open a door to the next chamber of a Labyrinth, so you walk straight through.",
        },
        legendaryCurios = {
            label = "Legendary Rank 5 Curios",
            desc  = "Colours rank 5 curios orange, like legendary items, in your delve companion's curio list, your bags (Baganator included) and their tooltips. The game shows them purple, the same as rank 4.",
        },
        piPicker = {
            label = "Power Infusion Picker",
            desc  = "For priests: shows a window in dungeons, raids, and grouped scenarios such as delves to pick who receives your Power Infusion. Clicking a name updates a 'PI' macro that casts Power Infusion on that player, falling back to your focus and then yourself when they are unavailable. Drag the macro to your action bar once, then pick new targets any time. Right-click drag to move the window.",
        },
        piFocusFirst = {
            label = "Focus Before Picked Player",
            desc  = "The PI macro casts on your focus ahead of the picked player, instead of only when the picked player is unavailable.",
        },
        autoCombatLog = {
            label = "Auto Combat Logging",
            desc  = "Starts combat logging when you enter the raid or Mythic+ content selected below, and stops it when you leave. Your log file is ready for Warcraft Logs without ever typing /combatlog.",
        },
        autoCombatLogMythicPlus = {
            label = "Log Mythic+",
            desc  = "Start logging when a Mythic+ keystone run begins.",
        },
        autoCombatLogRaids = {
            label = "Log Raids",
            desc  = "Start logging when you enter a raid at one of the selected difficulties.",
        },
        autoCombatLogRaidDifficulties = {
            label     = "Difficulties",
            desc      = "Limit which raid difficulties start logging.",
            optLFR    = "Raid Finder",
            optNormal = "Normal",
            optHeroic = "Heroic",
            optMythic = "Mythic",
        },
        autoCombatLogCurrentSeason = {
            label = "Current Season Only",
            desc  = "Only log raids from the current raid tier. Older raids never start logging. Mythic+ keys are always current content.",
        },
        delveMap = {
            label = "Trovehunter's Bounty",
            desc  = "Floating button to use your Trovehunter's Bounty, or last season's Bounty Map, when you're inside a delve that meets the minimum level. Right-click and drag to reposition.",
        },
        dungeonPortals = {
            label = "Map Teleports",
            desc  = "Buttons on the world map for every teleport you know: dungeon and raid entrances, class teleports where they land, and teleport toys like Dundun's Abundant Travel Method. Each kind can be hidden below.",
        },
        dungeonPortalsDungeons = {
            label = "Dungeon and Raid Teleports",
            desc  = "Buttons on the dungeon and raid entrance icons for the teleports you have earned.",
        },
        dungeonPortalsClass = {
            label = "Class Teleports",
            desc  = "Buttons for your class's own teleports, placed where each spell lands: a mage's city Teleports.",
        },
        dungeonPortalsToys = {
            label = "Toy Teleports",
            desc  = "Buttons for teleport toys, such as Dundun's Abundant Travel Method on the active Abundance event.",
        },
        delveMapMinLevel = {
            label = "Minimum Delve Level",
            desc  = "Only show the Trovehunter's Bounty and flute buttons in delves at or above this tier.",
        },
        delveFlute = {
            label = "Nemesis Flute Reminder",
            desc  = "Shows your Scalebound Herald's Flute once you reach a delve's respawn point, if you haven't looted a Trovehunter's Bounty this week. Right-click and drag to reposition.",
        },
        delveFlareGun = {
            label = "Delver's Flare Gun for Keys",
            desc  = "Shows your Midnight Delver's Flare Gun in a delve when you hold fewer than 2 Restored Coffer Keys and haven't bought both of this week's keys from Brann. Right-click and drag to reposition.",
        },
        blueprintTrackMissing = {
            label = "Track Missing Decor Button",
            desc  = "Adds a Track Missing button to a blueprint's item list. It puts every decor piece you are short of onto your shopping list, with the number the blueprint wants.",
        },
        blueprintImportHistory = {
            label = "Blueprint Import History",
            desc  = "Adds a button to the blueprint import window listing the last 10 codes you entered. Pick one to fill it in again.",
        },
        highlightTrackedDecor = {
            label = "Flag Shopping List Decor at Vendors",
            desc  = "Puts a green glow and the number you still need on any vendor item that grants a decor piece from your shopping list.",
        },
        decorAutoBuy = {
            label = "Alt-Right-Click to Buy What You Need",
            desc  = "Alt-right-click a flagged vendor item and it buys the number you are still short of, in one go. Off by default, since it spends your gold without a confirmation.",
        },
        decorVendorPreview = {
            label = "Preview Decor at Vendors",
            desc  = "Hovering a vendor item that grants a decor piece shows the piece as a rotating model beside its tooltip, on whichever side has the room.",
        },
        openDecorList = {
            label = "Open Shopping List",
            desc  = "Opens the decor shopping list, where you can see what each piece needs, drop pieces you no longer want, and send one to Blizzard's tracker for a map pin. Also available as /grabbag decor.",
        },
        alwaysCompareItems = {
            label = "Always Compare Items",
            desc  = "Shows the comparison tooltip beside gear you hover over. Turn it off to see comparisons only while holding Shift. This is a game setting, so it applies to every character and stays put if you disable the addon.",
        },
        rememberTradingPostAnimations = {
            label = "Remember Trading Post Animations",
            desc  = "Remembers your Combat Animation and Mount Special checkbox choices in the Trading Post when you change items, reopen the window, or log back in. Applies across your characters.",
        },
        transmog = {
            label = "Keep Active Transmog Tab",
            desc  = "Keeps whichever tab you're on when switching outfits at the transmog NPC, instead of jumping back to Items. Clicking a slot still opens Items.",
            note  = "This has moved to Lucky's Wardrobe, which now handles it natively. The setting here is turned off and no longer does anything.",
        },
        trackTransmogSets = {
            label = "Shift-Click Set Tracking",
            desc  = "Shift-click a set on the Appearances Sets tab to track every appearance you are still missing from it, just like shift-clicking an item on the Items tab.",
            note  = "This has moved to Lucky's Wardrobe, which now handles it natively. The setting here is turned off and no longer does anything.",
        },
        autoTipAlt = {
            label = "1s Tip on Alt Work Orders",
            desc  = "When sending a personal work order to one of your own characters, automatically sets the tip to 1 silver.",
        },
        craftingOrderAlts = {
            label = "Alt Crafter Buttons",
            desc  = "Adds a panel beside the Crafting Orders window listing your characters with the profession for the item you are ordering. Click a name to make it a Personal order to that character. A character shows up once you have logged in on it with Grab-bag enabled.",
        },
        spendToNextPerk = {
            label = "Spend to Next Perk",
            desc  = "Shift-clicking a profession specialisation node automatically spends knowledge points up to the next perk threshold (every 5 ranks).",
        },
        recipeSearchFilter = {
            label = "Search Selected Expansion Only",
            desc  = "When searching recipes, only shows results from the expansion selected in the Filter dropdown. An All Expansions option at the top of that list searches everything at once, which is Blizzard's normal behaviour.",
        },
        concentrationView = {
            label = "Concentration on Profession Book",
            desc  = "Adds a Concentration bar above each profession's skill bar in the Profession Book, so you can see your Concentration for both at a glance without opening each one.",
        },
        altClickDisenchant = {
            label = "Alt Right-Click to Disenchant",
            desc  = "Hold Alt and right-click an uncommon, rare or epic weapon or armor piece in your bags to disenchant it. Does nothing in combat.",
        },
        massDisenchantAutoOpen = {
            label = "Open Mass Disenchant Automatically",
            desc  = "Opens the Mass Disenchant window after you successfully disenchant an item in a rested area.",
        },
        enchantBadges = {
            label = "Stat Text",
            desc  = "Marks enchants, missives and gems with their stat so you can tell them apart at a glance: H haste, C crit, M mastery, V versatility, Sp speed, Le leech, Av avoidance. Two-stat items show both, like Crit and Haste as 'C&H'. On a gem the bigger stat is upper case and the smaller is lower case, like 'H&c'. A '+' means the pricier, higher-stat version of an enchant. On WoW Forever, mage familiar scrolls show the Intellect they give, like '+2' in blue, in your bags, on your action bars and in their tooltip. Arrows and bullets show the damage per second they add, like '+1.5' in green, in the top corner. Bag badges work with the default Blizzard bags and Baganator. Other bag addons may not show them.",
        },
        itemIconPreview = "Preview only",
        enchantSlotIcons = {
            label = "Slot icon on enchants",
            desc  = "Puts an icon in the top right corner of an enchant for the slot it goes on: ring, helm, shoulders, chest, legs, boots or weapon. Handy when two enchants share a stat. Works with the default Blizzard bags, Baganator and Auctionator's Selling tab.",
        },
        enchantBadgesAH = {
            label = "Also tag the Auction House",
            desc  = "Shows the same stat tag next to item names in the Auction House browse list.",
        },
        bonusRoll = {
            label    = "Auto-dismiss Bonus Roll",
            desc     = "Automatically passes on the Bonus Roll popup that appears at the end of content, except in the situations selected below.",
            note     = "This is a per-character setting.",
            noteMoved = "Lucky's Loot Wishlist is installed and runs this instead. Manage it there, in Alerts.",
            warning  = "Every popup this passes is a bonus roll you never make, so anything that boss might have given you is missed for that kill.",
        },
        bonusRollKeepInMythicPlus = {
            label = "Keep in Mythic+",
            desc  = "Show the Bonus Roll popup after Mythic+ runs.",
        },
        bonusRollMythicPlusMinLevel = {
            label = "Minimum key level",
            desc  = "Only keep the popup on keys at or above this level. Keys below this level are always dismissed.",
        },
        bonusRollKeepInRaids = {
            label = "Keep in Raids",
            desc  = "Show the Bonus Roll popup after raid bosses.",
        },
        bonusRollRaidDifficulties = {
            label     = "Difficulties",
            desc      = "Limit which raid difficulties keep the popup.",
            optLFR    = "Raid Finder",
            optNormal = "Normal",
            optHeroic = "Heroic",
            optMythic = "Mythic",
        },
        bonusRollKeepInDelve = {
            label = "Keep in Delves",
            desc  = "Show the Bonus Roll popup after delve completions.",
        },
        bonusRollKeepInDungeon = {
            label = "Keep in Dungeons",
            desc  = "Show the Bonus Roll popup after Normal, Heroic, and Mythic-0 dungeon runs.",
        },
        bonusRollKeepInHunts = {
            label = "Keep in Hunts",
            desc  = "Show the Bonus Roll popup after completing hunts.",
        },
        foreverGraphics = {
            notice = "Engine settings WoW Forever has but its Graphics menu leaves out. Blizzard's own Graphics sliders rewrite several of them, so your choices here go back on at every login. Higher values cost frame rate.",
            restore = {
                label = "Restore Previous Values",
                desc  = "Puts every setting on this page back to what it was before you first changed it here, and stops reapplying them at login.",
            },
            sections = {
                distance = "View Distance & Fog",
                grass    = "Grass",
                lighting = "Lighting & Shadows",
                water    = "Water",
                image    = "Weather & Image",
            },
            levels = {
                off      = "Off",
                low      = "Low",
                medium   = "Medium",
                high     = "High",
                ultra    = "Ultra",
                standard = "Standard (1024)",
                sharp    = "High (2048)",
                custom   = "Custom (%s)",
                hdrNone     = "None (1.0)",
                hdrSubtle   = "Subtle (1.2)",
                hdrMedium   = "Medium (1.5)",
                hdrBlizzard = "Blizzard (2.0)",
            },
            cvars = {
                farclip = {
                    label = "Far View Distance",
                    desc  = "How far away terrain, buildings and trees are drawn, in yards. Blizzard's View Distance slider stops well short of the top of this one. Costs frame rate in big open zones.",
                },
                horizonStart = {
                    label = "Fog Start Distance",
                    desc  = "Where the distance haze begins. Pushing it out keeps far hills clear and colourful instead of fading into grey.",
                },
                horizonClip = {
                    label = "Horizon Distance",
                    desc  = "How far the low-detail skyline of distant mountains is drawn. Keep it at or above Far View Distance so the horizon does not pop in as you travel.",
                },
                disableHorizonStart = {
                    label = "Remove the Fog Wall",
                    desc  = "Turns off the band of solid fog at the edge of your view distance, a setting new to WoW Forever. Distant land stays visible instead of disappearing into a flat wall of fog.",
                },
                groundEffectDensity = {
                    label = "Grass Density",
                    desc  = "How thickly grass and small plants grow. Blizzard's Ground Clutter slider stops at 48; going higher gives lush, carpet-like fields. Heavy on the graphics card in grassy zones.",
                },
                groundEffectDist = {
                    label = "Grass Draw Distance",
                    desc  = "How far from you grass is drawn, in yards. Raising it removes the ring of grass that visibly follows you across bare ground.",
                },
                groundEffectFade = {
                    label = "Grass Fade Distance",
                    desc  = "How far out grass starts fading away, in yards. Set it close to Grass Draw Distance for a soft edge instead of grass popping in and out as you move.",
                },
                sunShafts = {
                    label = "God Rays",
                    desc  = "Beams of sunlight streaming through trees, clouds and doorways.",
                },
                volumeFogLevel = {
                    label = "Volumetric Fog Quality",
                    desc  = "Detail of the fog hanging in the air, which catches torchlight and god rays. Higher settings are smoother, with fewer blocky edges around lights.",
                },
                shadowTextureSize = {
                    label = "Shadow Resolution",
                    desc  = "Sharpness of the shadows the sun casts. High gives crisp shadow edges on characters, trees and buildings instead of blurry, jagged ones.",
                },
                shadowNumCascades = {
                    label = "Shadow Cascades",
                    desc  = "How many layers of shadow are drawn at increasing distances from the camera. More layers keep shadows sharp further away; 4 puts shadows on distant hills and forests.",
                },
                shadowBlendCascades = {
                    label = "Blend Shadow Cascades",
                    desc  = "Fades from one shadow layer to the next instead of switching sharply, hiding the line on the ground where shadows suddenly turn blurry.",
                },
                shadowSoft = {
                    label = "Soft Shadows",
                    desc  = "Softens shadow edges so they blur naturally the further they fall from whatever casts them.",
                },
                waterDetail = {
                    label = "Water Surface Detail",
                    desc  = "Shape and detail of the waves on lakes and seas. Ultra has been reported to crash the game in crowded cities; drop to High if that happens.",
                },
                reflectionMode = {
                    label = "Water Reflections",
                    desc  = "How much of the world water mirrors. Higher settings reflect buildings, trees and characters as well as the sky and land.",
                },
                refraction = {
                    label = "Water Refraction",
                    desc  = "Light bending through water and heat haze, so whatever lies under the surface or behind a fire ripples as it should.",
                },
                rippleDetail = {
                    label = "Water Ripples",
                    desc  = "Detail of the ripples left by rain, swimming and wading through water.",
                },
                weatherDensity = {
                    label = "Weather Density",
                    desc  = "How heavy rain, snow and sandstorms look. Off removes weather particles entirely.",
                },
                ResampleAlwaysSharpen = {
                    label = "Always Sharpen",
                    desc  = "Runs the sharpening pass even at 100% render scale, where the game normally skips it. The strength comes from the Sharpness slider in Blizzard's Graphics settings.",
                },
                ffxGlow = {
                    label = "Full-Screen Glow",
                    desc  = "The soft glow laid over the whole picture. Turn it off for a crisper, less hazy image.",
                },
                HDRFactor = {
                    label = "HDR Brightness Boost",
                    desc  = "How far HDR pushes bright areas above normal brightness. Blizzard's default of 2.0 doubles it without real tone mapping, so sunlit roads and water can look blown out like glass. 1.0 keeps the richer colour and contrast without the extra glare; 1.2 is a gentle middle ground.",
                },
                HDROutput = {
                    label = "HDR Output",
                    desc  = "Sends a high dynamic range picture to an HDR monitor, for brighter highlights and richer colour. Needs HDR turned on in Windows, and may only take effect after restarting the game.",
                },
            },
        },
    },
})
