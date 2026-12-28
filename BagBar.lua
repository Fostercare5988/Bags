-- Bags: the bag icons of a window, behind its "Bags" button: put a bag in, take it
-- out, point at one to light up its slots, shift-click one to hide them. A red icon in
-- the bank's row is a bag slot you can buy.
local _, B = ...
local Store = B.Store
local EMPTY = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag"

local function Slot(icon) return ContainerIDToInventoryID(icon:GetID()) end
local function Live(icon) return icon.window:Live() end

-- The item ID of your bag in a slot: as you wear it, or as the record last saw your bank.
local function BagItem(w, bag)
    if w:Live() then return GetInventoryItemID("player", ContainerIDToInventoryID(bag)) end
    local link = Store.Link(w:Owner(), bag)
    return link and (C_Item.GetItemInfoInstant(link)) or nil
end

-- A bag of your own whose slots you hid (1.4.0, a player's wish). The mark is the bag's item
-- ID, so another bag in the same place shows its slots; other characters' bags always do.
function B.Hidden(w, bag)
    local id = BagsDB.hidden[bag]
    return id ~= nil and not w.owner and BagItem(w, bag) == id
end

local function OnEnter(icon)
    local w, bag = icon.window, icon:GetID()
    local holder = w.holders[bag]
    GameTooltip:SetOwner(icon, B.Side(icon))
    if icon.link then
        GameTooltip:SetHyperlink(icon.link)
    elseif not Live(icon) or not GameTooltip:SetInventoryItem("player", Slot(icon)) then
        GameTooltip:SetText(icon.buy and BANK_BAG_PURCHASE or EQUIP_CONTAINER)
    end
    if icon.buy then
        SetTooltipMoney(GameTooltip, GetBankSlotCost((GetNumBankSlots())))
        GameTooltip:AddLine("Click: buy it")
    elseif not w.owner and BagItem(w, bag) then
        GameTooltip:AddLine("Shift-click: " .. (B.Hidden(w, bag) and "show" or "hide") .. " its slots")
    end
    GameTooltip:Show()
    for slot = 1, holder.size do holder.buttons[slot]:LockHighlight() end
end
local function OnLeave(icon)
    GameTooltip:Hide()
    -- Every button: the bag may have been hidden or taken out since they were lit.
    for _, b in ipairs(icon.window.holders[icon:GetID()].buttons) do b:UnlockHighlight() end
end

local function Put(icon) if Live(icon) then PutItemInBag(Slot(icon)) end end
local function OnClick(icon)
    local w, bag = icon.window, icon:GetID()
    if IsShiftKeyDown() and not CursorHasItem() then
        if w.owner then return end
        BagsDB.hidden[bag] = not B.Hidden(w, bag) and BagItem(w, bag) or nil
        w:Refresh()
        OnEnter(icon) -- the tooltip tells what the next click does
    elseif icon.buy then
        BankFrame.nextSlotCost = GetBankSlotCost((GetNumBankSlots())) -- the stock dialog shows it
        StaticPopup_Show("CONFIRM_BUY_BANK_SLOT")
    else
        Put(icon)
    end
end
local function OnDrag(icon) if Live(icon) then PickupBagFromSlot(Slot(icon)) end end

local function Make(w)
    w.bar = CreateFrame("Frame", nil, w) -- placed by the window's layout
    w.bar:SetSize(1, 32)
    w.icons = {}
    for _, bag in ipairs(w.bags) do
        if bag > 0 then
            local name = w:GetName() .. "Bag" .. bag
            local icon = CreateFrame("Button", name, w.bar, "ItemButtonTemplate")
            icon:SetID(bag)
            icon:SetScale(0.8)
            icon:SetPoint("TOPLEFT", w.bar, "TOPLEFT", (#w.icons) * 42, 0)
            icon.window, icon.texture = w, _G[name .. "IconTexture"]
            icon:RegisterForDrag("LeftButton")
            icon:SetScript("OnClick", OnClick)
            icon:SetScript("OnReceiveDrag", Put)
            icon:SetScript("OnDragStart", OnDrag)
            icon:SetScript("OnEnter", OnEnter)
            icon:SetScript("OnLeave", OnLeave)
            w.icons[#w.icons + 1] = icon
        end
    end
end

-- Draw the bag icons of the shown character: live ones from your slots, stored ones from the
-- record. A hidden bag is dark, a slot to buy red.
function B.BagBar(w)
    local shown = BagsDB.bagBar[w.kind]
    if not w.bar then
        if not shown then return end
        Make(w)
    end
    w.bar:SetShown(shown)
    if not shown then return end
    local live, owner = w:Live(), w:Owner()
    local slots = w.kind == "bank" and live and GetNumBankSlots()
    for _, icon in ipairs(w.icons) do
        local bag, texture = icon:GetID(), nil
        icon.link = not live and Store.Link(owner, bag) or nil
        icon.buy = slots and bag - 4 > slots
        if icon.link then
            texture = select(10, C_Item.GetItemInfo(icon.link))
        elseif live then
            texture = GetInventoryItemTexture("player", Slot(icon))
        end
        local hidden = B.Hidden(w, bag)
        local grey = hidden and 0.4 or 1
        icon.texture:SetTexture(texture or EMPTY)
        icon.texture:SetDesaturated((hidden or live and IsInventoryItemLocked(Slot(icon))) and 1 or nil)
        if icon.buy then icon.texture:SetVertexColor(1, 0.1, 0.1) else icon.texture:SetVertexColor(grey, grey, grey) end
    end
end
