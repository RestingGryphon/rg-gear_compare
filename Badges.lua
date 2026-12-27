local _, ns = ...

local pcall = pcall
local string_format = string.format
local hooksecurefunc = hooksecurefunc

local CreateFrame = CreateFrame
local C_Container = C_Container
local GetNumQuestChoices = GetNumQuestChoices
local GetQuestItemLink = GetQuestItemLink
local GetQuestItemInfo = GetQuestItemInfo

local Badges = {}
ns.Badges = Badges

local questBadges = {}
local bagBadges = {}
local evFrame = nil

local function GetOrCreateBadge(pool, key, parent, text, r, g, b, anchorPoint)
    local fs = pool[key]
    if not fs then
        fs = parent:CreateFontString(nil, "OVERLAY")
        fs:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
        pool[key] = fs
    end
    fs:SetParent(parent)
    fs:ClearAllPoints()
    fs:SetPoint(anchorPoint or "TOPRIGHT", parent, anchorPoint or "TOPRIGHT", -2, -2)
    fs:SetTextColor(r, g, b, 1)
    fs:SetText(text)
    fs:Show()
    return fs
end

local function HidePool(pool)
    for _, fs in pairs(pool) do
        fs:Hide()
    end
end

function Badges.UpdateQuestRewards()
    HidePool(questBadges)
    if not ns.db or not ns.db.enabled or not ns.db.showQuestBadges then
        return
    end
    if not GetNumQuestChoices or not GetQuestItemLink then
        return
    end
    local okN, numChoices = pcall(GetNumQuestChoices)
    if not okN then return end
    numChoices = ns.SafeNumber(numChoices) or 0
    if numChoices <= 0 then return end

    local bestUpgradeIdx, bestUpgradeDelta = nil, 0
    local bestSellIdx, bestSellPrice = nil, 0
    local upgrades = {}

    for i = 1, numChoices do
        local okL, link = pcall(GetQuestItemLink, "choice", i)
        link = okL and ns.SafeString(link) or nil
        if link then
            local cmp = ns.CompareToEquipped(link)
            if cmp and cmp.isUpgrade then
                upgrades[i] = cmp
                if cmp.delta > bestUpgradeDelta then
                    bestUpgradeDelta = cmp.delta
                    bestUpgradeIdx = i
                end
            end
            local price = ns.GetItemVendorPrice(link)
            if price > bestSellPrice then
                bestSellPrice = price
                bestSellIdx = i
            end
        end
    end

    for i = 1, numChoices do
        local btn = _G["QuestInfoRewardsFrameQuestInfoItem" .. i] or _G["QuestRewardItem" .. i]
        if btn and btn:IsShown() then
            if bestUpgradeIdx then
                if i == bestUpgradeIdx then
                    local cmp = upgrades[i]
                    GetOrCreateBadge(questBadges, i, btn, string_format("UP +%.0f%%", cmp.pct), 0.25, 0.98, 0.48, "TOPRIGHT")
                elseif upgrades[i] then
                    GetOrCreateBadge(questBadges, i, btn, "UP", 0.35, 0.92, 0.50, "TOPRIGHT")
                end
            elseif i == bestSellIdx and bestSellPrice > 0 then
                GetOrCreateBadge(questBadges, i, btn, "$ " .. ns.FormatMoney(bestSellPrice), 1.0, 0.85, 0.15, "TOPRIGHT")
            end
        end
    end
end

function Badges.UpdateBagArrows()
    HidePool(bagBadges)
    if not ns.db or not ns.db.enabled or not ns.db.showBagArrows then
        return
    end
    if not C_Container or not C_Container.GetContainerNumSlots or not C_Container.GetContainerItemLink then
        return
    end

    -- Support combined backpack (12.x ContainerFrameCombinedBags) and classic individual bags.
    local combined = _G.ContainerFrameCombinedBags
    if combined and combined:IsShown() and combined.Items then
        for _, itemBtn in pairs(combined.Items) do
            if itemBtn and itemBtn.IsShown and itemBtn:IsShown() and itemBtn.GetBagID and itemBtn.GetID then
                local bag = ns.SafeNumber(itemBtn:GetBagID())
                local slot = ns.SafeNumber(itemBtn:GetID())
                if bag and slot then
                    local okL, link = pcall(C_Container.GetContainerItemLink, bag, slot)
                    link = okL and ns.SafeString(link) or nil
                    if link then
                        local cmp = ns.CompareToEquipped(link)
                        if cmp and cmp.isUpgrade then
                            GetOrCreateBadge(bagBadges, bag .. ":" .. slot, itemBtn, "UP", 0.25, 0.98, 0.48, "TOPRIGHT")
                        end
                    end
                end
            end
        end
        return
    end

    for bag = 0, 4 do
        local okN, slots = pcall(C_Container.GetContainerNumSlots, bag)
        slots = okN and (ns.SafeNumber(slots) or 0) or 0
        for slot = 1, slots do
            local btn = _G["ContainerFrame" .. (bag + 1) .. "Item" .. (slots - slot + 1)]
            if btn and btn:IsShown() then
                local okL, link = pcall(C_Container.GetContainerItemLink, bag, slot)
                link = okL and ns.SafeString(link) or nil
                if link then
                    local cmp = ns.CompareToEquipped(link)
                    if cmp and cmp.isUpgrade then
                        GetOrCreateBadge(bagBadges, bag .. ":" .. slot, btn, "UP", 0.25, 0.98, 0.48, "TOPRIGHT")
                    end
                end
            end
        end
    end
end

function Badges.Init()
    if evFrame then return end
    evFrame = CreateFrame("Frame")
    evFrame:RegisterEvent("QUEST_COMPLETE")
    evFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    evFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    evFrame:SetScript("OnEvent", function(_, event)
        if event == "QUEST_COMPLETE" then
            Badges.UpdateQuestRewards()
        else
            Badges.UpdateBagArrows()
        end
    end)

    if type(_G.QuestInfo_Display) == "function" then
        hooksecurefunc("QuestInfo_Display", function()
            Badges.UpdateQuestRewards()
        end)
    end
    local combined = _G.ContainerFrameCombinedBags
    if combined and combined.HookScript then
        combined:HookScript("OnShow", function()
            Badges.UpdateBagArrows()
        end)
    end
end
