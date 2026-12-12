#!/usr/bin/env bash
# Run one of the port's headless programs with `ae run`, its modules on the path.
#   ./run.sh sim [mission]     the autopilot's route (tools/sim.ae)
#   ./run.sh check             the rules' checks (tests/check.ae)
#   ./run.sh script x.rexx     a RexxAE script driving the game (tools/script.ae)
#
# The script runner embeds RexxAE (github.com/aether-lang-dev/RexxAE), a sibling
# checkout: REXXAE_ROOT overrides where it is (default ../../RexxAE, else
# ~/scm/RexxAE).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
what="${1:?usage: run.sh sim|check|sim_human|script [args]}"; shift
if [ "$what" = script ]; then
    REXX="${REXXAE_ROOT:-$HERE/../../RexxAE}"
    [ -d "$REXX" ] || REXX="$HOME/scm/RexxAE"
    REXX="$(cd "$REXX" && pwd)"
    case "$(uname -s)" in Darwin) lib=librexxae.dylib ;; *) lib=librexxae.so ;; esac
    mkdir -p "$HERE/build/rexxae"
    (cd "$REXX" && ae build --emit=lib src/engine.ae -o "$HERE/build/rexxae/$lib" >/dev/null)
    (cd "$HERE" && AETHER_LIB_DIR="$HERE/src" ae build tools/script.ae --lib build/rexxae \
        -o build/low-water-script >/dev/null)
    exec "$HERE/build/low-water-script" "$@"
fi
case "$what" in
    check*) src="$HERE/tests/$what.ae" ;;
    *) src="$HERE/tools/$what.ae" ;;
esac
cd "$HERE"
AETHER_LIB_DIR="$HERE/src" exec ae run "$src" "$@"
