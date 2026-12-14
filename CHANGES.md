# CHANGES: review fixes on top of v38.13-bridge

These changes apply the code review (`review-zip-report.md`). Item numbers below refer to that report: section 1 is definite bugs, section 2 is likely bugs and robustness, section 3 is efficiency.
GWA2*.au3, the header files and the JSON/SQLite third-party includes are **not touched**.
The author's style and the `$SUCCESS`/`$FAIL` vs Bool conventions are kept. There are no refactors.

Checks that were run on the box (AutoIt 3.3.18.0, official zip, under wine with a 32-bit prefix):
- `Au3Check -q BotsHub.au3` gives **0 errors, 34 warnings** on both the original and the fixed tree. The warnings are identical, all pre-existing "possibly used before declaration" notices, so nothing new was introduced.
- The AutoIt semantics this patch relies on were checked with the real interpreter:
  - a ByVal map is a copy;
  - a missing map key == Null;
  - `'' == Null` is False;
  - `StringMid(s, 0, n)` = '';
  - `Global Const` inside a function is fatal on the second call;
  - a standalone `SetExtended` survives `Return`.
- The new `LongestCommonSubstring` and `AddToMapFromArrays` were unit-run under AutoIt.
- GUI smoke test: `AutoIt3.exe BotsHub.au3` (x86), run from the script folder, opens the main window `BotHub ReVamPed [v38.13-bridge]` with no AutoIt error. The original behaves the same.

---

## src/runs/ChestFarmCommon.au3
- **Knockdown guard (pre-emptive IAU) now runs at 500 ms** (twice a second, was 200 ms). This was a user request. `$CHEST_KNOCKDOWN_GUARD_INTERVAL` is shared by Tasca, Pongmei and Magmas.
  - *Risk:* a knockdown cast that starts and lands inside the same 500 ms window can be missed. The upside is fewer memory reads.
- **`SendChat('/stuck')` changed to `SendChat('stuck', '/')`** (2 places). `SendChat` prepends the channel itself, so the old call sent `//stuck` and the server resync never happened. (1.1)
  - *Risk:* low.
- **`ChestRunToward`: added a 180 s wall-clock cap per leg** (`$CHEST_RUN_LEG_TIMEOUT`). When it is hit, the leg returns `$FAIL` the same way the existing "Blocked too long - skipping waypoint" path does. (2.4)
  - *Risk:* low, because a normal leg takes seconds.

## lib/Utils.au3
- **`FindAndOpenChests` returns the number of chests opened**, not True/False. (1.12)
  - Callers that did `? 1 : 0` now add the count. Callers that only test the result still work, because 0 is falsy.
  - It returns 0 instead of `Null` or nothing when there are no lockpicks or when the player dies.
- **A chest is marked as opened only when the player actually reached it** (within 300, `$CHEST_OPENED_MAX_DISTANCE`). Otherwise it stays "seen" (1) with a warning, so a later call retries it instead of skipping it for the whole run. (1.13)
  - *Risk:* behaviour change. A chest that can't be reached may be walked toward again on the next call. Each walk is capped (see below).
- **`FindChest` / `FindAndOpenChests` read `GetMyAgent()` once**, not once per static agent, and refresh it after each chest. Unused locals were removed. (3.1)
- **`GoToSignpostSafely` has a 60 s wall-clock cap**. Before, circling or rubber-banding never increased the blocked counter. (2.4)
- **`AddToMapFromArrays` takes the map `ByRef`**. (2.18)
  - It used to fill a copy, so `CreateMobsPriorityMap` always returned an empty map and **priority targeting never worked**.
  - *Risk:* behaviour change. Farms that define a priority list now actually target those mobs first.
- **`LongestCommonSubstring` rewritten.** (2.15, 3.14)
  - It is 1-based (the old `i = 0` made `StringMid` return '').
  - For even-length (hex) strings it only considers byte-aligned positions.
  - It searches longest-first with an early exit, instead of O(L³) work for every substring.
