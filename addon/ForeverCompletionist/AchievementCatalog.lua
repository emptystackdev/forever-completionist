local _, KH = ...
-- Scope, counter, threshold (0 = the complete set), points, icon, custom condition.
-- Save keys use the counter and threshold, never display order or translated text.
KH.AchievementCatalog = {
    {"quest", "quests", 10, 5, "INV_Misc_Note_01"},
    {"quest", "quests", 100, 10, "INV_Gauntlets_06"},
    {"quest", "quests", 500, 15, "INV_Misc_Book_07"},
    {"quest", "quests", 1000, 25, "Achievement_Quests_Completed_08"},
    {"quest", "quests", 2000, 50, "INV_Helmet_03"},
    {"quest", "quests", 0, 50, "Achievement_Quests_Completed_07", true},

    {"quest", "best", 25, 10, "Spell_Holy_SearingLight"},
    {"quest", "best", 50, 25, "INV_Misc_PocketWatch_02"},

    {"quest", "streak", 3, 5, "INV_Letter_15", true},
    {"quest", "streak", 7, 15, "INV_Letter_09"},
    {"quest", "streak", 30, 25, "INV_Misc_Book_10"},

    {"world", "discoveries", 1, 5, "INV_Scroll_03", true},
    {"world", "discoveries", 3, 20, "INV_Misc_Key_07"},
    {"world", "discoveries", 0, 50, "INV_Misc_Gem_Diamond_01", true},

    {"world", "exploration", 25, 5, "INV_Misc_Map_01"},
    {"world", "exploration", 100, 10, "INV_Boots_05"},
    {"world", "exploration", 250, 15, "INV_Misc_Map02"},
    {"world", "exploration", 0, 50, "INV_Misc_Spyglass_03", true},

    {"world", "world", 1, 5, "INV_Banner_03", true},
    {"world", "world", 5, 10, "Achievement_Zone_Desolace"},
    {"world", "world", 10, 15, "INV_Boots_07"},

    {"world", "kalimdor", 0, 50, "Spell_Nature_Regeneration"},

    {"world", "eastern", 0, 50, "Spell_Arcane_TeleportStormWind"},

    {"world", "loremaster", 0, 50, "INV_Misc_Book_06"},

    {"world", "flights", 1, 5, "INV_Feather_02", true},
    {"world", "flights", 15, 10, "Ability_Hunter_EagleEye", true},
    {"world", "westFlights", 0, 20, "Ability_Mount_Wyvern_01"},
    {"world", "eastFlights", 0, 20, "Ability_Mount_Gryphon_01"},
    {"world", "flights", 0, 45, "Spell_Nature_FarSight", true},

    {"instance", "bosses", 1, 5, "INV_Misc_MonsterClaw_04", true},
    {"instance", "plaguelands", 0, 25, "Spell_Shadow_DeathCoil"},
    {"instance", "raidBoss", 1, 15, "INV_Misc_Head_Dragon_Red"},
    {"instance", "clears", 1, 10, "INV_Sword_04", true},
    {"instance", "clears", 5, 25, "INV_Misc_Key_08"},
    {"instance", "bosses", 25, 15, "INV_Misc_MonsterFang_01"},
    {"instance", "bosses", 100, 30, "INV_Misc_Bone_01"},

    {"instance", "dungeons", 1, 5, "INV_Torch_Lit", true},
    {"instance", "dungeons", 10, 15, "INV_Pick_02"},
    {"instance", "dungeons", 0, 50, "INV_Misc_Key_10", true},

    {"instance", "keys", 1, 5, "INV_Misc_Key_03", true},
    {"instance", "keys", 5, 15, "INV_Misc_Key_12"},
    {"instance", "keys", 0, 25, "INV_Misc_Key_14", true},

    {"instance", "onyxia", 1, 25, "INV_Misc_Head_Dragon_01"},

    {"instance", "brooch", 1, 25, "INV_Jewelry_Talisman_08"},

    {"instance", "raid", 0, 50, "INV_Helmet_74"},

    {"collection", "books", 5, 5, "INV_Misc_Book_01"},
    {"collection", "books", 10, 10, "INV_Misc_Book_02"},
    {"collection", "books", 20, 15, "INV_Misc_Book_04"},
    {"collection", "books", 0, 25, "INV_Misc_Book_09", true},

    {"collection", "recipes", 10, 5, "INV_Misc_Food_14"},
    {"collection", "recipes", 25, 10, "INV_Misc_Food_15"},
    {"collection", "recipes", 50, 15, "Spell_Fire_Fire"},
    {"collection", "recipes", 100, 25, "INV_Misc_Food_60"},
    {"collection", "recipes", 0, 50, "INV_Misc_Book_03", true},
    {"collection", "trade", 25, 5, "Trade_BlackSmithing"},
    {"collection", "trade", 75, 10, "Trade_LeatherWorking"},
    {"collection", "trade", 150, 20, "Trade_Engineering"},
    {"collection", "trade", 250, 40, "Trade_Engraving"},
    {"collection", "workshop", 2, 25, "Trade_Alchemy"},

    {"collection", "mounts", 5, 5, "Ability_Mount_RidingHorse"},
    {"collection", "mounts", 10, 10, "Ability_Mount_Raptor"},
    {"collection", "mounts", 25, 25, "Ability_Mount_WhiteTiger"},
    {"collection", "mounts", 0, 50, "Ability_Mount_Kodo_03", true},

    {"collection", "companions", 5, 5, "INV_Box_PetCarrier_01"},
    {"collection", "companions", 10, 10, "Ability_Hunter_BeastCall"},
    {"collection", "companions", 25, 15, "Ability_Hunter_BeastTaming"},
    {"collection", "companions", 50, 25, "Ability_Hunter_AnimalHandler"},
    {"collection", "companions", 0, 50, "Ability_Hunter_BeastSoothe", true},

    {"collection", "toys", 3, 5, "INV_Misc_Toy_02", true},
    {"collection", "toys", 5, 10, "INV_Misc_Toy_01"},
    {"collection", "toys", 10, 15, "INV_Misc_Gift_01"},
    {"collection", "toys", 0, 25, "INV_Box_01", true},

    {"collection", "tabards", 3, 5, "INV_Shirt_08", true},
    {"collection", "tabards", 5, 10, "INV_Shirt_01"},
    {"collection", "tabards", 0, 25, "INV_Shirt_GuildTabard_01", true},
    {"collection", "sets", 1, 10, "INV_Chest_Chain_03", true},
    {"collection", "sets", 3, 15, "INV_Shoulder_09", true},
    {"collection", "sets", 5, 25, "INV_Helmet_06", true},

    {"collection", "collections", 1, 10, "INV_Box_02", true},
    {"collection", "collections", 3, 15, "INV_Misc_Bag_10", true},
    {"collection", "collections", 5, 25, "INV_Misc_Bag_12"},
    {"collection", "collections", 0, 50, "INV_Box_04", true},

    {"rare", "rares", 1, 5, "Ability_Hunter_SniperShot", true},
    {"rare", "rares", 10, 10, "Ability_Hunter_MarkedForDeath"},
    {"rare", "rares", 50, 15, "Ability_Hunter_Pet_Bear"},
    {"rare", "rares", 100, 25, "Ability_Hunter_Pet_Wolf"},
    {"rare", "rares", 0, 50, "Ability_Hunter_Pet_DragonHawk", true},

    {"rare", "hunting", 1, 10, "Ability_Druid_Rake", true},

    {"rep", "friendly", 1, 5, "INV_Letter_01"},

    {"rep", "revered", 5, 15, "INV_Letter_17"},

    {"rep", "exalted", 1, 10, "INV_Jewelry_Talisman_01", true},
    {"rep", "exalted", 5, 25, "INV_Letter_16"},

    {"rep", "cities", 0, 50, "INV_Banner_02"},

    {"special", "perfect", 1, 25, "Achievement_Zone_Durotar", true},
    {"special", "perfect", 10, 50, "INV_Misc_Spyglass_01"},

    {"special", "knowledge", 0, 25, "INV_Misc_Book_11"},

    {"special", "chef", 0, 25, "INV_Misc_Food_65"},

    {"special", "keymaster", 0, 25, "INV_Misc_Key_15"},

    {"special", "busy", 1, 25, "INV_Misc_PocketWatch_01"},

    {"special", "forever", 0, 50, "INV_Misc_Gem_Pearl_05"},

    {"hidden", "home", 1, 25, "INV_Misc_Rune_01"},

    {"hidden", "bookkeys", 0, 10, "INV_Misc_Book_08"},

    {"hidden", "picnic", 0, 10, "INV_Misc_Food_05"},
}
