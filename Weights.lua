local _, ns = ...

-- Classic Era / Forever stat weights per class and spec.
-- Keys match Blizzard's C_Item.GetItemStats / GetItemStats stat keys.
ns.SPEC_WEIGHTS = {
    WARRIOR = {
        { id = "dps",  name = "DPS (Arms/Fury)", stats = { ITEM_MOD_STRENGTH_SHORT=2.0, ITEM_MOD_AGILITY_SHORT=1.4, ITEM_MOD_ATTACK_POWER_SHORT=1.0, ITEM_MOD_CRIT_RATING_SHORT=22, ITEM_MOD_HIT_RATING_SHORT=26, ITEM_MOD_STAMINA_SHORT=0.5, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=6.0, RESISTANCE0_NAME=0.04 } },
        { id = "tank", name = "Protection (Tank)", stats = { ITEM_MOD_STAMINA_SHORT=2.2, ITEM_MOD_STRENGTH_SHORT=1.2, ITEM_MOD_AGILITY_SHORT=1.4, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=1.8, ITEM_MOD_DODGE_RATING_SHORT=18, ITEM_MOD_PARRY_RATING_SHORT=18, ITEM_MOD_HIT_RATING_SHORT=14, ITEM_MOD_BLOCK_VALUE_SHORT=0.6, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=3.0, RESISTANCE0_NAME=0.20 } },
    },
    PALADIN = {
        { id = "ret",  name = "Retribution (DPS)", stats = { ITEM_MOD_STRENGTH_SHORT=2.0, ITEM_MOD_AGILITY_SHORT=1.2, ITEM_MOD_ATTACK_POWER_SHORT=1.0, ITEM_MOD_CRIT_RATING_SHORT=20, ITEM_MOD_HIT_RATING_SHORT=22, ITEM_MOD_INTELLECT_SHORT=0.4, ITEM_MOD_STAMINA_SHORT=0.6, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=6.0 } },
        { id = "holy", name = "Holy (Healer)", stats = { ITEM_MOD_SPELL_HEALING_DONE_SHORT=1.4, ITEM_MOD_SPELL_POWER_SHORT=1.2, ITEM_MOD_INTELLECT_SHORT=1.6, ITEM_MOD_MANA_REGENERATION_SHORT=3.2, ITEM_MOD_CRIT_SPELL_RATING_SHORT=14, ITEM_MOD_STAMINA_SHORT=0.5, ITEM_MOD_SPIRIT_SHORT=0.4 } },
        { id = "prot", name = "Protection (Tank)", stats = { ITEM_MOD_STAMINA_SHORT=2.2, ITEM_MOD_INTELLECT_SHORT=0.9, ITEM_MOD_SPELL_POWER_SHORT=0.9, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=1.6, ITEM_MOD_DODGE_RATING_SHORT=15, ITEM_MOD_BLOCK_VALUE_SHORT=0.7, ITEM_MOD_STRENGTH_SHORT=1.0, RESISTANCE0_NAME=0.18 } },
    },
    HUNTER = {
        { id = "dps", name = "Hunter (DPS)", stats = { ITEM_MOD_AGILITY_SHORT=2.5, ITEM_MOD_RANGED_ATTACK_POWER_SHORT=1.0, ITEM_MOD_ATTACK_POWER_SHORT=0.7, ITEM_MOD_CRIT_RATING_SHORT=24, ITEM_MOD_HIT_RATING_SHORT=24, ITEM_MOD_INTELLECT_SHORT=0.6, ITEM_MOD_STAMINA_SHORT=0.5, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=5.0 } },
    },
    ROGUE = {
        { id = "dps", name = "Rogue (DPS)", stats = { ITEM_MOD_AGILITY_SHORT=2.2, ITEM_MOD_STRENGTH_SHORT=1.1, ITEM_MOD_ATTACK_POWER_SHORT=1.0, ITEM_MOD_CRIT_RATING_SHORT=20, ITEM_MOD_HIT_RATING_SHORT=24, ITEM_MOD_STAMINA_SHORT=0.4, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=5.5 } },
    },
    PRIEST = {
        { id = "shadow", name = "Shadow (DPS)", stats = { ITEM_MOD_SPELL_POWER_SHORT=1.6, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=1.6, ITEM_MOD_INTELLECT_SHORT=1.0, ITEM_MOD_STAMINA_SHORT=0.8, ITEM_MOD_SPIRIT_SHORT=0.7, ITEM_MOD_CRIT_SPELL_RATING_SHORT=14, ITEM_MOD_HIT_SPELL_RATING_SHORT=16 } },
        { id = "holy",   name = "Holy / Disc (Healer)", stats = { ITEM_MOD_SPELL_HEALING_DONE_SHORT=1.5, ITEM_MOD_SPELL_POWER_SHORT=1.1, ITEM_MOD_SPIRIT_SHORT=1.6, ITEM_MOD_INTELLECT_SHORT=1.4, ITEM_MOD_MANA_REGENERATION_SHORT=3.0, ITEM_MOD_STAMINA_SHORT=0.5 } },
    },
    SHAMAN = {
        { id = "enh",  name = "Enhancement (Melee)", stats = { ITEM_MOD_STRENGTH_SHORT=2.0, ITEM_MOD_AGILITY_SHORT=1.6, ITEM_MOD_ATTACK_POWER_SHORT=1.0, ITEM_MOD_CRIT_RATING_SHORT=18, ITEM_MOD_HIT_RATING_SHORT=22, ITEM_MOD_INTELLECT_SHORT=0.7, ITEM_MOD_STAMINA_SHORT=0.6, ITEM_MOD_DAMAGE_PER_SECOND_SHORT=5.5 } },
        { id = "ele",  name = "Elemental (Caster)", stats = { ITEM_MOD_SPELL_POWER_SHORT=1.6, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=1.6, ITEM_MOD_INTELLECT_SHORT=1.3, ITEM_MOD_CRIT_SPELL_RATING_SHORT=16, ITEM_MOD_HIT_SPELL_RATING_SHORT=18, ITEM_MOD_STAMINA_SHORT=0.6, ITEM_MOD_MANA_REGENERATION_SHORT=1.5 } },
        { id = "rest", name = "Restoration (Healer)", stats = { ITEM_MOD_SPELL_HEALING_DONE_SHORT=1.5, ITEM_MOD_SPELL_POWER_SHORT=1.1, ITEM_MOD_MANA_REGENERATION_SHORT=3.4, ITEM_MOD_INTELLECT_SHORT=1.4, ITEM_MOD_SPIRIT_SHORT=0.9, ITEM_MOD_STAMINA_SHORT=0.5 } },
    },
    MAGE = {
        { id = "dps", name = "Mage (Caster DPS)", stats = { ITEM_MOD_SPELL_POWER_SHORT=1.7, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=1.7, ITEM_MOD_INTELLECT_SHORT=1.2, ITEM_MOD_CRIT_SPELL_RATING_SHORT=16, ITEM_MOD_HIT_SPELL_RATING_SHORT=18, ITEM_MOD_STAMINA_SHORT=0.6, ITEM_MOD_SPIRIT_SHORT=0.5 } },
    },
    WARLOCK = {
        { id = "dps", name = "Warlock (Caster DPS)", stats = { ITEM_MOD_SPELL_POWER_SHORT=1.7, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=1.7, ITEM_MOD_STAMINA_SHORT=1.1, ITEM_MOD_INTELLECT_SHORT=1.0, ITEM_MOD_CRIT_SPELL_RATING_SHORT=15, ITEM_MOD_HIT_SPELL_RATING_SHORT=18, ITEM_MOD_SPIRIT_SHORT=0.4 } },
    },
    DRUID = {
        { id = "feral", name = "Feral (Cat/Bear)", stats = { ITEM_MOD_AGILITY_SHORT=2.1, ITEM_MOD_STRENGTH_SHORT=2.0, ITEM_MOD_STAMINA_SHORT=1.3, ITEM_MOD_ATTACK_POWER_SHORT=1.0, ITEM_MOD_CRIT_RATING_SHORT=20, ITEM_MOD_HIT_RATING_SHORT=22, RESISTANCE0_NAME=0.10 } },
        { id = "bal",   name = "Balance (Caster)", stats = { ITEM_MOD_SPELL_POWER_SHORT=1.6, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=1.6, ITEM_MOD_INTELLECT_SHORT=1.3, ITEM_MOD_CRIT_SPELL_RATING_SHORT=16, ITEM_MOD_STAMINA_SHORT=0.6, ITEM_MOD_SPIRIT_SHORT=0.6 } },
        { id = "rest",  name = "Restoration (Healer)", stats = { ITEM_MOD_SPELL_HEALING_DONE_SHORT=1.5, ITEM_MOD_SPELL_POWER_SHORT=1.1, ITEM_MOD_SPIRIT_SHORT=1.5, ITEM_MOD_INTELLECT_SHORT=1.3, ITEM_MOD_MANA_REGENERATION_SHORT=3.0, ITEM_MOD_STAMINA_SHORT=0.5 } },
    },
}

