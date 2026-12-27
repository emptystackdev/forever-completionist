# Secrets of Azeroth · 0.42.0

**Spoilers below.** Player instructions are in the [addon guide](../addon/ForeverCompletionist/README.md).

## Evidence

[Secrets.lua](../addon/ForeverCompletionist/Secrets.lua) stores positive quest and item evidence per character in `secretTurnIns` and `secretItems`. Each of the seven discoveries counts once. [Achievements.lua](../addon/ForeverCompletionist/Achievements.lua) reads the same evidence for the 1, 3 and 7 discovery medals. A new discovery and its medal share one alert. Earlier discoveries are credited silently. Reading clues and revealing locations grant no points. The secret journal leaves game quest flags, statistics and exploration progress untouched. The r1 test build's positional `secretVisits` never count. Only the current card can reveal a route. Switching to a new step hides its coordinates.

A confirmed game flag, completed-ID list, live turn-in, recorded turn-in in the character's archive or completion in a GUID-matched Questie Journey can prove a quest. A reward in inventory, on the keyring or in the bank can also prove a find. Prior unrecorded pickups cannot be reconstructed if the item is gone and there is no corresponding quest. Initial reads and imports are silent. No position polling is needed.

## Cozy Sleeping Bag

The [Forever quest walkthrough](https://www.wowhead.com/forever/guide/cozy-sleeping-bag-locations-rewards) and [route notes](https://mobalytics.gg/wow-forever/quests/how-to-get-the-cozy-sleeping-bag-in-wow-forever-rampagewow) describe the two starts and the common path. IDs follow the Forever Questie data. The optional campfire quest Rekindle (80001) is unrelated to credit. The [reward](https://www.wowhead.com/forever/item=211527/cozy-sleeping-bag) or final turn-in confirms the entire chain. A quest in the log points to its turn-in. Between quests the same object usually starts the next step.

| Quest | ID | Turn-in |
| --- | --- | --- |
| ... and that note you found | Horde 79007, Alliance 79008 | Start in The Barrens 46.4, 73.9 for Horde or Westfall 37.4, 50.7 for Alliance, then visit the opposite site |
| Stepping Stones | 79192 | Pocket Litter, Stonetalon Mountains 40.6, 52.4 |
| Scramble | 79980 | Mound of Dirt, Stonetalon Mountains 39.6, 49.8 |
| Wet Job | 79974 | Eagle Figurine, Loch Modan 49.4, 12.9 |
| Eagle's Fist | 79975 | Messenger Bag, Thoradin’s Wall, Arathi Highlands 22.6, 24.2 |
| This Must Be The Place | 79976 | Hastily Rolled-Up Satchel below the Messenger Bag |

## Treasures and books

- [Brittle Key 221324](https://www.wowhead.com/forever/item=221324/brittle-key) leads from the Stonetalon stash to [Traveler's Cache](https://www.wowhead.com/forever/object=674124/travelers-cache). Only the [Torn Page 281347](https://www.wowhead.com/forever/item=281347/torn-page) counts.
- [Keystone Fragment 281350 leads to Stone Key 281358](https://umbralmarket.com/forever/secrets/stone-key). Only the Stone Key counts. This tracks possession of the key, without implying the wider mystery is solved.
- For four [library books](https://www.method.gg/wow-forever/wow-forever-all-library-books-locations-and-rewards), use the item and position in [BookData.lua](../addon/ForeverCompletionist/BookData.lua) or a delivery of 78145, 78124, 79947 or 78147. This does not mark a held book as delivered to the library.
- [The hidden stash in Ringo’s cave and the Burnt Page in Dreadmaul Hold](https://umbralmarket.com/forever/secrets/stone-key) have no confirmed completion signal here. They are guides outside the seven scored entries. No credit for the torch, key or coordinates alone.

## Client checks

1. Open a finished chain and check that it has no map action. Enable **Only missing**. Reload and verify the completed chain stays hidden.
2. On a new character, check that the first pin reverses by faction. Accept the first quest. The next answer must be hidden until explicitly requested.
3. Pick up a prerequisite key and check that the target changes without credit. Collect its reward, then deposit it in the bank and reopen the journal. Expect one entry for the reward.
