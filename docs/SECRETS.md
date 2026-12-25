# Secrets of Azeroth · 0.40.0

**Spoilers below.** Player instructions without solutions are in the [addon guide](../addon/ForeverCompletionist/README.md).

## Discovery rules

Keep the keys in [Secrets.lua](../addon/ForeverCompletionist/Secrets.lua) stable. The character stores `secretVisits[key]` for discoveries and `secretHints[key]` for the last clue shown. Only the current card knows whether its solution is visible. The same sections feed the card and the copy panel. No quest flag, exploration score or item ownership is inferred.

The live check runs every two seconds and when opening the journal directly. It uses the best player map, with a circular tolerance of 0.5 in 0–100 zone coordinates. This is a horizontal approximation. Floors, containers and quest eligibility cannot be verified from these coordinates. Ignore combat, taxi rides, instances, death and missing or restricted positions. Skip coordinate reads on unrelated or completed maps. Stop polling after the twelfth visit.

## Reference points in WoW Forever

These are independent stops. The riddles and hints are original. Coordinates are rounded for the map pins. A visit can count even when the object itself is hidden or requires something to open.

| Key | Zone | Pin | Landmark and reference |
| --- | --- | --- | --- |
| ashes | The Barrens | 46.4, 73.9 | Ruined tower south of Taurajo, [object 415106][objects] and [courier route][courier] |
| engine | The Barrens | 56.3, 8.8 | Sludge Fen control room, [Arcanic Systems Manual][books] |
| stairs | Darkshore | 59.7, 22.3 | [Ruins of Mathystra][books], midpoint of the two book references |
| camp | Stonetalon Mountains | 40.7, 52.7 | [Abandoned camp][bag] and [hidden stash][stone] |
| bridges | Thousand Needles | 34.4, 40.0 | [Darkcloud Pinnacle hut][books] |
| volcano | Un’Goro Crater | 52.2, 49.6 | [Ringo’s cave][stone] |
| wagon | Westfall | 37.4, 50.7 | Alexston’s Farmstead, [object 415107][objects] and [courier route][courier] |
| crypt | Duskwood | 16.7, 28.5 | Raven Hill crypt, [Crimes Against Anatomy][books] |
| wall | Arathi Highlands | 22.6, 24.2 | [Thoradin’s Wall][bag], approach from Hillsbrad, [room on the wall][stone] |
| coast | Stranglethorn Vale | 14.4, 27.2 | [Traveler’s Cache][stone] |
| sleeper | Riverglades | 26.6, 45.6 | [Pack behind the sleeping peon][stone] |
| page | Blasted Lands | 45.2, 16.5 | [Dreadmaul Hold][stone] |

[objects]: https://questing.wiki/wow-forever/objects/
[courier]: https://www.icy-veins.com/wow-forever/news/wow-forever-players-are-chasing-a-secret-nobody-has-solved-yet/
[books]: https://www.method.gg/wow-forever/wow-forever-all-library-books-locations-and-rewards
[bag]: https://forever.wowfun.fyi/en/quests/cozy-sleeping-bag/
[stone]: https://umbralmarket.com/forever/secrets/stone-key

## Client checks

1. On a Horde character, open `/fc secrets`, read three clues and check the copy panel before revealing the answer. Reveal the solution, open the map and return to the list. Only the clue count should persist.
2. Visit the first site with alerts enabled. Stay nearby for several checks. Expect a single alert, an updated counter and one fewer item under **Only missing**.
3. Reload and verify the visit. Check another character for independent progress. Test a landmark with multiple floors before adjusting the detection radius.
