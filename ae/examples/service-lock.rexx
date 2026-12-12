/* Play the opening sector by hand, as a player would: walk to the floodgate
   control and open it, take the carbine, shoot whatever is in sight, then
   leave by the hatch. Each EXIT code names the step that went wrong. */
SAY LW_START(1)
LET p = LW_PLACES()

IF LW_GOTO(p.panel.x, p.panel.z) = false THEN EXIT 10
IF LW_PRESS('use') <> 'gate' THEN EXIT 11
IF LW_WEAPON(2) <> 'burst carbine' THEN EXIT 12

LET bursts = 0
LET st = LW_STATE()
DO WHILE st.holding > 0 & st.status = 'playing' & bursts < 200
  LET target = 0
  DO m OVER LW_MACHINES()
    IF target = 0 & LW_SIGHT(m.number) THEN target = m.number
  END
  IF target > 0 THEN DO
    CALL LW_AIM target
    CALL LW_PRESS 'fire', 6
    LET bursts = bursts + 1
  END
  ELSE CALL LW_WAIT 6
  LET st = LW_STATE()
  IF st.loaded = 0 THEN CALL LW_PRESS 'reload', 90
END
IF st.holding > 0 THEN EXIT 13
SAY 'Both machines down:' st.hits 'hits from' st.shots 'shots, health' st.health

IF LW_GOTO(p.exit.x, p.exit.z) = false THEN EXIT 14
IF LW_PRESS('use') <> 'evacuation' THEN EXIT 15
CALL LW_WAIT 120
LET st = LW_STATE()
IF st.sector <> 2 THEN EXIT 16
SAY 'Through the hatch into' st.sectorName
LET seen = LW_EVENTS()
SAY 'Crits:' seen.Crit '  machine deaths:' seen.MachineDeath
EXIT 0
