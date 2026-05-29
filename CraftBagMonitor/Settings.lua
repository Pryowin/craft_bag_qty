CraftBagMonitor = CraftBagMonitor or {}

local CBM = CraftBagMonitor

local DEFAULT_THRESHOLD = 100

local function CreateDefaultCategorySettings()
    local defaults = {}
    for _, categoryId in ipairs(CBM.CATEGORY_ORDER) do
        defaults[categoryId] = {
            enabled = true,
            threshold = DEFAULT_THRESHOLD,
        }
    end
    return defaults
end

function CBM.GetDefaultSettings()
    return {
        categories = CreateDefaultCategorySettings(),
    }
end

function CBM.InitializeSavedVariables()
    CraftBagMonitor_SavedVariables = CraftBagMonitor_SavedVariables or {}
    local defaults = CBM.GetDefaultSettings()

    if not CraftBagMonitor_SavedVariables.categories then
        CraftBagMonitor_SavedVariables.categories = ZO_DeepTableCopy(defaults.categories)
    else
        for categoryId, defaultCategory in pairs(defaults.categories) do
            CraftBagMonitor_SavedVariables.categories[categoryId] =
                CraftBagMonitor_SavedVariables.categories[categoryId] or ZO_DeepTableCopy(defaultCategory)
            local category = CraftBagMonitor_SavedVariables.categories[categoryId]
            if category.enabled == nil then
                category.enabled = defaultCategory.enabled
            end
            if category.threshold == nil then
                category.threshold = defaultCategory.threshold
            end
        end
    end

    CBM.settings = CraftBagMonitor_SavedVariables
end

function CBM.IsCategoryEnabled(categoryId)
    local category = CBM.settings.categories[categoryId]
    return category and category.enabled
end

function CBM.GetCategoryThreshold(categoryId)
    local category = CBM.settings.categories[categoryId]
    if category and category.threshold then
        return category.threshold
    end
    return DEFAULT_THRESHOLD
end

function CBM.BuildSettingsPanel()
    local panelName = "CraftBagMonitorSettings"
    local panelData = {
        type = "panel",
        name = "Craft Bag Monitor",
        displayName = "Craft Bag Monitor",
        author = "craft_bag_monitor",
        version = "1.0.0",
        registerForRefresh = true,
        registerForDefaults = true,
    }

    local options = {
        {
            type = "description",
            text = "Set per-category thresholds for craft bag materials. Settings are saved per account.",
        },
        {
            type = "divider",
        },
    }

    for _, categoryId in ipairs(CBM.CATEGORY_ORDER) do
        local label = CBM.GetCategoryLabel(categoryId)

        options[#options + 1] = {
            type = "header",
            name = label,
        }

        options[#options + 1] = {
            type = "checkbox",
            name = "Monitor " .. label,
            get = function()
                return CBM.settings.categories[categoryId].enabled
            end,
            set = function(value)
                CBM.settings.categories[categoryId].enabled = value
            end,
            width = "full",
            default = true,
        }

        options[#options + 1] = {
            type = "slider",
            name = "Warning threshold",
            tooltip = "Report materials in this category when quantity is below this value.",
            min = 0,
            max = 10000,
            step = 10,
            get = function()
                return CBM.settings.categories[categoryId].threshold
            end,
            set = function(value)
                CBM.settings.categories[categoryId].threshold = value
            end,
            width = "full",
            default = DEFAULT_THRESHOLD,
            disabled = function()
                return not CBM.settings.categories[categoryId].enabled
            end,
        }
    end

    options[#options + 1] = {
        type = "divider",
    }

    options[#options + 1] = {
        type = "description",
        text = "Use |cFFFFFF/craftqty|r in chat to list all materials below their thresholds.",
    }

    LibAddonMenu2:RegisterAddonPanel(panelName, panelData)
    LibAddonMenu2:RegisterOptionControls(panelName, options)
end
