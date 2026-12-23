# Quest directions in 0.38.0

The 105 quest IDs below match the local Forever QuestieDB snapshot. Directions were checked against the linked guides. Coordinates are approximate and still need in-game testing. The five existing Shadow Hold quests are counted separately.

`QuestLore.lua` indexes each route by quest ID and status. Coordinates refer to the named outdoor or city map. An entrance marks the way in, a portal marks the instance boundary, and a landmark can be a meeting stone, a search area or a point below ground. When Questie cannot resolve the map, the card prints the coordinates. Kirith, Skull Rock and Secure the Mountain have text directions only.

The card hides directions once the quest is complete. A ready quest only retains a route if the return trip needs it. Deviate Hides and Deviate Eradication use the upper cave for pickup and turn-in and the main cave while active.

| Route key | Map | Quest IDs | References |
| --- | --- | --- | --- |
| `sunnyglade` | Riverglades | 94727, 95417, 95601, 95602, 95427 | [Clubtoe and the mine under Sunnyglade](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/sunnyglade-mine-clubtoe/) |
| `klunk` | Riverglades | 95425 | [Klunk and Skullbasher](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/land-of-giants-klunk-skullbasher/) |
| `shroud` | Riverglades | 96015 | [A Miner Problem](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/a-miner-problem-twilight-mine-light/) |
| `familiars` | Durotar | 792, 1485 | [Vile Familiars](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/vile-familiars/) |
| `yarrog` | Durotar | 794 | [Burning Blade Medallion](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/burning-blade-medallion/) |
| `skull_rock` | Durotar | 827 | [Skull Rock and The Demon Seed](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/skull-rock-collars-and-demon-seed/) |
| `northwatch` | The Barrens | 891 | [The towers of Northwatch Hold](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/horde-levels-19-to-21-northwatch-wailing-caverns/) |
| `perrine` | Tirisfal Glades | 370 | [Captains of the Scarlet Crusade](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/brill-scarlet-captains/) |
| `vachon` | Tirisfal Glades | 371 | [Captains of the Scarlet Crusade](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/brill-scarlet-captains/) |
| `melrache` | Tirisfal Glades | 372 | [Captains of the Scarlet Crusade](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/brill-scarlet-captains/) |
| `fargodeep` | Elwynn Forest | 47, 60, 62 | [Northshire to Goldshire](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/human-levels-5-to-7-northshire-goldshire/) |
| `goldtooth` | Elwynn Forest | 87 | [Goldtooth in Fargodeep](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/lost-necklace-pie-for-billy-goldtooth-fargodeep/) |
| `neals` | Elwynn Forest | 3905 | [Northshire to Goldshire](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/human-levels-5-to-7-northshire-goldshire/) |
| `jasperlode` | Elwynn Forest | 76 | [The Jasperlode Mine](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/jasperlode-mine/) |
| `jasperlode_work` | Elwynn Forest | 91723, 91732 | [The Jasperlode Mine](https://playermanual.com/games/world-of-warcraft/forever/leveling-quests/jasperlode-mine/) · [Good Steel](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/eastvale-downstream-good-steel/) |
| `kirith` | Blasted Lands | 2721 | [Wowhead](https://www.wowhead.com/forever/quest=2721/kirith) · [Zephras](https://zephras.com/forever/enUS/quest/2721/) |
| `cornelius` | Dun Morogh | 98319 | [Mountaineer Cornelius](https://www.playermanual.com/games/world-of-warcraft/forever/leveling-quests/secure-the-mountain-cornelius/) |
| `mazthoril` | Winterspring | 6501 | [The Dragon’s Eye and Haleh](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/stormwind-rendezvous-great-masquerade-haleh/) |
| `blackmaw` | Azshara | 92065, 92066, 92069, 92343, 92344, 97173, 97198 | [Blackmaw Hold](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/blackmaw-hold/) |
| `kroldok` | Riverglades | 94968, 94972, 94975, 94982, 94983, 94984, 96771 | [Krol’dok Stronghold](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/kroldok-stronghold/) |
| `shapers` | Un’Goro Crater | 95790, 95924, 95925, 95926, 95928, 97049 | [Shaper’s Terrace](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/shapers-terrace/) · [Warcraft Tavern](https://www.warcrafttavern.com/forever/guides/shapers-terrace-quests) |
| `alcaz` | Dustwallow Marsh | 95262, 95309, 95454, 96332, 96334, 96381, 96335, 96772 | [Alcaz Prison](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/alcaz-prison/) · [Questing.wiki](https://questing.wiki/wow-forever/quests/95454/) |
| `drowned` | Stranglethorn Vale | 95775, 95776, 95787, 95788, 95789, 95791, 96774, 97130 | [The Drowned City](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/drowned-city/) |
| `lordaeron` | Tirisfal Glades | 92421, 92422, 95195, 95216, 95250 | [Ruins of Lordaeron](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/ruins-of-lordaeron/) |
| `wetlands` | Wetlands | 95697, 98815, 95646, 95772 | [Excavation Site in the Wetlands](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/excavation-site-wetlands/) · [Warcraft Tavern](https://www.warcrafttavern.com/forever/guides/excavation-site-wetlands-quests) |
| `dalaran` | Silverpine Forest | 96986, 92456, 92457, 96988, 92489, 96987 | [City of Dalaran](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/city-of-dalaran/) |
| `thanes` | Ironforge | 96395, 96394, 96393, 96403 | [Hall of Thanes](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/hall-of-thanes/) |
| `wailing` | The Barrens | 914, 962, 1491, plus 1486 and 1487 while active | [Wailing Caverns](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/wailing-caverns/) |
| `magglish` | The Barrens | 959 | [Wailing Caverns](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/wailing-caverns/) · [Mad Magglish](https://www.playermanual.com/games/world-of-warcraft/forever/dungeons-raids/trouble-at-the-docks-mad-magglish/) |
| `wailing_eye` | The Barrens | 1486, 1487 (pickup and turn-in) | [Wailing Caverns](https://playermanual.com/games/world-of-warcraft/forever/dungeons-raids/wailing-caverns/) |
| `temple` | Swamp of Sorrows | 1475, 1445, 4143, 4146, 3446, 3447, 9053, 8418, 8413, 8422, 8425, 1446, 8232, 8253, 8257, 8236, 3528, 3373 | [Sunken Temple](https://playermanual.com/games/world-of-warcraft/forever/classes-builds/shaman-sunken-temple-mastering-the-elements/) |
