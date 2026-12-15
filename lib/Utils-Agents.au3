#CS ===========================================================================
; Author: caustic-kronos (aka Kronos, Night, Svarog)
; Contributors: Gahais, JackLinesMatthews
; Copyright 2025 caustic-kronos
;
; Licensed under the Apache License, Version 2.0 (the 'License');
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
; http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an 'AS IS' BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.
#CE ===========================================================================

#include-once
#include 'GWA2.au3'
#include 'GWA2_ID.au3'
#include 'GWA2_ID_Skills.au3'
#include 'Utils.au3'
#include 'Utils-Console.au3'


; v38.16: direction rules for the shadow steps of the chest runs (see GetForwardFoeForDeathsCharge / GetBehindTargetForHeartOfShadow)
; Death's Charge goes TO its target: only a foe whose direction is within ~60 degrees of the direction to the objective.
Global Const $DEATHS_CHARGE_FORWARD_MIN_COS = 0.5
; Heart of Shadow goes AWAY from its target (opposite direction): only a target at least ~120 degrees away from the direction to the objective.
Global Const $HEART_OF_SHADOW_BEHIND_MAX_COS = -0.5
; Closer than this to the objective the direction is meaningless (we are there): no directional shadow step
Global Const $SHADOW_STEP_MIN_OBJECTIVE_DISTANCE = 100
; v38.16: objective the current leg / chest walk is heading to. Set by the runs (ChestRunToward, MagmasChestRun, BorealChestRun,
; GoToSignpostSafely), read by the unblock / low health callbacks that get no coordinates. Null = unknown: no directional shadow step.
Global $skill_objective_x = Null
Global $skill_objective_y = Null

#Region Agents distances

;~ v38.16: set the point the character is currently heading to (Null, Null clears it)
Func SetSkillObjective($X, $Y)
	$skill_objective_x = $X
	$skill_objective_y = $Y
EndFunc


;~ v38.16: cosine of the angle between (player -> objective) and (player -> agent). Returns 2 (impossible value) when the
;~ direction is undefined: unknown objective, objective or agent on top of the player.
Func GetObjectiveDirectionCosine($me, $agent, $X, $Y)
	If $X == Null Or $Y == Null Then Return 2
	If $X == 0 And $Y == 0 Then Return 2
	Local $myX = DllStructGetData($me, 'X')
	Local $myY = DllStructGetData($me, 'Y')
	Local $goalDX = $X - $myX
	Local $goalDY = $Y - $myY
	Local $goalLength = Sqrt($goalDX ^ 2 + $goalDY ^ 2)
	If $goalLength < $SHADOW_STEP_MIN_OBJECTIVE_DISTANCE Then Return 2
	Local $agentDX = DllStructGetData($agent, 'X') - $myX
	Local $agentDY = DllStructGetData($agent, 'Y') - $myY
	Local $agentLength = Sqrt($agentDX ^ 2 + $agentDY ^ 2)
	If $agentLength < 1 Then Return 2
	Return ($goalDX * $agentDX + $goalDY * $agentDY) / ($goalLength * $agentLength)
EndFunc


;~ v38.16: Death's Charge shadow-steps TO its target. Returns the foe to charge, or Null (= do not cast).
;~ A foe qualifies only when it is AHEAD toward ($X, $Y): closer to the objective than the player AND within about 60 degrees
;~ of the direction to it (cos >= $DEATHS_CHARGE_FORWARD_MIN_COS). Of those, the one nearest to the objective (furthest ahead).
Func GetForwardFoeForDeathsCharge($X, $Y, $range = $RANGE_SPELLCAST)
	If $X == Null Or $Y == Null Or ($X == 0 And $Y == 0) Then Return Null
	Local $me = GetMyAgent()
	Local $foes = GetFoesInRangeOfAgent($me, $range)
	If Not IsArray($foes) Or UBound($foes) <= 0 Then Return Null
	Local $playerDistToGoal = GetDistanceToPoint($me, $X, $Y)
	If $playerDistToGoal < $SHADOW_STEP_MIN_OBJECTIVE_DISTANCE Then Return Null
	Local $best = Null
	Local $bestDistToGoal = 999999
	For $foe In $foes
		Local $distToGoal = GetDistanceToPoint($foe, $X, $Y)
		If $distToGoal >= $playerDistToGoal Then ContinueLoop
		Local $cos = GetObjectiveDirectionCosine($me, $foe, $X, $Y)
		If $cos == 2 Or $cos < $DEATHS_CHARGE_FORWARD_MIN_COS Then ContinueLoop
		If $distToGoal < $bestDistToGoal Then
			$best = $foe
			$bestDistToGoal = $distToGoal
		EndIf
	Next
	Return $best
EndFunc


;~ v38.16: Heart of Shadow shadow-steps AWAY from its target (opposite direction). To move toward ($X, $Y) the target must be
;~ BEHIND the player: cos(player->objective, player->target) <= $HEART_OF_SHADOW_BEHIND_MAX_COS (about 120+ degrees).
;~ Candidates: any NPC in range (foes and allies, as the old code accepted both). Picks the one most directly behind.
;~ Returns Null when nothing is behind (= do not cast it for movement).
Func GetBehindTargetForHeartOfShadow($X, $Y, $range = $RANGE_SPELLCAST)
	Local $me = GetMyAgent()
	Local $npcs = GetNPCsInRangeOfAgent($me, Null, $range)
	If Not IsArray($npcs) Or UBound($npcs) <= 0 Then Return Null
	Local $best = Null
	Local $bestCos = 2
	For $npc In $npcs
		Local $cos = GetObjectiveDirectionCosine($me, $npc, $X, $Y)
		If $cos == 2 Or $cos > $HEART_OF_SHADOW_BEHIND_MAX_COS Then ContinueLoop
		If $cos < $bestCos Then
			$best = $npc
			$bestCos = $cos
		EndIf
	Next
	Return $best
EndFunc


;~ v38.16: make $target the selected target before a targeted shadow step, and wait (max ~0.4 s) until the game confirms it.
;~ The skill command also carries the target ID, so if the selection is not confirmed it is only logged. Returns True if confirmed.
Func SelectTargetForSkill($target)
	If Not IsDllStruct($target) Then Return False
	Local $targetID = DllStructGetData($target, 'ID')
	If $targetID == 0 Then Return False
	For $attempt = 1 To 2
		If GetCurrentTargetID() == $targetID Then Return True
		ChangeTarget($target)
		Local $timer = TimerInit()
		While TimerDiff($timer) < 200
			Sleep(25)
			If GetCurrentTargetID() == $targetID Then Return True
		WEnd
	Next
	Debug('Target ' & $targetID & ' not confirmed as selected - casting with the explicit target ID')
	Return False
