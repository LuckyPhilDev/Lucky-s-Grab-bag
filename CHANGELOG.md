## [Unreleased]

### Fixed
- **Buying at vendors** Closing the vendor window now cancels anything still being bought and any open "buy all" question. Before, they could carry on at the next vendor you opened and buy whatever sat in the same place there.
- **Decor Buy All** Clicking again while an order is still going out no longer buys the same pieces twice.
- **Bulk Buy** Picking another item while a purchase question is open now drops the question, instead of buying that amount of the new item. Large orders are split to what the vendor sells at once, so the vendor does not refuse them.
- **Vendor filter** Changing the vendor's filter while an order is going out, or while a purchase question is open, stops the order. It used to carry on with whatever took the item's place in the list.
- **Mass Delete** Only the exact stack you picked can be deleted. If it was gone, an identical stack could go in its place.
- **Closing the bank** Closing and reopening the Warband Bank quickly no longer leaves the old deposit running beside the new one, and an item you pick up yourself during a deposit is not put in the bank.
- **Vendor shopping list** Items sold in bundles are now bought in the full amount, where a list asking for 12 of something sold in fives used to buy 3. Large orders go out one at a time so the vendor doesn't refuse them as busy.
- **Auto Repair** Uses your own gold when the guild bank or your withdrawal limit can't cover the bill, and no longer says it repaired when nobody could pay.
- **Profession quest shopping** If the Auction House price moves after it was shown, the next click asks for the new price instead of buying.
- **Combat logging** Logging started for you in a raid or key now stops when you leave even if you reloaded the interface inside.
- **Other game languages** Enchant, gem and missive badges, the Use Items bar and the lumber deposit now recognise their items in every game language, not only English.
- **Kick macro** Works in every game language, not only English, and creating it in combat now tells you why it can't instead of raising a blocked action error.
- **Use Items bar** No longer causes a blocked action error after reloading the interface in combat.
- **Mass Delete** An item you were already holding, such as one picked up from your character window, can no longer be destroyed in place of the one on the list.
- **Mass Delete** After a bag sort, only the stack you picked is deleted. Before, a full stack of the same item could go in its place.
- **Warband Bank deposits** Moving or sorting items while a deposit is running no longer risks depositing whatever landed in the same bag slot. When a stack only partly fits, the rest goes in an empty slot instead of staying on your cursor.
- **Mail Send All** Cancelling and starting again no longer stops the new run early or sends twice, and nothing is attached after the mailbox closes.
- **Cooking buttons and Mass Disenchant** Both now step aside when a fight starts and come back after it, so closing the window in combat no longer causes a blocked action error.
- **Omnium Folio runes** Switching specialization no longer risks saving the old specialization's runes over the new one's.
- **Blueprint names** A name typed after importing the blueprint is now kept.
- **Delve buttons** Waiting for the flare gun toy to recharge in a delve no longer builds up background work that all runs at once when it is ready.
- **Raid performance** Mass disenchant and the rotation glow no longer react to other players' casts and specialization changes.
- **Power Infusion picker** Hovering a player now shows their specialization.
- **Blizzard's old functions** No longer relies on game functions Blizzard has retired, so the ready check button, treatise reminders and alt-click spells work for players who have the old-addon fallbacks switched off, and will keep working when Blizzard removes them.
- **Dragging in combat** Trying to drag the use items or delve buttons during combat now does nothing instead of raising a blocked action error.

## [1.44.2] - 2026-12-04

### Improved
- **Friends Overlay settings** The Social settings are split into Who's Listed, Layout, Text and Line Details sections, so each option is quicker to find. Out of Game Friends and Only This Version of WoW sit under Battle.net Friends and switch off with it, and Text Colour is a swatch of the current colour.

## [1.44.1] - 2026-12-03

### Improved
- **Guild Members** The Friends Overlay can list your online guild members after your friends, without repeating anyone already listed. (Thanks for the suggestion Tuulani)
- **Only This Version of WoW** The Friends Overlay can hide Battle.net friends on another version of WoW or in another game, so Retail friends drop off while you play WoW Forever. (Thanks for the suggestion Tuulani)
- **Hide Opposite Faction** The Friends Overlay can hide friends playing a character of the other faction. (Thanks for the suggestion Tuulani)
- **Grow Direction** The Friends Overlay can grow up instead of down, so the first line stays where you placed it and new friends stack above. (Thanks for the suggestion Tuulani)
- **Reverse Order** Flips the Friends Overlay list end to end. (Thanks for the suggestion Tuulani)
- **Highlight New Arrivals** A friend's line on the Friends Overlay lights up for 10 seconds when they come online, adjustable from 0 to 30. (Thanks for the suggestion Tuulani)

### Fixed
- The Friends Overlay no longer errors when its chosen SharedMedia font has been removed or renamed by the addon that provided it, and shows Friz Quadrata instead.
- A newly picked Friends Overlay font no longer looks like it failed: the overlay says it is loading the font and switches as soon as it is ready.
- The top line of the Friends Overlay no longer stays faded after the overlay showed its drag placeholder. (Thanks for the report Tuulani)

## [1.44.0] - 2026-12-02

### Added
- **Ammo Damage Badges** On WoW Forever, arrows and bullets in your bags show the damage per second they add, like '+1.5' on Rough Arrows and '+3.5' on Sharp Arrows, in the top corner so the stack count stays clear. Part of the Stat Text setting.

### Improved
- **Patch 12.1.7** Updated for the new game patch, so the addon loads without being flagged out of date.
