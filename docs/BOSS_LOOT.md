# Boss loot · 0.43.0

The catalog covers **166 encounters in 25 dungeons**. It contains 113 unique set items and 190 recipe scrolls, including Cooking. A search filters the boss list. The progress bar counts each eligible item once across all sources. Each boss remains a possible source even after a victory.

## What counts

The direct dungeon and Tier 0 sources in [GearSetData.lua](../addon/ForeverCompletionist/GearSetData.lua) were checked against the Forever Dungeon Journal catalog. Resolve names with the same instance and wing as [BossData.lua](../addon/ForeverCompletionist/BossData.lua). Ignore trash, upgrades, vendors and token exchanges. A source must be in the reviewed dungeons. The game supplies wardrobe status, independently of boss history and inventory.

For recipes, resolve the scroll to the learned spell using [ProfessionData.lua](../addon/ForeverCompletionist/ProfessionData.lua) and [CookingData.lua](../addon/ForeverCompletionist/CookingData.lua). Only trained professions with confirmed missing spells produce recommendations. An unopened scroll still requires learning. The recipe card keeps Questie locations and alternative sources. When opened from a boss it points to that boss first.

## Coverage

These are distinct items within each dungeon. Counts overlap across dungeons. For example, both The Ravenian and Quartermaster Zigris can supply Wildheart Belt. The Lost Dwarves are a Horde-only source in Uldaman.

| Dungeon | Bosses with tracked drops | Set pieces | Recipes |
| --- | ---: | ---: | ---: |
| Alcaz Prison | 2 | 2 | 0 |
| Blackfathom Deeps | 7 | 0 | 57 |
| Blackrock Depths | 13 | 7 | 7 |
| Blackrock Spire | 18 | 32 | 14 |
| City of Dalaran | 3 | 2 | 2 |
| Dire Maul | 5 | 1 | 4 |
| Excavation Site: Wetlands | 2 | 0 | 2 |
| Gnomeregan | 6 | 0 | 34 |
| Krol'dok Stronghold | 2 | 2 | 1 |
| Maraudon | 8 | 0 | 16 |
| Ragefire Chasm | 4 | 0 | 10 |
| Razorfen Downs | 6 | 0 | 20 |
| Razorfen Kraul | 8 | 0 | 22 |
| Ruins of Lordaeron | 2 | 2 | 1 |
| Scarlet Monastery | 11 | 1 | 39 |
| Scholomance | 13 | 39 | 6 |
| Shadowfang Keep | 3 | 0 | 6 |
| Shaper's Terrace | 1 | 0 | 1 |
| Stratholme | 13 | 20 | 6 |
| Sunken Temple | 3 | 0 | 9 |
| The Deadmines | 7 | 2 | 53 |
| The Stockade | 6 | 0 | 44 |
| Uldaman | 4 | 0 | 12 |
| Wailing Caverns | 8 | 4 | 11 |
| Zul'Farrak | 11 | 0 | 21 |

Hall of Thanes, Blackmaw Hold and The Drowned City have no confirmed direct boss drops in these two collections in the reviewed data. Blackmaw Hold lists items 251453 and 252893 as trash drops. No dungeon receives a synthetic completion target.

## Example recipe sources in WoW Forever

| Boss | Dungeon or wing | Recipe item | Learned spell |
| --- | --- | --- | --- |
| Darkmaster Gandling | Scholomance | [13501 · Major Mana Potion](https://www.wowhead.com/forever/item=13501/recipe-major-mana-potion) | 17580 |
| Darkmaster Gandling | Scholomance | [14514 · Robe of the Void](https://www.wowhead.com/forever/item=14514/pattern-robe-of-the-void) | 18458 |
| Ras Frostwhisper | Scholomance | [13521 · Flask of Supreme Power](https://www.wowhead.com/forever/item=13521/recipe-flask-of-supreme-power) | 17637 |
| Balnazzar | Stratholme Living | [13520 · Flask of Distilled Wisdom](https://www.wowhead.com/forever/item=13520/recipe-flask-of-distilled-wisdom) | 17636 |
| Balnazzar | Stratholme Living | [14512 · Truefaith Vestments](https://www.wowhead.com/forever/item=14512/pattern-truefaith-vestments) | 18456 |
| Maleki the Pallid | Stratholme Undead | [12833 · Hammer of the Titans](https://www.wowhead.com/forever/item=12833/plans-hammer-of-the-titans) | 16988 |

Use the journal's Balnazzar encounter for the Dathrohan fight. There is one result for that encounter. Drop rates and guaranteed rewards are outside this list.

## Checking changes

Run `python addon/build_boss_loot.py <ForeverDungeonJournal-folder> --check` with the same Python environment as the Lua tests. The reference catalog is Forever Dungeon Journal 4.0.3, `Data/Dungeons.lua` SHA-256 `104ef17aa38a670e97bfaadbfded281057fd0b449ff266619b5ce0ea8c591458`. The generator checks the NPC, name, wing, scroll, spell and gear sources. Omit `--check` to refresh the delimited section of BossData.lua after reviewing catalog changes. No other addon is needed to read the resulting loot table in game.

The two engineering item links missing from the original profession export were checked against Mastercraft 2.5.4 and the Gnomeregan boss catalog. Item 274049 teaches spell 1293088 and item 7192 teaches spell 8895. The existing trainer requirement stays separate from the scroll source.

The Lua suite checks all nine classes, both factions, all 1,285 item and encounter pairs, unavailable data, existing victories, shared recipes, learning, search and return paths. In game, search for 16670 on a shaman, 273102 on a cook or 273103 on an enchanter. A known item should disappear from all its sources.
