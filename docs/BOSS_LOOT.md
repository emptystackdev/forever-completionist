# Boss loot · 0.43.0

The first selection covers 24 encounters in Scholomance and Stratholme. It includes 59 distinct set items and six recipe scrolls. A piece can come from several bosses. The list counts bosses once each, including those the character has already defeated.

## What counts

The direct dungeon and Tier 0 sources in [GearSetData.lua](../addon/ForeverCompletionist/GearSetData.lua) were checked against the Forever Dungeon Journal catalog. Resolve names with the same instance and wing as [BossData.lua](../addon/ForeverCompletionist/BossData.lua). Ignore trash, upgrades, vendors and token exchanges. A source must be in the reviewed dungeons. The game supplies wardrobe status, independently of boss history and inventory.

For recipes, resolve the scroll to the learned spell using [ProfessionData.lua](../addon/ForeverCompletionist/ProfessionData.lua). Only trained professions with confirmed missing spells produce recommendations. An unopened scroll still requires learning. The recipe card lists additional requirements. Keep alternative sources from Questie. The reviewed boss is also available when Questie has no source.

## Reviewed recipe sources in WoW Forever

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

The Lua suite checks all nine classes, both factions, all 165 item and encounter pairs, unavailable data, existing victories, profession learning, collection updates, search and return paths. In game, try the same boss from Loot and Last Rites. Inspect the item and its set, return to the original panel and verify the search or medal is still selected.
