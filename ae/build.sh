#!/usr/bin/env bash
# Build Low Water (the Aether port): aether-ui for the window, menus and HUD
# text, ae3d for the 3D view drawn into the window's GPU view.
#
#   ./build.sh                      -> build/low-water
#   ./build.sh proto/proto.ae proto -> build/proto
#
# `import ui` brings aether-ui's native backend itself (its module.ae names the
# sources, frameworks and pkg-config); the driver is linked with
# -DAETHER_UI_WITH_DRIVER, which the specs need. ae3d and aether-ui are sibling checkouts: AE3D_ROOT and AETHER_UI_ROOT
# override where they are (default ../../ae3d, a lab lane's sibling, else ~/scm/ae3d;
# and ../aether-ui of it).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# On a lab lane (aelane) the three checkouts are siblings: <root>/low-water,
# <root>/ae3d and <root>/aether-ui.
ROOT="${AE3D_ROOT:-$HERE/../../ae3d}"
[ -d "$ROOT" ] || ROOT="$HERE/../../../scm/ae3d"
[ -d "$ROOT" ] || ROOT="$HOME/scm/ae3d"
ROOT="$(cd "$ROOT" && pwd)"
UI_ROOT="${AETHER_UI_ROOT:-$ROOT/../aether-ui}"
UI_ROOT="$(cd "$UI_ROOT" && pwd)"
SOURCE="$(cd "$(dirname "${1:-$HERE/src/main.ae}")" && pwd)/$(basename "${1:-$HERE/src/main.ae}")"
NAME="$(basename "${2:-low-water}")"
OUT="$HERE/build/$NAME"
GEN="$HERE/build/$NAME.c"
OBJ_DIR="$ROOT/build/obj"

mkdir -p "$HERE/build" "$OBJ_DIR"
cd "$ROOT"

CC="${CC:-cc}"
CFLAGS="${CFLAGS:--O2}"
WARN="-Wall -Wextra"
ae_cflags() { ae cflags "$@" --cc "$CC" 2>/dev/null || ae cflags "$@" 2>/dev/null || true; }
AETHER_CFLAGS="$(ae_cflags)"
AETHER_LIBS="$(ae_cflags --libs)"
AETHER_COMPILE_FLAGS="$(ae_cflags --cflags)"
case " $AETHER_COMPILE_FLAGS " in *" -fwrapv "*) ;; *) AETHER_COMPILE_FLAGS="$AETHER_COMPILE_FLAGS -fwrapv" ;; esac

. "$ROOT/scripts/native.sh"
ae3d_glfw_flags
ae3d_vulkan_flags
FP_FLAGS="$(ae3d_fp_flags)"
. "$ROOT/scripts/platform.sh"
PIC="$(ae3d_native_pic_flag)"

case "$(uname -s)" in
    Darwin)
        UI_FLAGS="-fobjc-arc -DAETHER_UI_WITH_DRIVER"
        PLATFORM_LIBS="-framework AppKit -framework Foundation -framework QuartzCore -framework CoreText -framework ImageIO -framework Cocoa -framework IOKit -framework CoreVideo -framework Metal -framework OpenGL"
        ;;
    Linux|FreeBSD)
        UI_FLAGS="-DAETHER_UI_WITH_DRIVER $(pkg-config --cflags gtk4) $(pkg-config --cflags epoxy 2>/dev/null) -Wno-deprecated-declarations"
        PLATFORM_LIBS="$(pkg-config --libs gtk4) $(pkg-config --libs epoxy 2>/dev/null) -ldl -lm -lpthread"
        ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT)
        UI_FLAGS="-DAETHER_UI_WITH_DRIVER"
        PLATFORM_LIBS="-luser32 -lgdi32 -lgdiplus -lmsimg32 -lcomctl32 -lcomdlg32 -lshell32 -lole32 -loleaut32 -luuid -loleacc -ldwmapi -luxtheme -lopengl32 -lws2_32 -lbcrypt -lwinmm -lm"
        ;;
esac

