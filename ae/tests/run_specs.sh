#!/usr/bin/env bash
# Run the AetherUIDriver specs against the real game: start it on a port with
# fresh progress and no sound device, headless (no window on the desktop;
# AETHER_UI_HEADLESS= to show it), wait for the driver, run each spec,
# stop the game. AETHER_UI_ROOT points at the aether-ui checkout (its
# tests/lib/uidriver.ae is the driver's client).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# On a lab lane (aelane) aether-ui is a sibling of the low-water checkout.
UI_ROOT="${AETHER_UI_ROOT:-$HERE/../../aether-ui}"
[ -d "$UI_ROOT" ] || UI_ROOT="$HOME/scm/aether-ui"
PORT="${PORT:-$((20000 + RANDOM % 20000))}"
[ -x "$HERE/build/low-water" ] || "$HERE/build.sh"
DATA="$(mktemp -d)"
LOG="$DATA/game.log"
export AETHER_UI_HEADLESS="${AETHER_UI_HEADLESS-1}"
XDG_DATA_HOME="$DATA" LOW_WATER_SILENT=1 AETHER_UI_TEST_PORT="$PORT" "$HERE/build/low-water" >"$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true' EXIT
for _ in $(seq 1 100); do
    grep -q "AetherUIDriver: listening" "$LOG" && break
    sleep 0.2
done
status=0
for spec in "$HERE"/tests/driver/spec_*.ae; do
    echo "== $(basename "$spec")"
    (cd "$(dirname "$spec")" && AETHER_UI_TEST_PORT="$PORT" AETHER_LIB_DIR="$UI_ROOT/tests/lib" ae run "$(basename "$spec")") || status=1
done
exit $status