EndFunc


;~ Returns the distance between two agents.
Func GetDistance($agent1, $agent2)
	Return Sqrt((DllStructGetData($agent1, 'X') - DllStructGetData($agent2, 'X')) ^ 2 + (DllStructGetData($agent1, 'Y') - DllStructGetData($agent2, 'Y')) ^ 2)
EndFunc


;~ Returns the distance between agent and point specified by a coordinate pair.
Func GetDistanceToPoint($agent, $X, $Y)
	Return Sqrt(($X - DllStructGetData($agent, 'X')) ^ 2 + ($Y - DllStructGetData($agent, 'Y')) ^ 2)
EndFunc


;~ Returns the square of the distance between two agents.
Func GetPseudoDistance($agent1, $agent2)
	Return (DllStructGetData($agent1, 'X') - DllStructGetData($agent2, 'X')) ^ 2 + (DllStructGetData($agent1, 'Y') - DllStructGetData($agent2, 'Y')) ^ 2
EndFunc
#EndRegion Agents distances


#Region Party
Global $party_failures_count = 0
Global $party_is_alive = True

;~ Count number of alive heroes of the player party
Func CountAliveHeroes()
	Local $aliveHeroes = 0
	For $i = 1 to GetHeroCount()
		Local $heroID = GetHeroID($i)
		If Not GetAgentExists($heroID) Then ContinueLoop
		Local $hero = GetAgentByID($heroID)
		If Not GetIsDead($hero) Then $aliveHeroes += 1
	Next
	Return $aliveHeroes
EndFunc


Func IsPlayerAlive()
	Return BitAND(DllStructGetData(GetMyAgent(), 'Effects'), 0x0010) == 0
EndFunc


Func IsPlayerDead()
	Return BitAND(DllStructGetData(GetMyAgent(), 'Effects'), 0x0010) > 0
EndFunc


Func IsHeroAlive($heroIndex)
	Return BitAND(DllStructGetData(GetAgentByID(GetHeroID($heroIndex)), 'Effects'), 0x0010) == 0
EndFunc


Func IsHeroDead($heroIndex)
	Return BitAND(DllStructGetData(GetAgentByID(GetHeroID($heroIndex)), 'Effects'), 0x0010) > 0
EndFunc


Func IsPlayerAndPartyWiped()
	Return IsPlayerDead() And Not HasRezMemberAlive()
EndFunc


Func IsPlayerOrPartyAlive()
	Return IsPlayerAlive() Or HasRezMemberAlive()
EndFunc


;~ Hard deadline of the current run in ms (0 = none), set by RunFarmLoop from the farm's expected duration
Global $run_deadline = 0
; v24: set by the stuck watchdog (Utils-StuckWatchdog.au3) when the run made no progress for 2 minutes (v30; 5 before)
Global $stuck_watchdog_tripped = False
; v38.14: set by TravelToOutpost when a travel failed, cleared by the next successful one and at the start of each run.
; Most of the ~90 TravelToOutpost calls ignore the result; with this flag a failed travel ends the run at once (IsRunFailed,
; CheckStuck, MoveTo, MoveAggroAndKill, KillFoesInArea) instead of the farm carrying on in the wrong map until the watchdog.
Global $run_travel_failed = False
; v38.14: True only while RunFarmLoop runs a farm, so a failed travel from a Tools button never blocks MoveTo & co.
Global $run_in_progress = False
Global $run_travel_failed_warned = False
; v38.15: set when a chest run finished its route and is about to /resign while the player is still alive.
; Death during the resign / map-back wait must not turn a latched success into a failure.
Global $run_success_latched = False


