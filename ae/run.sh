#!/usr/bin/env bash
# Run one of the port's headless programs with `ae run`, its modules on the path.
#   ./run.sh sim [mission]     the autopilot's route (tools/sim.ae)
#   ./run.sh check             the rules' checks (tests/check.ae)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
what="${1:?usage: run.sh sim|check|sim_human [args]}"; shift
case "$what" in
    check*) src="$HERE/tests/$what.ae" ;;
    *) src="$HERE/tools/$what.ae" ;;
esac
cd "$HERE"
AETHER_LIB_DIR="$HERE/src" exec ae run "$src" "$@"
