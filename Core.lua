local ADDON_NAME, ns = ...

local pcall = pcall
local pairs = pairs
local ipairs = ipairs
local type = type
local tostring = tostring
local math_floor = math.floor
local string_format = string.format
local string_lower = string.lower

local CreateFrame = CreateFrame
local UnitClass = UnitClass
local UnitLevel = UnitLevel
local GetInventoryItemLink = GetInventoryItemLink
local C_Item = C_Item
local GetItemInfo = GetItemInfo
local GetItemInfoInstant = GetItemInfoInstant
local GetItemStats = GetItemStats
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local issecretvalue = issecretvalue

ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "0.1.1"
ns.PRINT_PREFIX = "|cff4ce67a[RG's Simple Gear Compare]|r "

ns.DEFAULTS = {
    enabled = true,
    specOverride = "auto",
    showDowngrades = true,
    showBagArrows = true,
    showQuestBadges = true,
}

function ns.IsSecret(value)
    return value ~= nil and issecretvalue and issecretvalue(value) or false
end

function ns.SafeString(v)
    if v == nil or ns.IsSecret(v) or type(v) ~= "string" then return nil end
    return v
end

function ns.SafeNumber(v)
    if v == nil or ns.IsSecret(v) or type(v) ~= "number" then return nil end
    return v
end

function ns.Print(msg)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage(ns.PRINT_PREFIX .. tostring(msg))
    end
end

function ns.FormatMoney(copper)
    copper = ns.SafeNumber(copper)
    if not copper or copper <= 0 then return "0c" end
    local g = math_floor(copper / 10000)
    local s = math_floor((copper % 10000) / 100)
    local c = math_floor(copper % 100)
    if g > 0 then
        return string_format("%dg %ds", g, s)
    elseif s > 0 then
        return string_format("%ds %dc", s, c)
    end
    return string_format("%dc", c)
end

function ns.GetPlayerClass()
    if UnitClass then
        local ok, cn, cf = pcall(UnitClass, "player")
        if ok then
            return ns.SafeString(cf) or "WARRIOR", ns.SafeString(cn) or "Warrior"
        end
    end
    return "WARRIOR", "Warrior"
end

function ns.GetPlayerLevel()
    if UnitLevel then
        local ok, l = pcall(UnitLevel, "player")
        if ok then return ns.SafeNumber(l) or 1 end
    end
    return 1
end

function ns.GetActiveSpec()
    local classFile = ns.GetPlayerClass()
    local specs = ns.SPEC_WEIGHTS and ns.SPEC_WEIGHTS[classFile]
    if not specs or #specs == 0 then
        return { id = "default", name = "Default", stats = { ITEM_MOD_STAMINA_SHORT = 1.0 } }
    end
    local override = ns.db and ns.db.specOverride or "auto"
    if override ~= "auto" then
        for i = 1, #specs do
            if specs[i].id == override then
                return specs[i]
            end
        end
    end
    -- Auto-pick based on highest talent tab when Classic GetTalentTabInfo is available.
    if #specs > 1 and GetTalentTabInfo then
        local bestTab, bestPts = 1, 0
        for tab = 1, 3 do
            local ok, _, _, pts = pcall(GetTalentTabInfo, tab)
            if ok then
                local n = ns.SafeNumber(pts) or 0
                if n > bestPts then
                    bestPts = n
                    bestTab = tab
                end
            end
        end
        if bestPts > 0 and specs[bestTab] then
            return specs[bestTab]
        end
    end
    return specs[1]
end

function ns.CanUseArmor(classID, subClassID)
    classID = ns.SafeNumber(classID)
    subClassID = ns.SafeNumber(subClassID)
    local classFile = ns.GetPlayerClass()

    -- Weapon usability check (prevents recommending Wands to Hunters, etc.)
    if classID == 2 then
        if subClassID == 20 then
            return false -- Never score Fishing Poles as combat upgrades
        end
        local allowed = ns.USABLE_WEAPONS and ns.USABLE_WEAPONS[classFile]
        if allowed and subClassID ~= nil then
            return allowed[subClassID] == true
        end
        return true
    end

    if classID ~= 4 then
        return true -- Rings, necks, trinkets, etc.
    end
    if not subClassID or subClassID <= 1 then
        return true -- Misc / Cloth
    end
    if subClassID == 6 then
        return ns.CAN_USE_SHIELD and ns.CAN_USE_SHIELD[classFile] == true
    end
    if subClassID >= 7 then
        return true -- Relics (Librams/Idols/Totems)
    end
    local maxArmor = ns.MAX_ARMOR_CLASS[classFile] or 4
    local lvl = ns.GetPlayerLevel()
    if lvl < 40 and maxArmor >= 3 then
        maxArmor = maxArmor - 1 -- Hunter/Shaman Mail and Warrior/Paladin Plate unlock at 40
    end
    return subClassID <= maxArmor
