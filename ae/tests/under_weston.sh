#!/usr/bin/env bash
# Run a command under a private headless weston that draws on the GPU, so a
# GTK program gets OpenGL on the machine's own GPU with no desktop:
#
#   AETHER_UI_HEADLESS= ./tests/under_weston.sh ./tests/run_specs.sh
#   ./tests/under_weston.sh ./build/low-water --smoke
#
# Under AETHER_UI_HEADLESS GTK never maps the window, so its GL area is never
# realized and the sector view is never made: show the window instead (it is
# on weston's own screen). Xvfb works too but gives llvmpipe, at a frame
# every few seconds -- too slow for the specs.
set -euo pipefail
export XDG_RUNTIME_DIR="$(mktemp -d)"
chmod 700 "$XDG_RUNTIME_DIR"
weston --backend=headless --renderer=gl --socket=wl-low-water --width=1600 --height=1000 \
    >"$XDG_RUNTIME_DIR/weston.log" 2>&1 &
WESTON=$!
trap 'kill $WESTON 2>/dev/null || true; rm -rf "$XDG_RUNTIME_DIR"' EXIT
for _ in $(seq 1 50); do
    [ -S "$XDG_RUNTIME_DIR/wl-low-water" ] && break
    sleep 0.1
done
export WAYLAND_DISPLAY=wl-low-water GDK_BACKEND=wayland
unset DISPLAY
"$@"
