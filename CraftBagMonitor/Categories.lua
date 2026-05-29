CraftBagMonitor = CraftBagMonitor or {}

local CBM = CraftBagMonitor

CBM.CATEGORY_IDS = {
    CLOTH = "cloth",
    LEATHER = "leather",
    BLACKSMITH = "blacksmith",
    JEWELRY_METAL = "jewelry_metal",
    WOOD = "wood",
    RUNES = "runes",
    ALCHEMY = "alchemy",
    PROVISIONING = "provisioning",
    TRAIT = "trait",
    NIRNHONED = "nirnhoned",
    JEWELRY_TRAIT_OTHER = "jewelry_trait_other",
    STYLE_STANDARD = "style_standard",
    STYLE_OTHER = "style_other",
}

CBM.CATEGORY_ORDER = {
    CBM.CATEGORY_IDS.CLOTH,
    CBM.CATEGORY_IDS.LEATHER,
    CBM.CATEGORY_IDS.BLACKSMITH,
    CBM.CATEGORY_IDS.JEWELRY_METAL,
    CBM.CATEGORY_IDS.WOOD,
    CBM.CATEGORY_IDS.RUNES,
    CBM.CATEGORY_IDS.ALCHEMY,
    CBM.CATEGORY_IDS.PROVISIONING,
    CBM.CATEGORY_IDS.TRAIT,
    CBM.CATEGORY_IDS.NIRNHONED,
    CBM.CATEGORY_IDS.JEWELRY_TRAIT_OTHER,
    CBM.CATEGORY_IDS.STYLE_STANDARD,
    CBM.CATEGORY_IDS.STYLE_OTHER,
}

CBM.CATEGORY_LABELS = {
    [CBM.CATEGORY_IDS.CLOTH] = "Cloth",
    [CBM.CATEGORY_IDS.LEATHER] = "Leather",
    [CBM.CATEGORY_IDS.BLACKSMITH] = "Blacksmith Metals",
    [CBM.CATEGORY_IDS.JEWELRY_METAL] = "Jewelry Metals",
    [CBM.CATEGORY_IDS.WOOD] = "Wood",
    [CBM.CATEGORY_IDS.RUNES] = "Runes",
    [CBM.CATEGORY_IDS.ALCHEMY] = "Alchemy Mats",
    [CBM.CATEGORY_IDS.PROVISIONING] = "Provisioning Mats",
    [CBM.CATEGORY_IDS.TRAIT] = "Trait Materials",
    [CBM.CATEGORY_IDS.NIRNHONED] = "Nirnhoned",
    [CBM.CATEGORY_IDS.JEWELRY_TRAIT_OTHER] = "Jewelry Traits (non-basic)",
    [CBM.CATEGORY_IDS.STYLE_STANDARD] = "Style Mats (Standard)",
    [CBM.CATEGORY_IDS.STYLE_OTHER] = "Style Mats (Other)",
}

-- Base-game racial style materials (Breton through Khajiit).
CBM.STANDARD_STYLE_IDS = {
    [ITEMSTYLE_RACIAL_BRETON] = true,
    [ITEMSTYLE_RACIAL_REDGUARD] = true,
    [ITEMSTYLE_RACIAL_ORC] = true,
    [ITEMSTYLE_RACIAL_DARK_ELF] = true,
    [ITEMSTYLE_RACIAL_NORD] = true,
    [ITEMSTYLE_RACIAL_ARGONIAN] = true,
    [ITEMSTYLE_RACIAL_HIGH_ELF] = true,
    [ITEMSTYLE_RACIAL_WOOD_ELF] = true,
    [ITEMSTYLE_RACIAL_KHAJIIT] = true,
}

-- Basic jewelry trait materials: Health, Stamina, Magicka.
CBM.BASIC_JEWELRY_TRAIT_TYPES = {
    [ITEM_TRAIT_TYPE_JEWELRY_HEALTHY] = true,
    [ITEM_TRAIT_TYPE_JEWELRY_ROBUST] = true,
    [ITEM_TRAIT_TYPE_JEWELRY_ARCANe] = true,
}

CBM.JEWELRY_TRAIT_MIN = ITEM_TRAIT_TYPE_JEWELRY_HEALTHY
CBM.JEWELRY_TRAIT_MAX = ITEM_TRAIT_TYPE_JEWELRY_TRIUNE