- **`IsSubstring`: `And` changed to `Or`** in the empty-input guard. An empty search string matched every string, so the guard only caught the case where the string and the array were both empty. (2.15) It is only used by `LongestCommonSubstring` (modstruct extraction in Utils-Storage).
- **`KillFoesInArea`: added `Sleep(100)` when foes are counted but there is no valid target**. It used to spin at 100% CPU until the fight timeout. (2.1)
- **`IsPantheonBonusWeek`: `Global Const` changed to `Local Const`**. The second call would have died with "Can not redeclare a constant". There are no callers today. `IsWithinRecurringWeek` globals were changed to `Local` as well.
  - *Risk:* none.
- **Deleted dead code** (grep over the whole tree shows 0 callers):
  - `UseSkillExNew`
  - `IsPlayerRubberBanding` (empty body)
  - `LongestCommonSubstringOfTwoStrings`, which would also have crashed (2.16)

## lib/Utils-Agents.au3
- **Region markers fixed:** `#Region Agents distances` became `#EndRegion …` at L43, and the closing marker at the end became `#EndRegion Agents`. (1.11)
- **`FindMiddleOfParty`:** when nobody is in range it returns the player's own position. It used to divide by zero, which gives inf/NaN coordinates. (1.15)
- **`MoveToMiddleOfPartyWithTimeout`:** issues `Move` again to the recomputed middle on every loop. The middle used to be recomputed and never used. (2.11)
- **`GetNearestAgentToAgent` / `GetFurthestAgentToAgent` / `GetNearestAgentToCoords`:** changed to `Return SetExtended(Round($dist), $agent)`. The distances were already real distances, so the extra `Sqrt` was wrong (and gave `Sqrt(-1)` when nothing was found). `GetNearestAgentToCoords` returns `Null` when nothing is found. (1.16)
  - *Risk:* low. @extended is now the true distance.
- **The 4 NPC filter loops** (`CountNPCsInRangeOfCoords`, `GetNPCsInRangeOfCoords`, `GetNearestNPCInRangeOfCoords`, `GetFurthestNPCInRangeOfCoords`) now do the range test right after the allegiance test. It is the most selective check. The result is identical. (3.4)

## lib/Utils-Storage.au3
- **`CountTheseItems($itemArray, $lastBag = 5)`** takes an optional last bag. `CountTheseItems` and `GetInventoryItemCount` guard against `GetBagItemsOf` returning fewer items than `Slots`, and `GetInventoryItemCount` hoists the dye check. (2.14)
- **`PickUpItems`:** (2.10, 3.6)
  - reads `GetMyID()` once;
  - refreshes `$me` after each pickup, because the distance used to be measured from the starting point;
  - skips non-stackable, non-gold items when the bags are full (`WarnOnce`), instead of waiting out the pickup timeout for each one.
  - A small helper, `GetCanPickUpForPlayer`, was added for this.
  - *Risk:* behaviour change when full. Stackables and gold are still tried.
- **`DepositGold`:** the no-op condition was replaced by `If $amount <= 0 Or $characterGold < $amount Then $amount = $characterGold`.
- **`BalanceCharacterGold`:** returns False on its failure branches (too much or not enough gold in storage). It used to return True in every case. Callers ignore the value. (2.13)
- **SQLite data collection** (`run.collect_data`): (1.14, 3.13)
  - New `SQLEscape()` doubles `'`. It is used for item names, modstructs, effects and the table name in `TableExists`, which fixes broken INSERTs and SQL injection on item names that contain an apostrophe.
  - `SQLExecute` now returns `$SUCCESS`/`$FAIL`.
  - `StoreAllItemsData` does a ROLLBACK when the INSERT fails or there are no rows.
  - `_SQLite_QueryFinalize` is called after the 4 fetch loops (`TableExists`, `TableIsEmpty`, `GetPreviousBatchID`, `UpdateNewUpgrades`), so statements no longer leak.
  - *Risk:* low. A failed batch is rolled back instead of half-committed.

## lib/Utils-Shared_Memory.au3
- **`OpenPeersSharedMemoryBlocks`:** loops `0 .. $maxPeers - 1` (it used to probe one block too many) and skips blocks already mapped by this process. Re-opening a block used to overwrite its handle and leak the old one. (1.7)
- **New `GetPeerIndex()`** returns this instance's own peer index, or -1.
- **`WriteHeroesEffectsToSharedMemory`:** (1.8)
  - writes payload size 0 first, back-patches the real agent count (agents with no effects are skipped), and writes the payload size last;
  - on overflow it leaves the payload at 0 instead of publishing a header that does not match the data;
  - guards against a 0 pointer;
  - a single debug line replaces one per field.
  - (Correction to the report: BinaryWriter already checked overflow. The real issue was the header/payload mismatch.)