;~ v38.15: call immediately before /resign (or the farm's equivalent return-to-outpost).
;~ $loopResult = $FAIL if the route was aborted (death, blocked, timeout, map not reached).
;~ If the loop finished: SUCCESS is latched when the player is still alive (chest count does not matter,
;~ including no chest spawned or detected). If already dead, the following /resign is a death-recovery
;~ resign and is a failure. After a latch, later death during map-back must not change the result.
Func ChestRunResultBeforeResign($loopResult)
	If $loopResult == $PAUSE Then Return $PAUSE
	If $loopResult == $FAIL Then Return $FAIL
	If IsPlayerAlive() Then
		$run_success_latched = True
		Return $SUCCESS
	EndIf
	Return $FAIL
EndFunc


;~ v38.14: True when the current run must end now (stuck watchdog tripped, or a travel failed and was not recovered)
Func RunMustEnd()
	If Not $run_in_progress Then Return False
	Return $stuck_watchdog_tripped Or $run_travel_failed
EndFunc

;~ Did run fail ?
Func IsRunFailed()
	Local Static $maxPartyWipesCount = 5
	If ($party_failures_count > $maxPartyWipesCount) Then
		Notice('Party wiped ' & $party_failures_count & ' times, run is considered failed.')
		Return True
	EndIf
	; Optional 'Return on death' setting: give up at the first wipe
	If $party_failures_count > 0 And MapExists($run_options_cache, 'run.return_on_death') And $run_options_cache['run.return_on_death'] Then
		Notice('Party wiped and "Return on death" is enabled, run is considered failed.')
		Return True
	EndIf
	; v24: stuck watchdog tripped (no progress for 2 minutes, v30) - the run ends as failed and maps back
	If $stuck_watchdog_tripped Then Return True
	; v38.14: a travel failed and no later travel succeeded
	If $run_in_progress And $run_travel_failed Then
		If Not $run_travel_failed_warned Then Warn('A travel failed earlier in this run, run is considered failed.')
		$run_travel_failed_warned = True
		Return True
	EndIf
	; Safety net for long loops that only stop on IsRunFailed(): a run far beyond its expected duration is stuck
	If $run_deadline > 0 And IsDeclared('run_timer') And TimerDiff(Eval('run_timer')) > $run_deadline Then
		WarnOnce('Run exceeded its hard deadline (' & Round($run_deadline / 60000) & ' min), run is considered failed.')
		Return True
	EndIf
	Return False
EndFunc


;~ Is party alive right now
Func IsPartyCurrentlyAlive()
	Return $party_is_alive
EndFunc


;~ Reset the failures counter
Func ResetFailuresCounter()
	$party_failures_count = 0
	$party_is_alive = True
EndFunc


;~ Updates the party_is_alive variable, this function is run on a fixed timer (10s)
Func TrackPartyStatus()
	; If GetAgentExists(GetMyID()) is False, player is disconnected or between instances, do not track party status
	If GetAgentExists(GetMyID()) And IsPlayerAndPartyWiped() Then
		$party_failures_count += 1
		Notice('Party wiped for the ' & $party_failures_count & ' time')
		$party_is_alive = False
	Else
		$party_is_alive = True
	EndIf
EndFunc


;~ Returns True if the party is alive, that is if there is still an alive hero with resurrection skill
Func HasRezMemberAlive()
	; The list of rez heroes used to be computed once per process and never refreshed, so after a party/build
	; change (another farm, team setup, hero not added...) wipes were detected wrongly.
	; It is now recomputed whenever the party signature (map + hero agent IDs) changes - i.e. once per instance.
	Local Static $heroesWithRez
	Local Static $cachedSignature = ''
	Local $signature = GetPartyHeroSignature()
	If Not IsArray($heroesWithRez) Or $signature <> $cachedSignature Then
		$heroesWithRez = FindHeroesWithRez()
		$cachedSignature = $signature
	EndIf
	For $i In $heroesWithRez
		Local $heroID = GetHeroID($i)
		If GetAgentExists($heroID) And Not GetIsDead(GetAgentByID($heroID)) Then Return True
	Next
	Return False
EndFunc


;~ Cheap fingerprint of the current party: map ID + hero count + hero agent IDs (agent IDs change on every instance load)
Func GetPartyHeroSignature()
	Local $heroCount = GetHeroCount()
	Local $signature = GetMapID() & ':' & $heroCount
	For $i = 1 To $heroCount
		$signature &= ':' & GetHeroID($i)
	Next
	Return $signature
EndFunc


;~ Return an array of heroes in the party with a resurrection skill, indexed from 0
Func FindHeroesWithRez()
	Local $heroes[7]
	Local $count = 0
	For $heroNumber = 1 To GetHeroCount()
		Local $agentID = GetHeroID($heroNumber)
		If $agentID == 0 Then ContinueLoop
		Local $agent = GetAgentByID($agentID)
		If Not IsMine($agent) Then ContinueLoop

		Local $skillbar = GetSkillbar($heroNumber)
		For $skillSlot = 1 To 8
			Local $skill = DllStructGetData($skillbar, 'SkillID' & $skillSlot)
			If IsRezSkill($skill) Then
				$heroes[$count] = $heroNumber
				$count += 1
				; One entry per hero: a hero with two rez skills used to be listed twice (array overflow with 7 heroes)
				ExitLoop
			EndIf
		Next
		If $count >= UBound($heroes) Then ExitLoop
	Next
	Local $heroesWithRez[$count]
	For $i = 0 To $count - 1
		$heroesWithRez[$i] = $heroes[$i]
	Next
	Return $heroesWithRez
EndFunc


;~ Return true if the provided skill is a rez skill - signets excluded
Func IsRezSkill($skill)
	Switch $skill
		Case $ID_BY_URALS_HAMMER, $ID_JUNUNDU_WAIL, _ ;$ID_RESURRECTION_SIGNET, $ID_SUNSPEAR_REBIRTH_SIGNET _
			$ID_ETERNAL_AURA, _
			$ID_WE_SHALL_RETURN, $ID_SIGNET_OF_RETURN, _
			$ID_DEATH_PACT_SIGNET, $ID_FLESH_OF_MY_FLESH, $ID_LIVELY_WAS_NAOMEI, $ID_RESTORATION, _
			$ID_LIGHT_OF_DWAYNA, $ID_REBIRTH, $ID_RENEW_LIFE, $ID_RESTORE_LIFE, $ID_RESURRECT, $ID_RESURRECTION_CHANT, $ID_UNYIELDING_AURA, $ID_VENGEANCE
			Return True
	EndSwitch
	Return False
EndFunc


;~ Returns array of party members
;~ Param: an array returned by GetAgentArray. This is totally optional, but can greatly improve script speed.
;~ Caution in outposts all players are matched as team members even when they are not in team
Func GetParty($agents = Null)
	If $agents == Null Then $agents = GetAgentArray($ID_AGENT_TYPE_NPC)
	; array of full party 8 members, indexed from 0
	Local $fullParty[8]
	Local $partySize = 0
	For $agent In $agents
		If DllStructGetData($agent, 'Allegiance') <> $ID_ALLEGIANCE_TEAM Then ContinueLoop
		If Not BitAND(DllStructGetData($agent, 'TypeMap'), $ID_TYPEMAP_IDLE_ALLY) Then ContinueLoop
		$fullParty[$partySize] = $agent
		$partySize += 1
		; safeguard to not exceed party size, especially in towns with many players
		If $partySize == 8 Then ExitLoop
	Next
	; array of party members in case party is smaller than 8 members
	Local $party[$partySize]
	For $i = 0 To $partySize - 1
		$party[$i] = $fullParty[$i]
	Next
	Return $party
EndFunc


;~ Returns true if any party member is dead
Func CheckIfAnyPartyMembersDead()
	Local $party = GetParty()
	For $member In $party
		If GetIsDead($member) Then Return True
	Next
	Return False
EndFunc


;~ Returns true if all party members are dead
Func CheckIfAllPartyMembersDead()
	Local $party = GetParty()
	For $member In $party
		If Not GetIsDead($member) Then Return False
	Next
	Return True
EndFunc


;~ Return True if malus is -60 on player
Func IsPlayerAtMaxMalus()
	If GetMorale() == -60 Then Return True
	Return False
EndFunc


;~ Team member has too much malus
Func GetTeamMemberWithTooMuchMalus()
	Local $party = GetParty()
	For $i = UBound($party) - 1 To 0 Step -1
		; Can't read malus on other players and their heroes
		If Not IsMine($party[$i]) Then ContinueLoop
		If GetMorale($i) < 0 Then Return $i
	Next
	Return -1
EndFunc
#EndRegion Party


#Region NPCs
;~ Print NPC informations
Func PrintNPCInformations($npc)
	Info('ID: ' & DllStructGetData($npc, 'ID'))
	Info('X: ' & DllStructGetData($npc, 'X'))
	Info('Y: ' & DllStructGetData($npc, 'Y'))
	Info('HealthPercent: ' & DllStructGetData($npc, 'HealthPercent'))
	Info('TypeMap: ' & DllStructGetData($npc, 'TypeMap'))
	Info('ModelID: ' & DllStructGetData($npc, 'ModelID'))
	Info('Allegiance: ' & DllStructGetData($npc, 'Allegiance'))
	Info('Effects: ' & DllStructGetData($npc, 'Effects'))
	Info('ModelState: ' & DllStructGetData($npc, 'ModelState'))
	Info('Skill: ' & DllStructGetData($npc, 'Skill'))
	Info('NameProperties: ' & DllStructGetData($npc, 'NameProperties'))
	Info('Type: ' & DllStructGetData($npc, 'Type'))
	Info('ExtraType: ' & DllStructGetData($npc, 'ExtraType'))
	Info('GadgetID: ' & DllStructGetData($npc, 'GadgetID'))
EndFunc


;~ Return structure informations
Func GetStructInformations($struct, $fieldsCount)
	Local $string = ''
	for $i = 1 To $fieldsCount
		$string &= DllStructGetData($struct, $i) & ';'
	Next
	Return $string
EndFunc


#Region Counting NPCs
;~ Count foes in range of the given agent
Func CountFoesInRangeOfAgent($agent, $range = $RANGE_AREA, $condition = Null)
	Return CountNPCsInRangeOfAgent($agent, $ID_ALLEGIANCE_FOE, $range, $condition)
EndFunc


;~ Count team in range of the given agent
Func CountTeamInRangeOfAgent($agent, $range = $RANGE_AREA, $condition = Null)
	Return CountNPCsInRangeOfAgent($agent, $ID_ALLEGIANCE_TEAM, $range, $condition)
EndFunc


;~ Count foes in range of the given coordinates
Func CountFoesInRangeOfCoords($xCoord = Null, $yCoord = Null, $range = $RANGE_AREA, $condition = Null)
	Return CountNPCsInRangeOfCoords($xCoord, $yCoord, $ID_ALLEGIANCE_FOE, $range, $condition)
EndFunc


;~ Count allies in range of the given coordinates
Func CountAlliesInRangeOfCoords($xCoord = Null, $yCoord = Null, $range = $RANGE_AREA, $condition = Null)
	Return CountNPCsInRangeOfCoords($xCoord, $yCoord, $ID_ALLEGIANCE_NPC, $range, $condition)
EndFunc


;~ Count NPCs in range of the given agent
Func CountNPCsInRangeOfAgent($agent, $npcAllegiance = Null, $range = $RANGE_AREA, $condition = Null)
	Return CountNPCsInRangeOfCoords(DllStructGetData($agent, 'X'), DllStructGetData($agent, 'Y'), $npcAllegiance, $range, $condition)
EndFunc


;~ Count NPCs in range of the given coordinates. If range is Null then all found NPCs are counted, as with infinite range
Func CountNPCsInRangeOfCoords($coordX = Null, $coordY = Null, $npcAllegiance = Null, $range = $RANGE_AREA, $condition = Null)
	;Return UBound(GetNPCsInRangeOfCoords($coordX, $coordY, $npcAllegiance, $range, $condition))
	Local $agents = GetAgentArray($ID_AGENT_TYPE_NPC)
	Local $count = 0

	If $coordX == Null Or $coordY == Null Then
		Local $me = GetMyAgent()
		$coordX = DllStructGetData($me, 'X')
		$coordY = DllStructGetData($me, 'Y')
	EndIf
	For $agent In $agents
		If $npcAllegiance <> Null And DllStructGetData($agent, 'Allegiance') <> $npcAllegiance Then ContinueLoop
		; Range test right after allegiance: it rejects most agents and is cheaper than the function calls below
		If $range < GetDistanceToPoint($agent, $coordX, $coordY) Then ContinueLoop
		If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then ContinueLoop
		If GetIsDead($agent) Then ContinueLoop
		If $MAP_SPIRIT_TYPES[DllStructGetData($agent, 'TypeMap')] <> Null Then ContinueLoop
		If $condition <> Null And $condition($agent) == False Then ContinueLoop
		$count += 1
	Next
	Return $count
EndFunc
#EndRegion Counting NPCs


#Region Getting NPCs
;~ Move such that the whole team is in range
Func GetIntoTeamRange($teamSize = 8, $range = $RANGE_EARSHOT, $maxWait = 50)
	Local $i = 0
	While CountTeamInRangeOfAgent(GetMyAgent(), $range) < $teamSize And $i < $maxWait
		Sleep(250)
		$i += 1
		If IsPlayerDead() Then ExitLoop
	WEnd
EndFunc


;~ Move to the middle of the party team within specified limited timeout
Func MoveToMiddleOfPartyWithTimeout($timeOut)
	Local $me = GetMyAgent()
	Local $timer = TimerInit()
	Local $position = FindMiddleOfParty()
	Move($position[0], $position[1])
	While GetDistanceToPoint($me, $position[0], $position[1]) > $RANGE_ADJACENT And TimerDiff($timer) < $timeOut
		$position = FindMiddleOfParty()
		; The middle was recomputed but never used: follow it if the party moved
		Move($position[0], $position[1])
		RandomSleep(500)
		$me = GetMyAgent()
		If IsPlayerDead() Then ExitLoop
	WEnd
EndFunc


;~ Returns the coordinates in the middle of the party team in 2 elements array
Func FindMiddleOfParty()
	Local $position[] = [0, 0]
	Local $party = GetParty()
	Local $partySize = 0
	Local $me = GetMyAgent()
	Local $ownID = DllStructGetData($me, 'ID')
	For $member In $party
		If GetDistance($me, $member) < $RANGE_SPIRIT And DllStructGetData($member, 'ID') <> $ownID Then
			$position[0] += DllStructGetData($member, 'X')
			$position[1] += DllStructGetData($member, 'Y')
			$partySize += 1
		EndIf
	Next
	; Nobody else in range (solo, all dead or far away): division by zero - stay where we are instead
	If $partySize == 0 Then
		$position[0] = DllStructGetData($me, 'X')
		$position[1] = DllStructGetData($me, 'Y')
		Return $position
	EndIf
	$position[0] = $position[0] / $partySize
	$position[1] = $position[1] / $partySize
	Return $position
EndFunc


;~ Returns the coordinates in the middle of a group of foes nearest to provided position
Func FindMiddleOfFoes($posX, $posY, $range = $RANGE_AREA, $condition = Null)
	Local $position[] = [0, 0]
	Local $nearestFoe = GetNearestEnemyToCoords($posX, $posY)
	Local $foes = GetFoesInRangeOfAgent($nearestFoe, $range)
	Local $count = 0
	For $foe In $foes
		If $condition == Null Or $condition($foe) Then
			$position[0] += DllStructGetData($foe, 'X')
			$position[1] += DllStructGetData($foe, 'Y')
			$count += 1
		EndIf
	Next
	If $count == 0 Then
		Warn('No foes to find middle of.')
		Return $position
	EndIf
	$position[0] = $position[0] / $count
	$position[1] = $position[1] / $count
	Return $position
EndFunc


;~ Get foes in range of the given agent
Func GetFoesInRangeOfAgent($agent, $range = $RANGE_AREA, $condition = Null)
	Return GetNPCsInRangeOfAgent($agent, $ID_ALLEGIANCE_FOE, $range, $condition)
EndFunc


;~ Get foes in range of the given coordinates
Func GetFoesInRangeOfCoords($xCoord = Null, $yCoord = Null, $range = $RANGE_AREA, $condition = Null)
	Return GetNPCsInRangeOfCoords($xCoord, $yCoord, $ID_ALLEGIANCE_FOE, $range, $condition)
EndFunc


;~ Get NPCs in range of the given agent
Func GetNPCsInRangeOfAgent($agent, $npcAllegiance = Null, $range = $RANGE_AREA, $condition = Null)
	Return GetNPCsInRangeOfCoords(DllStructGetData($agent, 'X'), DllStructGetData($agent, 'Y'), $npcAllegiance, $range, $condition)
EndFunc


;~ Get party members in range of the given agent
Func GetPartyInRangeOfAgent($agent, $range = $RANGE_AREA)
	Return GetNPCsInRangeOfCoords(DllStructGetData($agent, 'X'), DllStructGetData($agent, 'Y'), $ID_ALLEGIANCE_TEAM, $range, PartyMemberFilter)
EndFunc


;~ Small helper to filter party members
Func PartyMemberFilter($agent)
	Return BitAND(DllStructGetData($agent, 'TypeMap'), $ID_TYPEMAP_IDLE_ALLY)
EndFunc


;~ Get NPCs in range of the given coordinates. If range is Null then all found NPCs are retuned, as with infinite range
Func GetNPCsInRangeOfCoords($coordX = Null, $coordY = Null, $npcAllegiance = Null, $range = $RANGE_AREA, $condition = Null)
	Local $agents = GetAgentArray($ID_AGENT_TYPE_NPC)
	Local $allAgents[UBound($agents)]
	Local $npcCount = 0

	If $coordX == Null Or $coordY == Null Then
		Local $me = GetMyAgent()
		$coordX = DllStructGetData($me, 'X')
		$coordY = DllStructGetData($me, 'Y')
	EndIf
	For $agent In $agents
		If $npcAllegiance <> Null And DllStructGetData($agent, 'Allegiance') <> $npcAllegiance Then ContinueLoop
		; Range test right after allegiance: it rejects most agents and is cheaper than the function calls below
		If $range < GetDistanceToPoint($agent, $coordX, $coordY) Then ContinueLoop
		If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then ContinueLoop
		If GetIsDead($agent) Then ContinueLoop
		If $MAP_SPIRIT_TYPES[DllStructGetData($agent, 'TypeMap')] <> Null Then ContinueLoop
		If $condition <> Null And $condition($agent) == False Then ContinueLoop
		$allAgents[$npcCount] = $agent
		$npcCount += 1
	Next
	Local $npcAgents[$npcCount]
	For $i = 0 To $npcCount - 1
		$npcAgents[$i] = $allAgents[$i]
	Next
	Return $npcAgents
EndFunc


;~ Get NPC closest to the player and within specified range of the given coordinates. If range is Null then all found NPCs are checked, as with infinite range
Func GetNearestNPCInRangeOfCoords($coordX = Null, $coordY = Null, $npcAllegiance = Null, $range = $RANGE_AREA, $condition = Null)
	Local $me = GetMyAgent()
	Local $agents = GetAgentArray($ID_AGENT_TYPE_NPC)
	Local $smallestDistance = 99999
	Local $nearestAgent = Null

	If $coordX == Null Or $coordY == Null Then
		$coordX = DllStructGetData($me, 'X')
		$coordY = DllStructGetData($me, 'Y')
	EndIf
	For $agent In $agents
		If $npcAllegiance <> Null And DllStructGetData($agent, 'Allegiance') <> $npcAllegiance Then ContinueLoop
		; Range test right after allegiance: it rejects most agents and is cheaper than the function calls below
		If $range < GetDistanceToPoint($agent, $coordX, $coordY) Then ContinueLoop
		If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then ContinueLoop
		If GetIsDead($agent) Then ContinueLoop
		If $MAP_SPIRIT_TYPES[DllStructGetData($agent, 'TypeMap')] <> Null Then ContinueLoop
		If $condition <> Null And $condition($agent) == False Then ContinueLoop
		Local $curDistance = GetDistance($me, $agent)
		If $curDistance < $smallestDistance Then
			$nearestAgent = $agent
			$smallestDistance = $curDistance
		EndIf
	Next
	Return $nearestAgent
EndFunc


;~ Get NPC furthest to the player and within specified range of the given coordinates. If range is Null then all found NPCs are checked, as with infinite range
Func GetFurthestNPCInRangeOfCoords($npcAllegiance = Null, $coordX = Null, $coordY = Null, $range = $RANGE_AREA, $condition = Null)
	Local $me = GetMyAgent()
	Local $agents = GetAgentArray($ID_AGENT_TYPE_NPC)
	Local $furthestDistance = 0
	Local $furthestAgent = Null

	If $coordX == Null Or $coordY == Null Then
		$coordX = DllStructGetData($me, 'X')
		$coordY = DllStructGetData($me, 'Y')
	EndIf
	For $agent In $agents
		If $npcAllegiance <> Null And DllStructGetData($agent, 'Allegiance') <> $npcAllegiance Then ContinueLoop
		; Range test right after allegiance: it rejects most agents and is cheaper than the function calls below
		If $range < GetDistanceToPoint($agent, $coordX, $coordY) Then ContinueLoop
		If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then ContinueLoop
		If GetIsDead($agent) Then ContinueLoop
		If $MAP_SPIRIT_TYPES[DllStructGetData($agent, 'TypeMap')] <> Null Then ContinueLoop
		If $condition <> Null And $condition($agent) == False Then ContinueLoop
		Local $curDistance = GetDistance($me, $agent)
		If $curDistance > $furthestDistance Then
			$furthestAgent = $agent
			$furthestDistance = $curDistance
		EndIf
	Next
	Return $furthestAgent
EndFunc


;~ Returns the highest priority foe around a target agent
Func GetHighestPriorityFoe($targetAgent, $range = $RANGE_SPELLCAST)
	Local Static $mobsPriorityMap = CreateMobsPriorityMap()
	Local $agents = GetFoesInRangeOfAgent(GetMyAgent(), $range)
	Local $highestPriorityTarget = Null
	Local $priorityLevel = 99999
	Local $agentID = DllStructGetData($targetAgent, 'ID')

	For $agent In $agents
		If Not EnemyAgentFilter($agent) Then ContinueLoop
		; This gets all mobs in fight, but also mobs that just used a skill, it is not completely perfect
		; TypeMap == 0 is only when foe is idle, not casting and not fighting, also prioritized for surprise attack
		; If DllStructGetData($agent, 'TypeMap') == 0 Then ContinueLoop
		If DllStructGetData($agent, 'ID') == $agentID Then ContinueLoop
		Local $distance = GetDistance($targetAgent, $agent)
		If $distance < $range Then
			Local $priority = $mobsPriorityMap[DllStructGetData($agent, 'ModelID')]
			; map returns Null for all other mobs that do not exist in map
			If ($priority == Null) Then
				If $highestPriorityTarget == Null Then $highestPriorityTarget = $agent
				ContinueLoop
			EndIf
			If ($priority == 0) Then Return $agent
			If ($priority < $priorityLevel) Then
				$highestPriorityTarget = $agent
				$priorityLevel = $priority
			EndIf
		EndIf
	Next
	Return $highestPriorityTarget
EndFunc
#EndRegion Getting NPCs
#EndRegion NPCs


#Region Agents
;~ Is agent in range of coordinates
Func IsAgentInRange($agent, $X, $Y, $range)
	If GetDistanceToPoint($agent, $X, $Y) < $range Then Return True
	Return False
EndFunc


;~ Returns the nearest signpost to an agent. Caution, chest can also be matched as static object agent
Func GetNearestSignpostToAgent($agent, $range = $RANGE_COMPASS)
	Return GetNearestAgentToAgent($agent, $ID_AGENT_TYPE_STATIC, $range)
EndFunc


;~ Returns the nearest NPC to an agent.
Func GetNearestNPCToAgent($agent, $range = $RANGE_COMPASS)
	Return GetNearestAgentToAgent($agent, $ID_AGENT_TYPE_NPC, $range, NPCAgentFilter)
EndFunc


;~ Return True if an agent is an NPC, False otherwise
Func NPCAgentFilter($agent)
	If DllStructGetData($agent, 'Allegiance') <> $ID_ALLEGIANCE_NPC Then Return False
	If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then Return False
	If GetIsDead($agent) Then Return False
	Return True
EndFunc


;~ Returns the nearest enemy to an agent.
Func GetNearestEnemyToAgent($agent, $range = $RANGE_COMPASS)
	Return GetNearestAgentToAgent($agent, $ID_AGENT_TYPE_NPC, $range, EnemyAgentFilter)
EndFunc


;~ Return True if an agent is an enemy, False otherwise
Func EnemyAgentFilter($agent)
	If DllStructGetData($agent, 'Allegiance') <> $ID_ALLEGIANCE_FOE Then Return False
	If IsNearlyEqual(DllStructGetData($agent, 'HealthPercent'), 0) Then Return False
	If GetIsDead($agent) Then Return False
	If DllStructGetData($agent, 'TypeMap') == $ID_TYPEMAP_IDLE_MINION Then Return False
	Return True
EndFunc


;~ Return True if an agent is a player, False otherwise
Func IsPlayer($agent)
	If DllStructGetData($agent, 'TypeMap') == $ID_TYPEMAP_IDLE_MINION Then Return False
	If DllStructGetData($agent, 'LoginNumber') <= 0 Then Return False
	Return True
EndFunc


;~ Returns the nearest agent to specified target agent. $agentFilter is a function which returns True for the agents that should be considered, False for those to skip
Func GetNearestAgentToAgent($targetAgent, $agentType = $ID_AGENT_TYPE_NPC, $range = $RANGE_COMPASS, $agentFilter = Null)
	Local $nearestAgent = Null, $distance = Null, $nearestDistance = 100000000
	Local $agents = GetAgentArray($agentType)
	Local $targetAgentID = DllStructGetData($targetAgent, 'ID')
	Local $ownID = GetMyID()

	For $agent In $agents
		If DllStructGetData($agent, 'ID') == $targetAgentID Then ContinueLoop
		If DllStructGetData($agent, 'ID') == $ownID Then ContinueLoop
		If $agentFilter <> Null And Not $agentFilter($agent) Then ContinueLoop
		$distance = GetDistance($targetAgent, $agent)
		If $distance > $range Then ContinueLoop
		If $distance < $nearestDistance Then
			$nearestAgent = $agent
			$nearestDistance = $distance
		EndIf
	Next

	; GetDistance/GetDistanceToPoint already return a real distance (the extra Sqrt was wrong), and @extended only
	; survives the function return when it is set in the Return statement itself
	Return SetExtended(Round($nearestDistance), $nearestAgent)
EndFunc


;~ Returns the nearest agent to specified target agent. $agentFilter is a function which returns True for the agents that should be considered, False for those to skip
Func GetFurthestAgentToAgent($targetAgent, $agentType = $ID_AGENT_TYPE_NPC, $range = $RANGE_COMPASS, $agentFilter = Null)
	Local $furthestAgent = Null, $distance = Null, $furthestDistance = -1
	Local $agents = GetAgentArray($agentType)
	Local $targetAgentID = DllStructGetData($targetAgent, 'ID')
	Local $ownID = GetMyID()

	For $agent In $agents
		If DllStructGetData($agent, 'ID') == $targetAgentID Then ContinueLoop
		If DllStructGetData($agent, 'ID') == $ownID Then ContinueLoop
		If $agentFilter <> Null And Not $agentFilter($agent) Then ContinueLoop
		$distance = GetDistance($targetAgent, $agent)
		If $distance > $range Then ContinueLoop
		If $distance > $furthestDistance Then
			$furthestAgent = $agent
			$furthestDistance = $distance
		EndIf
	Next

	; GetDistance already returns a real distance (the extra Sqrt was wrong, Sqrt(-1) when nothing found), and @extended
	; only survives the function return when it is set in the Return statement itself
	Return SetExtended(Round($furthestDistance), $furthestAgent)
EndFunc


;~ Returns the nearest item to an agent.
Func GetNearestItemToAgent($agent, $canPickUp = True)
	If $canPickUp Then
		Return GetNearestAgentToAgent($agent, $ID_AGENT_TYPE_ITEM, $RANGE_COMPASS, GetCanPickUp)
	Else
		Return GetNearestAgentToAgent($agent, $ID_AGENT_TYPE_ITEM)
	EndIf
EndFunc


;~ Returns the nearest signpost to a set of coordinates. Caution, chest can also be matched as static object agent
Func GetNearestSignpostToCoords($X, $Y)
	Return GetNearestAgentToCoords($X, $Y, $ID_AGENT_TYPE_STATIC)
EndFunc


;~ Returns the nearest NPC to a set of coordinates.
Func GetNearestNPCToCoords($X, $Y)
	Return GetNearestAgentToCoords($X, $Y, $ID_AGENT_TYPE_NPC, NPCAgentFilter)
EndFunc


;~ Returns the nearest enemy to coordinates
Func GetNearestEnemyToCoords($X, $Y)
	Return GetNearestAgentToCoords($X, $Y, $ID_AGENT_TYPE_NPC, EnemyAgentFilter)
EndFunc


;~ Returns the nearest agent to a set of coordinates.
Func GetNearestAgentToCoords($X, $Y, $agentType = 0, $agentFilter = Null)
	; Null (not '') when nothing is found, like the other GetNearest* functions
	Local $nearestAgent = Null, $nearestDistance = 100000000
	Local $distance
	Local $agents = GetAgentArray($agentType)
	Local $ownID = GetMyID()

	For $agent In $agents
		If DllStructGetData($agent, 'ID') == $ownID Then ContinueLoop
		If $agentFilter <> Null And Not $agentFilter($agent) Then ContinueLoop
		$distance = GetDistanceToPoint($agent, $X, $Y)
		If $distance < $nearestDistance Then
			$nearestAgent = $agent
			$nearestDistance = $distance
		EndIf
	Next

	; GetDistance/GetDistanceToPoint already return a real distance (the extra Sqrt was wrong), and @extended only
	; survives the function return when it is set in the Return statement itself
	Return SetExtended(Round($nearestDistance), $nearestAgent)
EndFunc


;~ Returns agent corresponding to the given unique Model ID that specify every object in game, e.g. NPC (can be accessed with GWToolbox).
;~ There can be multiple same agents, e.g. NPCs in map that have same ModelID but different agent IDs. Each agent in map is assigned unique temporary agentID
Func GetAgentByModelID($modelID)
	Local $agents = GetAgentArray()
	For $agent In $agents
		If DllStructGetData($agent, 'ModelID') == $modelID Then Return $agent
	Next
	Return Null
EndFunc
#EndRegion Agents


#Region AgentInfo
;~ Tests if an agent is alive NPC, like player, party members, allies, foes.
Func IsNPCAgentType($agent)
	Return DllStructGetData($agent, 'Type') = $ID_AGENT_TYPE_NPC
EndFunc


;~ Tests if an agent is a signpost/chest/etc.
Func IsStaticAgentType($agent)
	Return DllStructGetData($agent, 'Type') = $ID_AGENT_TYPE_STATIC
EndFunc


;~ Tests if an agent is an item.
Func IsItemAgentType($agent)
	Return DllStructGetData($agent, 'Type') = $ID_AGENT_TYPE_ITEM
EndFunc


;~ Tests if an agent is mine (ie: either the character or one of his heroes)
Func IsMine($agent)
	Return DllStructGetData($agent, 'MaxEnergy') > 0
EndFunc


;~ Returns energy of an agent. (Only self/heroes)
;~ If no agent is provided then returning current energy of player
;~ Provided agent parameter should be a struct, not numerical agent ID
Func GetEnergy($agent = Null)
	If $agent == Null Then $agent = GetMyAgent()
	Return DllStructGetData($agent, 'EnergyPercent') * DllStructGetData($agent, 'MaxEnergy')
EndFunc


;~ Returns health of an agent. (Must have caused numerical change in health)
;~ If no agent is provided then returning current health of player
;~ Provided agent parameter should be a struct, not numerical agent ID
Func GetHealth($agent = Null)
	If $agent == Null Then $agent = GetMyAgent()
	Return DllStructGetData($agent, 'HealthPercent') * DllStructGetData($agent, 'MaxHealth')
EndFunc


;~ Tests if an agent is moving.
Func GetIsMoving($agent)
	Return DllStructGetData($agent, 'MoveX') <> 0 Or DllStructGetData($agent, 'MoveY') <> 0
EndFunc


;~ Tests if player is moving.
Func IsPlayerMoving()
	Local $me = GetMyAgent()
	Return DllStructGetData($me, 'MoveX') <> 0 Or DllStructGetData($me, 'MoveY') <> 0
EndFunc


;~ Tests if an agent is knocked down.
Func GetIsKnocked($agent)
	Return DllStructGetData($agent, 'ModelState') = 0x450
EndFunc


;~ Tests if an agent is attacking.
Func GetIsAttacking($agent)
	Switch DllStructGetData($agent, 'ModelState')
		Case 0x60, 0x440, 0x460
			Return True
	EndSwitch
	Return False
EndFunc


;~ Tests if an agent is casting.
Func GetIsCasting($agent)
	Return DllStructGetData($agent, 'Skill') <> 0
EndFunc


;~ Tests if an agent is bleeding.
Func GetIsBleeding($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0001) > 0
EndFunc


;~ Tests if an agent has a condition.
Func GetHasCondition($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0002) > 0
EndFunc


;~ Tests if an agent is dead.
Func GetIsDead($agent)
	; nonexisting agents are considered dead (not alive), and recently deceased agents become Null too, therefore returning True
	If $agent == Null Then Return True
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0010) > 0
EndFunc