local NIRNHONED_TRAIT_TYPES = {
    [ITEM_TRAIT_TYPE_WEAPON_NIRNHONED] = true,
    [ITEM_TRAIT_TYPE_ARMOR_NIRNHONED] = true,
}

local function IsTraitMaterial(itemType)
    return itemType == ITEMTYPE_ARMOR_TRAIT
        or itemType == ITEMTYPE_WEAPON_TRAIT
        or itemType == ITEMTYPE_JEWELRY_RAW_TRAIT
        or itemType == ITEMTYPE_JEWELRY_TRAIT
end

local function ClassifyTraitMaterial(traitType)
    if NIRNHONED_TRAIT_TYPES[traitType] then
        return CBM.CATEGORY_IDS.NIRNHONED
    end

    if traitType >= CBM.JEWELRY_TRAIT_MIN and traitType <= CBM.JEWELRY_TRAIT_MAX then
        if CBM.BASIC_JEWELRY_TRAIT_TYPES[traitType] then
            return CBM.CATEGORY_IDS.TRAIT
        end
        return CBM.CATEGORY_IDS.JEWELRY_TRAIT_OTHER
    end

    return CBM.CATEGORY_IDS.TRAIT
end

function CBM.GetCategoryForItem(bagId, slotIndex)
    local itemLink = GetItemLink(bagId, slotIndex)
    if itemLink == "" then
        return nil
    end

    local itemType, specializedItemType = GetItemType(bagId, slotIndex)

    if itemType == ITEMTYPE_CLOTHIER_RAW_MATERIAL or itemType == ITEMTYPE_CLOTHIER_REFINED_MATERIAL then
        if specializedItemType == SPECIALIZED_ITEMTYPE_CLOTHIER_LEATHER then
            return CBM.CATEGORY_IDS.LEATHER
        end
        local materialType = GetItemLinkMaterialType(itemLink)
        if materialType == MATERIAL_LEATHER then
            return CBM.CATEGORY_IDS.LEATHER
        end
        return CBM.CATEGORY_IDS.CLOTH
    end

    if itemType == ITEMTYPE_BLACKSMITHING_RAW_MATERIAL
        or itemType == ITEMTYPE_BLACKSMITHING_REFINED_MATERIAL then
        return CBM.CATEGORY_IDS.BLACKSMITH
    end

    if itemType == ITEMTYPE_JEWELRYCRAFTING_RAW_MATERIAL
        or itemType == ITEMTYPE_JEWELRYCRAFTING_REFINED_MATERIAL
        or itemType == ITEMTYPE_JEWELRYCRAFTING_RAW_BOOSTER then
        return CBM.CATEGORY_IDS.JEWELRY_METAL
    end

    if itemType == ITEMTYPE_WOODWORKING_RAW_MATERIAL
        or itemType == ITEMTYPE_WOODWORKING_REFINED_MATERIAL then
        return CBM.CATEGORY_IDS.WOOD
    end

    if itemType == ITEMTYPE_ENCHANTING_RUNE_POTENCY
        or itemType == ITEMTYPE_ENCHANTING_RUNE_ESSENCE
        or itemType == ITEMTYPE_ENCHANTING_RUNE_ASPECT then
        return CBM.CATEGORY_IDS.RUNES
    end

    if itemType == ITEMTYPE_REAGENT
        or itemType == ITEMTYPE_POTION_BASE
        or itemType == ITEMTYPE_POISON_BASE then
        return CBM.CATEGORY_IDS.ALCHEMY
    end

    if itemType == ITEMTYPE_INGREDIENT then
        return CBM.CATEGORY_IDS.PROVISIONING
    end

    if IsTraitMaterial(itemType) then
        local traitType = GetItemTrait(bagId, slotIndex)
        if traitType == 0 then
            traitType = GetItemLinkTraitType(itemLink)
        end
        return ClassifyTraitMaterial(traitType)
    end

    if itemType == ITEMTYPE_STYLE_MATERIAL then
        local styleId = GetItemStyle(bagId, slotIndex)
        if styleId == 0 then
            styleId = GetItemLinkItemStyle(itemLink)
        end
        if CBM.STANDARD_STYLE_IDS[styleId] then
            return CBM.CATEGORY_IDS.STYLE_STANDARD
        end
        return CBM.CATEGORY_IDS.STYLE_OTHER
    end

    return nil
end

function CBM.GetCategoryLabel(categoryId)
    return CBM.CATEGORY_LABELS[categoryId] or categoryId
end