AEPHYSICS="$ROOT/deps/aephysics"
NATIVE_SOURCES="$(ae3d_native_sources "$OBJ_DIR" "$AEPHYSICS")"
AETHER_COMPILE_FLAGS="$AETHER_COMPILE_FLAGS -I$AEPHYSICS/aephysics/native"
newest_header=""
for header in native/*.h native/*/*.h; do
    if [ -z "$newest_header" ] || [ "$header" -nt "$newest_header" ]; then newest_header="$header"; fi
done
for src in $NATIVE_SOURCES; do
    base="$(basename "$src")"; obj="$OBJ_DIR/${base%.*}.o"
    extra="$(ae3d_native_extra_flags "$src")"; compiler="$(ae3d_native_compiler "$CC" "$src")"
    if [ ! -f "$obj" ] || [ "$src" -nt "$obj" ] || [ "$newest_header" -nt "$obj" ]; then
        "$compiler" -c $CFLAGS $FP_FLAGS $WARN $PIC $extra $GLFW_CFLAGS $VULKAN_CFLAGS "$src" -o "$obj"
    fi
done
ae3d_native_build "$CC" "$OBJ_DIR" "$CFLAGS" "$GLFW_LIBS"
ae3d_runtime_build "$CC" "$AETHER_LIBS"

# The game's own modules (lowwater.*) beside ae3d.* (src/), ui and vg.*
# (aether-ui), ae2d.* (the submodule aether-ui's vg draws with:
# git submodule update --init in aether-ui) and aephysics.*.
export AETHER_LIB_DIR="$HERE/src:$ROOT/src:$UI_ROOT:$UI_ROOT/deps/ae2d:$AEPHYSICS"
started=$SECONDS
aetherc "$SOURCE" "$GEN"
aetherc_seconds=$((SECONDS - started))
AETHER_SOURCES="$(ae3d_program_sources "$GEN" "$ROOT")"
PROGRAM_INCLUDES="$(ae3d_program_includes "$GEN")"
PROGRAM_OBJ_DIR="$HERE/build/obj/$NAME"
mkdir -p "$PROGRAM_OBJ_DIR"
PROGRAM_OBJECTS=""
started=$SECONDS
for src in "$GEN" $AETHER_SOURCES; do
    base="$(basename "$src")"; obj="$PROGRAM_OBJ_DIR/${base%.*}.o"
    # A source may #include another beside it (aether-ui's control.c takes in
    # the driver), so anything newer next to it rebuilds it too.
    if [ "$src" != "$GEN" ] && [ -f "$obj" ] && [ "$obj" -nt "$src" ] &&
       [ -z "$(find "$(dirname "$src")" -maxdepth 1 -name '*.[chm]' -newer "$obj")" ]; then
        PROGRAM_OBJECTS="$PROGRAM_OBJECTS $obj"; continue
    fi
    "$CC" -c $CFLAGS $FP_FLAGS $VULKAN_CFLAGS $UI_FLAGS $AETHER_COMPILE_FLAGS $PROGRAM_INCLUDES "$src" -o "$obj"
    PROGRAM_OBJECTS="$PROGRAM_OBJECTS $obj"
done
cc_seconds=$((SECONDS - started))
"$CC" $CFLAGS $UI_FLAGS $PROGRAM_OBJECTS $(ae3d_native_link_flags) $GLFW_LIBS \
    $AETHER_COMPILE_FLAGS $(ae3d_runtime_link_flags "$AETHER_LIBS") $(ae3d_program_flags) $PLATFORM_LIBS \
    -o "$OUT"
echo "built: $OUT (aetherc ${aetherc_seconds}s, cc ${cc_seconds}s)"
# The engine's library is found beside the program (@rpath / $ORIGIN), and
# on Windows the Aether runtime's DLL too, which the loader looks for there.
for lib in "$ROOT"/build/libae3d_native.* "$ROOT"/build/ae3d_native.dll "$ROOT"/build/aether_runtime.dll; do
    [ -f "$lib" ] && cp -f "$lib" "$HERE/build/"
done
true