;~ Tests if an agent has a deep wound.
Func GetHasDeepWound($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0020) > 0
EndFunc


;~ Tests if an agent is poisoned.
Func GetIsPoisoned($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0040) > 0
EndFunc


;~ Tests if an agent is enchanted.
Func GetIsEnchanted($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0080) > 0
EndFunc


;~ Tests if an agent has a degen hex.
Func GetHasDegenHex($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0400) > 0
EndFunc


;~ Tests if an agent is hexed.
Func GetHasHex($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x0800) > 0
EndFunc


;~ Tests if an agent has a weapon spell.
Func GetHasWeaponSpell($agent)
	Return BitAND(DllStructGetData($agent, 'Effects'), 0x8000) > 0
EndFunc


;~ Tests if an agent is a boss.
Func GetIsBoss($agent)
	Return BitAND(DllStructGetData($agent, 'TypeMap'), 0x400) > 0
EndFunc


;~ Tests if an agent is not a boss.
Func GetIsNotBoss($agent)
	Return BitAND(DllStructGetData($agent, 'TypeMap'), 0x400) == 0
EndFunc
#EndRegion AgentInfo


;~ Create a map containing foes and their priority level
Func CreateMobsPriorityMap()
	; Priority map : 0 highest kill priority, bigger numbers mean lesser priority
	Local $priorityMap[]
	Local $voltaicMobs =				[	$ID_STONE_SUMMIT_DEFENDER,	$ID_STONE_SUMMIT_PRIEST,		$ID_MODNIIR_PRIEST,			$ID_STONE_SUMMIT_SUMMONER,		$ID_STONE_SUMMIT_WARDER, _
											$ID_STONE_SUMMIT_DOMINATOR,	$ID_STONE_SUMMIT_BLASPHEMER,	$ID_STONE_SUMMIT_DREAMER,	$ID_STONE_SUMMIT_CONTAMINATOR,	$ID_STONE_SUMMIT_ZEALOT]
	Local $voltaicMobsPriorities =		[	0,							0,								0,							1,								2, _
											2,							2,								2,							2,								2]
	AddToMapFromArrays($priorityMap, $voltaicMobs, $voltaicMobsPriorities)
	Local $gemstonesMobs =				[	$ID_TORTUREWEB_DRYDER,	$ID_RAGE_TITAN,	$ID_MARGONITE_ANUR_KI,	$ID_MARGONITE_ANUR_SU,	$ID_MARGONITE_ANUR_KAYA,	$ID_GREATER_DREAM_RIDER,	$ID_HEART_TORMENTOR,	$ID_WATER_TORMENTOR]
	Local $gemstonesMobsPriorities =	[	0,						1,				2,						3,						4,							5,							6,						7]
	AddToMapFromArrays($priorityMap, $gemstonesMobs, $gemstonesMobsPriorities)
	Local $warSupplyMobs =				[	$ID_WHITE_MANTLE_SAVANT_1,		$ID_WHITE_MANTLE_SAVANT_2,		$ID_WHITE_MANTLE_SAVANT_3,		$ID_WHITE_MANTLE_ADHERENT_1,	$ID_WHITE_MANTLE_ADHERENT_2, _
											$ID_WHITE_MANTLE_ADHERENT_3,	$ID_WHITE_MANTLE_ADHERENT_4,	$ID_WHITE_MANTLE_ADHERENT_5,	$ID_WHITE_MANTLE_PRIEST_1,		$ID_WHITE_MANTLE_PRIEST_2, _
											$ID_WHITE_MANTLE_PRIEST_3,		$ID_WHITE_MANTLE_PRIEST_4,		$ID_WHITE_MANTLE_RITUALIST_1,	$ID_WHITE_MANTLE_RITUALIST_2,	$ID_WHITE_MANTLE_RITUALIST_3, _
											$ID_WHITE_MANTLE_RITUALIST_4,	$ID_WHITE_MANTLE_RITUALIST_5,	$ID_WHITE_MANTLE_RITUALIST_6,	$ID_WHITE_MANTLE_RITUALIST_7,	$ID_WHITE_MANTLE_RITUALIST_8, _
											$ID_WHITE_MANTLE_RITUALIST_9,	$ID_WHITE_MANTLE_RITUALIST_10,	$ID_WHITE_MANTLE_RITUALIST_11,	$ID_WHITE_MANTLE_ABBOT_1,		$ID_WHITE_MANTLE_ABBOT_2, _
											$ID_WHITE_MANTLE_ABBOT_3,		$ID_WHITE_MANTLE_SYCOPHANT_1,	$ID_WHITE_MANTLE_SYCOPHANT_2,	$ID_WHITE_MANTLE_SYCOPHANT_3,	$ID_WHITE_MANTLE_SYCOPHANT_4, _
											$ID_WHITE_MANTLE_SYCOPHANT_5,	$ID_WHITE_MANTLE_SYCOPHANT_6,	$ID_WHITE_MANTLE_FANATIC_1,		$ID_WHITE_MANTLE_FANATIC_2,		$ID_WHITE_MANTLE_FANATIC_3, _
											$ID_WHITE_MANTLE_FANATIC_4]
	Local $warSupplyMobsPriorities =	[	0,								0,								0,								0,								0, _
											0,								0,								0,								1,								1, _
											1,								1,								2,								2,								2, _
											2,								2,								2,								2,								2, _
											2,								2,								2,								3,								3, _
											3,								4,								4,								4,								4, _
											4,								4,								5,								5,								5, _
											5]
	AddToMapFromArrays($priorityMap, $warSupplyMobs, $warSupplyMobsPriorities)
	Local $ldoaMobs =				[	$ID_BANDIT_RAIDER,	$ID_BANDIT_FIRESTARTER]
	Local $ldoaMobsPriorities =		[	0,					1]
	AddToMapFromArrays($priorityMap, $ldoaMobs, $ldoaMobsPriorities)
	Local $underWorldMobs =				[	$ID_KEEPER_OF_SOULS,			$ID_BANISHED_DREAM_RIDER,		$ID_SKELETON_OF_DHUUM,			$ID_TERRORWEB_DRYDER,			$ID_SMITE_CRAWLER, _
											$ID_TERRORWEB_DRYDER_SILVER,	$ID_MINDBLADE_SPECTRE,			$ID_BLADED_AATXE,				$ID_VENGEFUL_AATXE]
	Local $underWorldMobsPriorities =	[	0,								1,								2,								3,								3, _
											4,								4,								4,								100]
	AddToMapFromArrays($priorityMap, $underWorldMobs, $underWorldMobsPriorities)
	Return $priorityMap
EndFunc
