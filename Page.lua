-- The Bags page in ClassicAPI's Settings window (AddOn Options, or /bags):
-- columns, size, the item marks (1.1.0, the user's choice 2026-11-29) and the minimap button (1.2.0).
local _, B = ...

local category
SettingsRegistrar:AddRegistrant(function()
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("Bags")
    local function Setting(key, label, changed)
        local setting = Settings.RegisterAddOnSetting(category, "Bags_" .. key, key, BagsDB, type(B.DEFAULTS[key]),
            label, B.DEFAULTS[key])
        setting:SetValueChangedCallback(changed)
        return setting
    end
    local function Slider(key, label, low, high, step, tip, changed)
        local options = Settings.CreateSliderOptions(low, high, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
        Settings.CreateSlider(category, Setting(key, label, changed), options, tip)
    end
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Windows"))
    -- From 12: the header's buttons and the count need that width.
    Slider("columns", "Bag columns", 12, 24, 1, "How many slots across the bags window.", B.Restyle)
    Slider("bankColumns", "Bank columns", 12, 24, 1, "How many slots across the bank window.", B.Restyle)
    Slider("scale", "Size", 0.7, 1.3, 0.05, "The size of both windows; each keeps its top left where it is.", B.Rescale)
    layout:AddInitializer(CreateSettingsButtonInitializer("Your bags", "Open", function() B.inventory:Toggle() end,
        "Opens or closes your bags, to see the change.", true))
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Items"))
    Settings.CreateCheckbox(category, Setting("quality", "Quality borders", B.Restyle),
        "A border in the item's quality colour: green, blue, purple or orange.")
    Settings.CreateCheckbox(category, Setting("glow", "New-item glow", B.Restyle),
        "Items you just got glow until you point at them or close your bags.")
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Minimap"))
    Settings.CreateCheckbox(category, Setting("minimap", "Minimap button", function() B.MinimapButton() end),
        "A button on the minimap: click it for your bags; right-click it for this page. Its tooltip counts the free slots.")
    Settings.RegisterAddOnCategory(category)
end)

function B.OpenPage()
    if category then Settings.OpenToCategory(category:GetID()) end
end

SLASH_BAGS1 = "/bags"
SlashCmdList.BAGS = B.OpenPage
