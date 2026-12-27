local _, ns = ...

local pcall = pcall
local ipairs = ipairs

local Settings = Settings

local Options = {}
ns.Options = Options

local settingsCategory = nil

local function GetRGParentCategory()
    local parentName = "RG's Simple Suite"
    if _G.RGSimpleSuiteOptionsCategory then
        return _G.RGSimpleSuiteOptionsCategory
    end
    if Settings and Settings.GetCategory then
        local ok, existing = pcall(Settings.GetCategory, parentName)
        if ok and existing then
            _G.RGSimpleSuiteOptionsCategory = existing
            return existing
        end
    end
    if Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, parent = pcall(Settings.RegisterVerticalLayoutCategory, parentName)
        if ok and parent then
            Settings.RegisterAddOnCategory(parent)
            _G.RGSimpleSuiteOptionsCategory = parent
            return parent
        end
    end
    return nil
end

local function AddCheckbox(cat, var, name, tip, def, getter, setter)
    if not Settings or not Settings.RegisterProxySetting then return end
    local fn = Settings.CreateCheckbox or Settings.CreateCheckBox
    if not fn then return end
    local s = Settings.RegisterProxySetting(cat, var, Settings.VarType.Boolean, name, def, getter, setter)
    if s then fn(cat, s, tip) end
end

local function AddDropdown(cat, var, name, tip, def, getOptions, getter, setter)
    if not Settings or not Settings.RegisterProxySetting then return end
    local fn = Settings.CreateDropdown or Settings.CreateDropDown
    if not fn then return end
    local s = Settings.RegisterProxySetting(cat, var, Settings.VarType.String, name, def, getter, setter)
    if s then fn(cat, s, getOptions, tip) end
end

function Options.Open()
    if settingsCategory and Settings and Settings.OpenToCategory and settingsCategory.GetID then
        pcall(Settings.OpenToCategory, settingsCategory:GetID())
    end
end

function Options.Init()
    if settingsCategory or not Settings or not Settings.RegisterVerticalLayoutCategory then return end
    local rgParent = GetRGParentCategory()
    local cat = (rgParent and Settings.RegisterVerticalLayoutSubcategory)
        and Settings.RegisterVerticalLayoutSubcategory(rgParent, "Simple Gear Compare")
        or Settings.RegisterVerticalLayoutCategory("RG's Simple Gear Compare")
    if not cat then return end
    settingsCategory = cat

    AddCheckbox(cat, "RGC_ENABLED", "Enable RG's Simple Gear Compare", "Show gear upgrade comparisons in tooltips, bags, and quest rewards.", ns.DEFAULTS.enabled,
        function() return ns.db.enabled end,
        function(v)
            ns.db.enabled = not not v
            if ns.Badges then ns.Badges.UpdateBagArrows(); ns.Badges.UpdateQuestRewards() end
        end)

    AddDropdown(cat, "RGC_SPEC", "Spec Stat Weights", "Choose Auto-detect (from talent points) or pick a specific spec profile for your class.", ns.DEFAULTS.specOverride,
        function()
            local c = Settings.CreateControlTextContainer()
            c:Add("auto", "Auto-detect from talents")
            local classFile = ns.GetPlayerClass()
            local specs = ns.SPEC_WEIGHTS and ns.SPEC_WEIGHTS[classFile] or {}
            for _, sp in ipairs(specs) do
                c:Add(sp.id, sp.name)
            end
            return c:GetData()
        end,
        function() return ns.db.specOverride end,
        function(v)
            ns.db.specOverride = v or "auto"
            if ns.Badges then ns.Badges.UpdateBagArrows(); ns.Badges.UpdateQuestRewards() end
        end)

    AddCheckbox(cat, "RGC_DOWNGRADES", "Show Downgrades in Tooltips", "Display a red downgrade line on weaker items.", ns.DEFAULTS.showDowngrades,
        function() return ns.db.showDowngrades end,
        function(v) ns.db.showDowngrades = not not v end)

    AddCheckbox(cat, "RGC_BAG_ARROWS", "Show Bag Upgrade Arrows", "Show a green ▲ on gear upgrades inside your bags.", ns.DEFAULTS.showBagArrows,
        function() return ns.db.showBagArrows end,
        function(v)
            ns.db.showBagArrows = not not v
            if ns.Badges then ns.Badges.UpdateBagArrows() end
        end)

    AddCheckbox(cat, "RGC_QUEST_BADGES", "Highlight Quest Rewards", "Mark the best upgrade quest reward — or the highest vendor sell price when no reward is an upgrade.", ns.DEFAULTS.showQuestBadges,
        function() return ns.db.showQuestBadges end,
        function(v)
            ns.db.showQuestBadges = not not v
            if ns.Badges then ns.Badges.UpdateQuestRewards() end
        end)

    if not rgParent then
        Settings.RegisterAddOnCategory(cat)
    end
end
