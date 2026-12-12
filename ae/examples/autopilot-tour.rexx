/* The autopilot plays the whole campaign, and the script keeps the books:
   each sector's time and the health left at its hatch.
   Exits 1 if any mission is lost.

   Rexx substitutes a variable's value into a compound's tail, so a variable
   named like a property (name, time) would change what mission.name reads:
   the variables here (here, began) are named apart from the properties. */
LET lost = 0
DO mission OVER LW_MISSIONS()
  SAY mission.number mission.name '(' || mission.sectors 'sectors)'
  CALL LW_START mission.number
  LET st = LW_STATE()
  DO WHILE st.status = 'playing'
    LET here = st.sectorName
    LET began = st.time
    CALL LW_AUTOPILOT 60000, 'sector'
    LET st = LW_STATE()
    SAY '  ' || LEFT(here, 22) RIGHT(MATH_ROUND(st.time - began, 1), 5) || 's  health' st.health
  END
  SAY '  ' || UPPER(st.status) 'with' st.hits 'hits from' st.shots 'shots'
  IF st.status <> 'won' THEN LET lost = lost + 1
END
EXIT lost > 0
