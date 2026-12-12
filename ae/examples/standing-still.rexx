/* How long can a runner stand still in each sector before the water or the
   machines end the run? A survey of every sector of the campaign, by its
   own rules, with nothing pressed. */
DO mission OVER LW_MISSIONS()
  SAY mission.number mission.name
  DO sector = 1 TO mission.sectors
    CALL LW_START mission.number
    IF sector > 1 THEN CALL LW_SECTOR sector
    LET st = LW_STATE()
    LET here = st.sectorName
    LET frames = LW_WAIT(60 * 180)
    LET st = LW_STATE()
    LET seen = LW_EVENTS()
    LET cause = 'still standing'
    IF st.status = 'lost' THEN DO
      LET cause = 'machines'
      IF st.headUnder THEN LET cause = 'drowned'
    END
    LET lasted = RIGHT(MATH_ROUND(frames / 60, 1), 6) || 's'
    SAY '  ' || LEFT(here, 22) lasted LEFT(cause, 15) 'flood' MATH_ROUND(st.flood, 2) || 'm  health' st.health
  END
END
EXIT 0
