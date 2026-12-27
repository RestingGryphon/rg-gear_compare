local _, ns = ...

local pcall = pcall
local string_format = string.format

local TooltipDataProcessor = TooltipDataProcessor
local Enum = Enum
local GameTooltip = GameTooltip
local ItemRefTooltip = ItemRefTooltip

local Tooltips = {}
ns.Tooltips = Tooltips

local function DecorateTooltip(tooltip)
    if not tooltip or not ns.db or not ns.db.enabled then return end
    if not tooltip.GetItem then return end
    local ok, _, link = pcall(tooltip.GetItem, tooltip)
    if not ok then return end
    link = ns.SafeString(link)
    if not link then return end

    local cmp = ns.CompareToEquipped(link)
    if not cmp then return end

    if cmp.isUpgrade then
        local vs = cmp.equippedLink and (" vs " .. cmp.equippedLink) or " (empty slot)"
        tooltip:AddLine(string_format(
            "|cff3ee67a▲ Upgrade (+%.1f%% / +%.1f)|r |cffaaaaaa[%s]|r",
            cmp.pct, cmp.delta, cmp.specName
        ))
        if not cmp.equippedLink then
            tooltip:AddLine("|cff888888  Replaces empty slot|r")
        end
        tooltip:Show()
    elseif cmp.isDowngrade and ns.db.showDowngrades then
        tooltip:AddLine(string_format(
            "|cffff6666▼ Downgrade (%.1f%% / %.1f)|r |cffaaaaaa[%s]|r",
            cmp.pct, cmp.delta, cmp.specName
        ))
        tooltip:Show()
    end
end

function Tooltips.Init()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
            DecorateTooltip(tooltip)
        end)
    else
        if GameTooltip and GameTooltip.HookScript then
            GameTooltip:HookScript("OnTooltipSetItem", DecorateTooltip)
        end
        if ItemRefTooltip and ItemRefTooltip.HookScript then
            ItemRefTooltip:HookScript("OnTooltipSetItem", DecorateTooltip)
        end
    end
end