end

function ns.GetItemVendorPrice(itemLink)
    itemLink = ns.SafeString(itemLink)
    if not itemLink then return 0 end
    local infoFn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not infoFn then return 0 end
    local ok, _, _, _, _, _, _, _, _, _, _, sellPrice = pcall(infoFn, itemLink)
    if ok then
        return ns.SafeNumber(sellPrice) or 0
    end
    return 0
end

function ns.GetItemEquipMeta(itemLink)
    itemLink = ns.SafeString(itemLink)
    if not itemLink then return nil, nil, nil end
    local instantFn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not instantFn then return nil, nil, nil end
    local ok, _, _, _, equipLoc, _, classID, subClassID = pcall(instantFn, itemLink)
    if not ok then return nil, nil, nil end
    return ns.SafeString(equipLoc), ns.SafeNumber(classID), ns.SafeNumber(subClassID)
end

function ns.ScoreItem(itemLink)
    itemLink = ns.SafeString(itemLink)
    if not itemLink then return nil end
    local equipLoc, classID, subClassID = ns.GetItemEquipMeta(itemLink)
    if not equipLoc or not ns.EQUIP_LOC_SLOTS[equipLoc] then
        return nil
    end
    if not ns.CanUseArmor(classID, subClassID) then
        return nil
    end

    local statsFn = (C_Item and C_Item.GetItemStats) or GetItemStats
    if not statsFn then return nil end
    local ok, stats = pcall(statsFn, itemLink)
    if not ok or type(stats) ~= "table" or ns.IsSecret(stats) then
        return nil
    end

    local spec = ns.GetActiveSpec()
    local weights = spec.stats or {}
    local score = 0
    for statKey, val in pairs(stats) do
        local num = ns.SafeNumber(val)
        local w = weights[statKey]
        if num and w then
            score = score + (num * w)
        end
    end
    return score, equipLoc
end

function ns.CompareToEquipped(itemLink)
    local newScore, equipLoc = ns.ScoreItem(itemLink)
    if newScore == nil or not equipLoc then
        return nil
    end
    local slots = ns.EQUIP_LOC_SLOTS[equipLoc]
    if not slots or #slots == 0 then
        return nil
    end

    -- Compare against the weakest equipped item among valid slots (handles rings/trinkets/DW).
    local worstScore = nil
    local worstLink = nil
    for i = 1, #slots do
        local slotID = slots[i]
        local eqLink = nil
        if GetInventoryItemLink then
            local ok, l = pcall(GetInventoryItemLink, "player", slotID)
            if ok then eqLink = ns.SafeString(l) end
        end
        if not eqLink then
            -- Empty slot! Any usable item is an upgrade.
            worstScore = 0
            worstLink = nil
            break
        end
        local eqScore = ns.ScoreItem(eqLink) or 0
        if worstScore == nil or eqScore < worstScore then
            worstScore = eqScore
            worstLink = eqLink
        end
    end

    worstScore = worstScore or 0
    local delta = newScore - worstScore
    local pct = 0
    if worstScore > 0 then
        pct = (delta / worstScore) * 100
    elseif newScore > 0 then
        pct = 100
    end

    return {
        newScore = newScore,
        equippedScore = worstScore,
        equippedLink = worstLink,
        delta = delta,
        pct = pct,
        isUpgrade = delta > 0.05,
        isDowngrade = delta < -0.05,
        specName = ns.GetActiveSpec().name,
    }
end

function ns.InitDB()
    if type(RGGearCompareDB) ~= "table" then
        RGGearCompareDB = {}
    end
    for k, v in pairs(ns.DEFAULTS) do
        if RGGearCompareDB[k] == nil then
            RGGearCompareDB[k] = v
        end
    end
    ns.db = RGGearCompareDB
end

SLASH_RGGEARCOMPARE1 = "/rgc"
SLASH_RGGEARCOMPARE2 = "/gearcompare"
SlashCmdList["RGGEARCOMPARE"] = function()
    if ns.Options and ns.Options.Open then
        ns.Options.Open()
    end
end

local evFrame = CreateFrame("Frame")
evFrame:RegisterEvent("ADDON_LOADED")
evFrame:RegisterEvent("PLAYER_LOGIN")
evFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if ns.SafeString(arg1) == ADDON_NAME then
            ns.InitDB()
        end
    elseif event == "PLAYER_LOGIN" then
        if not ns.db then ns.InitDB() end
        if ns.Tooltips and ns.Tooltips.Init then ns.Tooltips.Init() end
        if ns.Badges and ns.Badges.Init then ns.Badges.Init() end
        if ns.Options and ns.Options.Init then ns.Options.Init() end
    end
end)