- **`ReadHeroesEffectsFromSharedMemory`:** (2.24)
  - guards against a 0 pointer;
  - rejects a payload size larger than the block;
  - checks each agent's header and effect array against the payload size.
  - Per-field debug lines were removed, since this runs every HR tick.

## lib/Build_PW_Heroic-Refrain.au3
- **`SetupHRBuild`:** (1.17)
  - resets all 17 `$BUILD_PW_*` slots to -1 first (new `ResetHRBuildSlots()`), so a skill from a previous bar does not keep a stale slot;
  - removes the duplicate `Case $ID_TO_THE_LIMIT`;
  - logs unknown skills (res signet etc.) at Debug instead of Error.
- **`HRPhaseApplyParty`:** peer effects are read once per tick (new `ReadAllPeersHeroesEffects()`), and only from peer blocks. They used to be re-parsed for every foreign agent and for every block, including master/slave blocks that have no `data` field. (1.17, efficiency)
- Comment placement fixed above `ScanAllyForRefrains`.

## BotsHub.au3
- **`SetupTeamUsingGlobalSettings`:** (1.9)
  - loops to `$teamSize - 1` (it ignored its own parameter);
  - skips unknown hero names with a warning (it used to call `AddHero(Null)`);
  - loads each hero build with the party index (order added) instead of the GUI slot number. These differ as soon as a slot is empty.
  - *Risk:* the hero builds now land on the right hero. If someone relied on the old offset, the result looks different.
- **`AttachForTools`:** calls `Authentification($char)` and sets `$character_name` only on success. Both MsgBoxes have a 10 s timeout so a forgotten dialog does not freeze every Adlib. (1.10)

## bridge/au3/GWBridge.au3
- **`Bridge_GetNearbyAgentArray`:** clamps `agent_count` to `$GWB_MAX_AGENTS` before copying. A torn or garbage count could read past the slot. (2.9, partial)

## src/runs/Tasca.au3
- **`SetupTeamTascaChestFarm`:** `Return True` changed to `Return $SUCCESS`. `True == 1 == $FAIL`, so with team auto-setup the run used to fail at setup. (1.2)
- **`TascaOpenChestsAtWaypoint`:** counts and marks a chest only if the player reached it (same rule as Utils). It is still attempted once. (1.13)
- **`RandomAlcohol`:** a static list of the 19 alcohol IDs (same order) and a single `CountTheseItems` pass, instead of up to 19 full inventory scans. (3.5)

## src/runs/MagmasRun.au3
- `Return True` changed to `Return $SUCCESS` in team setup. (1.2)
- On a failed leg it calls `UnregisterBurstHealingUnit()` before `Return $FAIL`, so the healing Adlib does not keep running after the run. (1.3)
- **`MagmasChestRun` returns `$FAIL` when the stuck budget ends the loop away from the waypoint.** It used to report success. (1.4)
  - *Risk:* behaviour change. A stuck leg now fails the run (the run restarts) instead of carrying on from the wrong place.
- `MagmasDefendFunction`: Shadow Form remaining time is read first, and the foe-in-front scan only runs when SF is due. (3.2)
- Chest count uses the new `FindAndOpenChests` count. (1.12)

## src/runs/Boreal.au3
- `Case Else` added to the profession switch, with a warning. (2.7)
- The IAU check reads recharge and energy before the foe scan and the effects read (cheap checks first). (3.2)
- Chest count uses the new `FindAndOpenChests` count. (1.12)

## src/runs/Pongmei.au3
- **`ShouldSkipAmFah()` is now used.** When it is set, the two chest scans in the Am Fah area are skipped. The route itself is unchanged, because no tested alternative path exists. (1.6)
- Chest count uses the new `FindAndOpenChests` count. (1.12)

