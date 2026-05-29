CraftBagMonitor = CraftBagMonitor or {}

local CBM = CraftBagMonitor
local ADDON_NAME = "CraftBagMonitor"

local CHAT_PREFIX = "|c3399FF[Craft Bag Monitor]|r"

local function PrintMessage(message)
    d(string.format("%s %s", CHAT_PREFIX, message))
end

function CBM.ScanCraftBag()
    local lowItems = {}
    local bagCache = SHARED_INVENTORY:GetBagCache(BAG_VIRTUAL)

    if not bagCache then
        return lowItems
    end

    for _, slotData in pairs(bagCache) do
        if slotData and slotData.stackCount and slotData.stackCount > 0 then
            local bagId = slotData.bagId or BAG_VIRTUAL
            local slotIndex = slotData.slotIndex
            local categoryId = CBM.GetCategoryForItem(bagId, slotIndex)

            if categoryId and CBM.IsCategoryEnabled(categoryId) then
                local threshold = CBM.GetCategoryThreshold(categoryId)
                if slotData.stackCount < threshold then
                    lowItems[#lowItems + 1] = {
                        name = GetItemName(bagId, slotIndex),
                        quantity = slotData.stackCount,
                        threshold = threshold,
                        categoryId = categoryId,
                    }
                end
            end
        end
    end

    table.sort(lowItems, function(a, b)
        local labelA = CBM.GetCategoryLabel(a.categoryId)
        local labelB = CBM.GetCategoryLabel(b.categoryId)
        if labelA ~= labelB then
            return labelA < labelB
        end
        return a.name < b.name
    end)

    return lowItems
end

function CBM.ReportLowMaterials()
    local lowItems = CBM.ScanCraftBag()

    if #lowItems == 0 then
        PrintMessage("All monitored materials are at or above their thresholds.")
        return
    end

    PrintMessage(string.format("Found |cFF6666%d|r material(s) below threshold:", #lowItems))

    local lastCategoryId = nil
    for _, item in ipairs(lowItems) do
        if item.categoryId ~= lastCategoryId then
            lastCategoryId = item.categoryId
            PrintMessage(string.format("|cCCCCCC%s:|r", CBM.GetCategoryLabel(item.categoryId)))
        end
        PrintMessage(string.format("  |cFFFFFF%s|r: |cFF6666%d|r (threshold: %d)",
            item.name, item.quantity, item.threshold))
    end
end

local function OnAddOnLoaded(event, addonName)
    if addonName ~= ADDON_NAME then
        return
    end

    EVENT_MANAGER:UnregisterForEvent(ADDON_NAME, EVENT_ADD_ON_LOADED)

    CBM.InitializeSavedVariables()
    CBM.BuildSettingsPanel()

    SLASH_COMMANDS["/craftqty"] = function()
        CBM.ReportLowMaterials()
    end

    PrintMessage("Loaded. Use |cFFFFFF/craftqty|r to check material quantities.")
end

EVENT_MANAGER:RegisterForEvent(ADDON_NAME, EVENT_ADD_ON_LOADED, OnAddOnLoaded)