-- Equip location -> inventory slot IDs to compare against (two slots for rings/trinkets/dual-wield).
ns.EQUIP_LOC_SLOTS = {
    INVTYPE_HEAD           = { 1 },
    INVTYPE_NECK           = { 2 },
    INVTYPE_SHOULDER       = { 3 },
    INVTYPE_BODY           = { 4 },
    INVTYPE_CHEST          = { 5 },
    INVTYPE_ROBE           = { 5 },
    INVTYPE_WAIST          = { 6 },
    INVTYPE_LEGS           = { 7 },
    INVTYPE_FEET           = { 8 },
    INVTYPE_WRIST          = { 9 },
    INVTYPE_HAND           = { 10 },
    INVTYPE_FINGER         = { 11, 12 },
    INVTYPE_TRINKET        = { 13, 14 },
    INVTYPE_CLOAK          = { 15 },
    INVTYPE_WEAPON         = { 16, 17 },
    INVTYPE_2HWEAPON       = { 16 },
    INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPONOFFHAND  = { 17 },
    INVTYPE_HOLDABLE       = { 17 },
    INVTYPE_SHIELD         = { 17 },
    INVTYPE_RANGED         = { 18 },
    INVTYPE_RANGEDRIGHT    = { 18 },
    INVTYPE_THROWN         = { 18 },
    INVTYPE_RELIC          = { 18 },
}

