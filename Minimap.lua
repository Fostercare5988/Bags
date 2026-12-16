-- Bags: the minimap button (1.2.0). Click: your bags open or close; right-click:
-- the page; drag: round the minimap, the angle saved. The tooltip counts the free
-- slots and your money. AutoLazy's tray takes it in like any other minimap button.
local _, B = ...
local db = BagsDB
local RADIUS = 80 -- UNVERIFIED with a square minimap (Tweaks): there the tray holds it

local button = CreateFrame("Button", "Bags_Minimap", Minimap)

local function Place()
    local angle = math.rad(db.minimapAngle)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", RADIUS * math.cos(angle), RADIUS * math.sin(angle))
end

-- While dragged only: the angle from the minimap's centre to the pointer.
local function Drag()
    local x, y = GetCursorPosition()
    local scale, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
    db.minimapAngle = math.floor(math.deg(math.atan2(y / scale - cy, x / scale - cx)) + 0.5)
    Place()
end

-- The free slots of the bags any item fits (### C_Container.CalculateTotalNumberOfFreeBagSlots:
-- the backpack and the bags of family 0), read when the tooltip opens.
local function Tip()
    local free, total = 0, 0
    for bag = 0, 4 do
        local n, family = C_Container.GetContainerNumFreeSlots(bag)
        if family == 0 then free, total = free + n, total + C_Container.GetContainerNumSlots(bag) end
    end
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText("Bags")
    GameTooltip:AddLine(free .. " of " .. total .. " slots free", 1, 0.62, 0.22)
    GameTooltip:AddLine(GetCoinTextureString(GetMoney()), 1, 1, 1)
    GameTooltip:AddLine("Click: your bags. Right-click: settings. Drag: move.", 1, 1, 1)
    GameTooltip:Show()
end

button:SetSize(32, 32)
button:SetFrameStrata("MEDIUM")
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")
local icon = button:CreateTexture(nil, "BACKGROUND")
icon:SetSize(20, 20)
icon:SetPoint("CENTER", button, "CENTER", 0, 1)
icon:SetTexture("Interface\\AddOns\\Bags\\media\\Bags-Icon") -- a sack, its neck tied
local border = button:CreateTexture(nil, "OVERLAY")
border:SetSize(54, 54)
border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
-- The button by GetMouseButtonClicked: ClassicAPI's chained OnClick may call the
-- handler with no arguments (seen in play, 2026-11-23).
button:SetScript("OnClick", function()
    GameTooltip:Hide()
    if GetMouseButtonClicked() == "RightButton" then B.OpenPage() else B.inventory:Toggle() end
end)
button:SetScript("OnEnter", Tip)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)
button:SetScript("OnDragStart", function(self) GameTooltip:Hide(); self:SetScript("OnUpdate", Drag) end)
button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
Place()

-- The page's switch.
function B.MinimapButton() button:SetShown(db.minimap) end
B.MinimapButton()