## src/utilities/OmniFarmer.au3
- `UseHeroSkill(..., GetAgentByID(GetHeroID($HERO_ZEPHYR_RANGER)))`: `UseHeroSkill` expects an agent struct, not an ID. (1.5)

## src/utilities/TestSuite.au3
- **`ManualMode`:** (1.7)
  - when already sharing (started twice), it keeps the existing block and Adlib;
  - when every peer slot is taken (index -1), it warns instead of creating `SlaveBroadcast_-1`.

## src/LoadWaitHelpers.au3
- Deleted `SafeRandomSleep` (0 callers).

---

## Intentionally NOT changed (and why)
| Item | Reason |
|---|---|
| 2.3 `MoveTo` cumulative `$blockedCount` | Already has a timeout. Making it "consecutive" changes how quickly every farm gives up. Recommendation only. |
| 2.5 Adlib races / busy flag | A cross-cutting change that can't be tested without the game. Recommendation: one global `$g_inAction` flag checked by `LowHealthMonitor`, the knockdown guard and the HR Adlib before they cast. The IAU guard now fires less often (500 ms), which lowers the load. |
| 2.6 Unchecked `TravelToOutpost` results | Changing it is a policy decision (retry, fail or pause) across many call sites. Recommendation. |
| 2.8 Watchdog special-cases `'Tasca'` | Intentional v38.1 behaviour. |
| 2.12 `FindMiddleOfFoes` Null | The current fallback (foes around the player) is safer than returning [0,0]. |
| 2.17 `AppendArrayMap` | Verified working under AutoIt. It is O(n²) but not hot. |
| 2.19 Festival date ranges | The dates come from the game calendar and can't be verified here. |
| 2.20 / 2.21 `DynamicExecution` parsing, `WarnOnce` growth | These are debug tools, and the growth is bounded by the number of distinct messages. |
| 2.22 ShadowForm `max()` | Justified: GWA2 notes that reapplying an effect does not always refresh its timestamp. |
| 2.23 `CombatStuckResync` health compare | It compares absolute HP to absolute HP, so it is consistent. Only the name is misleading. |
| 2.25 `IsRunFailed`/`CheckStuck` unused | They are API helpers and adopting them is a behaviour change. |
| 2.26 Headless after pause, 2.27 Magmas `PrepareZephyrSpirit` | Not reproducible or verifiable without the game. |
| 3.3 Watchdog inventory hash, 3.8 `Out()` file handle, 3.10 Follower double scan, 3.11/3.12 | These have a moderate gain and a risk around log rollover and the watchdog's detection. Left as recommendations. |
| Bridge `DllCall(...)[0]` without @error | They are kernel32 calls that can't realistically fail once loaded. |
| "Dead" API helpers (OmniFarm Steady/Twice units, `GetIsPointInPolygon`, `ArrayContains`, `GetNearestItemByModelIDToAgent`, `BonderModes.au3`, `$MONK_BONDER_SKILLS`, the `ToolsLockpickPriceToTry` param) | Kept: `DynamicExecution` can call any function by name, and several are marked "can be used in other farm bots". |

## Corrections to the review report
- 1.8: BinaryWriter already had overflow checks. The bug was the inconsistent header and partial payload.
- 1.16: a standalone `SetExtended()` before `Return` does keep @extended (verified). Only the extra `Sqrt` was wrong. The fix still uses the `Return SetExtended(...)` form.
- `ConnectToDatabase` already exits on failure.

## Test first in game
1. Tasca, Pongmei and Magmas: does IAU still pre-empt knockdowns at 500 ms? Do `/stuck` resyncs appear in chat as `/stuck` (not `//stuck`)?
2. Chest counts in the stats panel. Blocked chests should log "will be retried" and should not be counted.
3. Magmas: a stuck leg should end the run cleanly, with the healing Adlib unregistered.
4. Tasca and Magmas with automatic team setup: setup should no longer fail.
5. Team tab with an empty slot in the middle: the builds should land on the right heroes.
6. HR paragon build, including with a second Hub in Manual Mode (shared effects).
7. Farms with mob priority lists: targeting order is now active.
8. Inventory full: pickup should skip quickly.
9. `collect_data` with an item name that has an apostrophe.
