#!/usr/bin/env bash
# Run every example RexxAE script (examples/*.rexx) through the script runner;
# each exits non-zero when what it checks is wrong.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failed=0
for script in "$HERE"/examples/*.rexx; do
    if "$HERE/run.sh" script "$script" >/dev/null; then
        echo "ok   $(basename "$script")"
    else
        echo "FAIL $(basename "$script") (exit $?)"
        failed=$((failed + 1))
    fi
done
exit "$failed"