-- Maximum armor subclass a class can wear (1=Cloth, 2=Leather, 3=Mail, 4=Plate).
ns.MAX_ARMOR_CLASS = {
    PRIEST  = 1,
    MAGE    = 1,
    WARLOCK = 1,
    ROGUE   = 2,
    DRUID   = 2,
    HUNTER  = 3, -- Mail at 40
    SHAMAN  = 3, -- Mail at 40
    WARRIOR = 4, -- Plate at 40
    PALADIN = 4, -- Plate at 40
}

ns.USABLE_WEAPONS = {
    WARRIOR = { [0]=true,[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[10]=true,[13]=true,[15]=true,[16]=true,[18]=true },
    PALADIN = { [0]=true,[1]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true },
    HUNTER  = { [0]=true,[1]=true,[2]=true,[3]=true,[6]=true,[7]=true,[8]=true,[10]=true,[13]=true,[15]=true,[16]=true,[18]=true },
    ROGUE   = { [2]=true,[3]=true,[4]=true,[7]=true,[13]=true,[15]=true,[16]=true,[18]=true },
    PRIEST  = { [4]=true,[10]=true,[15]=true,[19]=true },
    SHAMAN  = { [0]=true,[1]=true,[4]=true,[5]=true,[10]=true,[13]=true,[15]=true },
    MAGE    = { [7]=true,[10]=true,[15]=true,[19]=true },
    WARLOCK = { [7]=true,[10]=true,[15]=true,[19]=true },
    DRUID   = { [4]=true,[5]=true,[6]=true,[10]=true,[13]=true,[15]=true },
}

ns.CAN_USE_SHIELD = {
    WARRIOR = true,
    PALADIN = true,
    SHAMAN  = true,
}
