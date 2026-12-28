# Bags

One window for your bags and one for your bank, in place of the game's own.
For **World of Warcraft 1.12.1** with [ClassicAPI](https://github.com/brues-code/ClassicAPI).

- **One inventory and one bank window.** The bank opens at a banker; both open by themselves at a merchant, the mailbox and the auction house.
- **Search, Sort and a bag bar.** Search dims what does not match. Sort fills your bags (right-click: from the other end). The bag bar puts bags in and takes them out.
- **Hide a bag:** shift-click it in the bag bar, an ammo bag for example, and its slots go away; shift-click it again and they are back. A hidden bag is dark in the bar, and Sort and the slot count leave it out. This is kept for each character.
- **Slots used** in the header, with each bag's count in its tooltip. The **Keys** button shows your key ring.
- **Quest items** have a yellow border, and a **!** when they start a quest you do not have.
- **Quality borders, new-item glow** and **weapon poison badges** with the time or charges left.
- **Enchants, oils and stones:** while one waits for you to pick an item, the items it fits light up gold and the rest go grey. If something in your bags fits, they open by themselves and close again when you are done.
- **Your other characters:** read their bags, bank and money with the arrow by the title; item tooltips tell what they carry. Your own bank can be opened anywhere.
- **Minimap button**, the tied sack: **click** for your bags, **right-click** for the settings, **drag** to move it. Its tooltip counts your free slots and shows your money.
- **Settings** (`/bags`, or AddOn Options > Bags): columns for the bags and the bank windows (6 to 24: tall and narrow, or wide), the size of both, how solid the windows and the slots are, and switches for the quality borders and the new-item glow.

## Install

[Download Bags](https://github.com/Fostercare5988/Bags/releases/latest/download/Bags.zip) and extract it into `Interface/AddOns/`, so the folder is `Interface/AddOns/Bags/`. There is nothing to set; open your bags as usual.

## What it calls

ClassicAPI: `C_Container.GetContainerItemInfo`, `GetContainerNumSlots`, `SetItemSearch`, `SortBags`, `SortBankBags`, `Get`/`SetSortBagsRightToLeft` and `SetBagSlotFlag`, `GetContainerItemQuestInfo`, `C_QuestLog.IsOnQuest`, `QUEST_ACCEPTED` and `QUEST_REMOVED`, `GetInventoryItemID`, `BAG_UPDATE_DELAYED` and `INVENTORY_SEARCH_UPDATE`, `IsPlayerInWorld`, `C_NewItems`, `C_Item.GetItemTempEnchantInfo`, `GetEnchantInfo` and `GetItemInfo`, `C_Spell.GetSpellTexture` and `TargetSpellIsEnchanting`, `C_Item.DoesItemMatchTargetEnchantingSpell`, `ENCHANT_SPELL_SELECTED` and `UPDATE_SPELL_TARGET_ITEM_CONTEXT`, the Cooldown frame, animation groups, the `OnTooltipSetItem` script with `GameTooltip:GetItem`, the menu dropdown, `C_Timer.After` with a callback made once (`C_FunctionContainers.CreateCallback`).

Nothing runs per frame: an open window redraws only the bags that changed, and with both closed a change only writes that bag to your character's record.
