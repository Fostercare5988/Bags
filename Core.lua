-- Bags: one window for the bags and one for the bank, in place of the stock ones.
-- Core: the saved table, the stock bag functions taken over, the bank taken over,
-- and the windows that open by themselves. Doc headings: ClassicAPI's docs/api.
local _, B = ...
BagsDB = BagsDB or {} -- restored first: LoadSavedVariablesFirst
-- The page's rows (1.1.0, the user's choice 2026-11-29), at the look 1.0 had.
B.DEFAULTS = { columns = 12, bankColumns = 12, scale = 1, quality = true, glow = true,
    minimap = true, minimapAngle = 313, -- 1.2.0: the minimap button and the angle it was dragged to
    alpha = 0.8, bankAlpha = 1, slotAlpha = 1 } -- 1.4.0: how solid the windows and the slots are
-- Clear every saved key nothing owns (KNOWN_PATTERNS KP-64), and fill the defaults:
-- the windows are made below, before the Settings window registers the page.
for key in pairs(BagsDB) do
    if B.DEFAULTS[key] == nil and key ~= "bagBar" and key ~= "keys" and key ~= "hidden" then BagsDB[key] = nil end
end
for key, value in pairs(B.DEFAULTS) do
    if type(BagsDB[key]) ~= type(value) then BagsDB[key] = value end
end
BagsDB.bagBar = type(BagsDB.bagBar) == "table" and BagsDB.bagBar or { inventory = false, bank = true }
BagsDB.hidden = type(BagsDB.hidden) == "table" and BagsDB.hidden or {} -- bag -> its item ID (BagBar.lua, B.Hidden)

-- The first places: bags right, bank left.
B.inventory = B.NewWindow("inventory", "BagsInventory", { 0, 1, 2, 3, 4, -2 }, 1078, 495)
B.bank = B.NewWindow("bank", "BagsBank", { -1, 5, 6, 7, 8, 9, 10 }, 192, 898)
local inventory, bank = B.inventory, B.bank
B.windows = { inventory, bank }
B.Opacity()

-- The game's bag keys and buttons open our window for bags 0-4; every other
-- bag keeps the stock function; the key button shows or hides the keys in ours.
local stock = { ToggleBag = ToggleBag, OpenBag = OpenBag, CloseBag = CloseBag }
local function Ours(id) return type(id) == "number" and id >= 0 and id <= 4 end
function ToggleBackpack() inventory:Toggle() end
function OpenBackpack() inventory:Open(true) end -- a merchant or the mailbox: by itself
function CloseBackpack() inventory:Close(true) end
function OpenAllBags(forceOpen) if forceOpen then inventory:Open() else inventory:Toggle() end end
function CloseAllBags() inventory:Hide() end
function ToggleBag(id) if Ours(id) then inventory:Toggle() else return stock.ToggleBag(id) end end
function OpenBag(id) if Ours(id) then inventory:Open(true) else return stock.OpenBag(id) end end
-- The stock key button and key: closed bags open with the keys shown.
function ToggleKeyRing() BagsDB.keys = not (inventory:IsShown() and BagsDB.keys); inventory:Open() end
function CloseBag(id) if Ours(id) then inventory:Close(true) else return stock.CloseBag(id) end end

-- The stock bank frame shows itself on BANKFRAME_OPENED (BankFrame.lua:125): ours does instead.
BankFrame:UnregisterEvent("BANKFRAME_OPENED")

-- An enchant, oil or stone that fits an item in the bags opens them, as the modern
-- client's bags do (ItemButtonUtil.OpenAndFilterBags), and its end shuts them
-- again, unless you or a merchant opened them since (Window:Open clears the mark).
-- ### ENCHANT_SPELL_SELECTED / UPDATE_SPELL_TARGET_ITEM_CONTEXT events.
local where = {}
local function Fits()
    for bag = 0, 4 do
        where.bagID = bag
        for slot = 1, B.Hidden(inventory, bag) and 0 or C_Container.GetContainerNumSlots(bag) do
            where.slotIndex = slot
            if C_Item.DoesItemMatchTargetEnchantingSpell(where) then return true end
        end
    end
end
local function Enchant(event)
    local waiting = C_Spell.TargetSpellIsEnchanting() -- the spell may be gone by the event
    if event == "ENCHANT_SPELL_SELECTED" then
        if waiting and not inventory:IsShown() and Fits() then inventory:Open(true); inventory.forEnchant = true end
    elseif not waiting and inventory.forEnchant then
        inventory:Close(true)
    end
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "BANKFRAME_OPENED", "BANKFRAME_CLOSED",
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "MAIL_CLOSED",
    "ENCHANT_SPELL_SELECTED", "UPDATE_SPELL_TARGET_ITEM_CONTEXT" }) do
    events:RegisterEvent(e)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        C_Container.SetItemSearch("") -- a search stays over /reload (### C_Container.SetItemSearch)
    elseif event == "PLAYER_ENTERING_WORLD" then
        inventory:Prepare() -- the first one only, under the loading screen
        events:UnregisterEvent("PLAYER_ENTERING_WORLD")
    elseif event == "BANKFRAME_OPENED" then
        B.atBank = true
        bank:Open(true, B.Store.Me()) -- its draw writes the bank to the record
        inventory:Open(true)
    elseif event == "BANKFRAME_CLOSED" then
        B.atBank = nil
        bank:Hide()
        inventory:Close(true)
    elseif event == "ENCHANT_SPELL_SELECTED" or event == "UPDATE_SPELL_TARGET_ITEM_CONTEXT" then
        Enchant(event)
    elseif event == "AUCTION_HOUSE_SHOW" then
        inventory:Open(true)
    else
        inventory:Close(true) -- the auction house or the mailbox closed
    end
end)
