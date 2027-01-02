# Low Water, in Aether

A port of Low Water (the Common Lisp game in the parent directory, at commit
`d20268a`, release 1.2.2) to [Aether](https://github.com/aether-lang-dev/aether):
[ae3d](https://github.com/aether-lang-dev/ae3d) draws the sectors, and
[aether-ui](https://github.com/aether-lang-dev/aether-ui) gives the window, the
screens and the HUD's words, so [AetherUIDriver](../../../scm/aether-ui/docs)
can drive and read a run the way a player sees it. The Lisp original is
unchanged and is the reference. GPL-3.0-or-later, as the original; each file
keeps Anthony Green's copyright.

## Screenshots

The title screen, and the first moments of three sectors, taken through
AetherUIDriver's `/screenshot` while the game ran in its window (OpenGL on
CachyOS, GTK 4.24 under a headless weston, 1280x720 less the driver's banner):

<p align="center">
  <img src="docs/screenshots/title.png" width="640" alt="The title screen: LOW WATER over the flooded service lock, the controls listed, version 1.2.2">
</p>

| | |
|---|---|
| ![Mission 1, sector 1, Service Lock: a hazard-striped lock gate, the sidearm in hand, water and integrity bars](docs/screenshots/service-lock.png) | ![Mission 3, sector 3, Pylon Walk: rain across the storm deck at night, the pylon gate ahead](docs/screenshots/pylon-walk.png) |
| **Service Lock** (Intake Station): drain the intake | **Pylon Walk** (Storm Deck): rain, at night |
| ![Mission 4, sector 5, Control Core: racks of blinking servers in violet light, a laser across the floor](docs/screenshots/control-core.png) | ![The gallery's render of the Valve Gallery, Tidal Locks: a raised platform under amber lamps](docs/screenshots/gallery-valve-gallery.png) |
| **Control Core**: the core chamber | **Valve Gallery** (Tidal Locks), from `tools/gallery.ae` |

`./build.sh tools/gallery.ae gallery && ./build/gallery build/shots` renders
every one of the 21 sectors offscreen the same way.

## Layout

| | |
|---|---|
| `src/lowwater/world` | boxes, machines, sectors, missions, and the DSL a campaign is written in |
| `src/lowwater/levels` | the campaign: 4 missions, 21 sectors |
| `src/lowwater/game` | the rules (`game.lisp`): the runner, seven machine kinds, weapons, water, locks, waves, the finale, checkpoints |
| `src/lowwater/progress` | saves, best times, upgrades, difficulty, volumes |
| `src/lowwater/pilot` | the smoke autopilot |
| `src/lowwater/view` | the picture (`scene.lisp`): dressing, machines, effects, water, storm, lights, the weapon in hand |
| `src/lowwater/sound` | the sound (`audio.lisp`): every effect synthesized, ambience beds, the mixer, the layered score |
| `src/main.ae` | the window, screens, HUD and input (`desktop.lisp`, `hud.lisp`) |
| `tests/check.ae` | the rules' checks (`check.lisp`) |
| `tests/check_sound.ae` | the sound's checks |
| `tests/driver/spec_low_water.ae` | the game over AetherUIDriver |
| `tools/sim.ae` | the headless autopilot route (`tools/sim.lisp`) |
| `tools/gallery.ae` | every sector rendered offscreen to PNG (`--gallery`) |
| `tools/script.ae` | the RexxAE scripting runner: Rexx drives the game through `LW_*` functions |
| `examples/*.rexx` | scripts for it, each one also a check |

## From s-expressions to blocks

The Lisp wrote a sector as a quoted list handed to `sector-from-map`; here it
is a block, and what it holds is said inside it
([closures-and-builder-dsl.md](https://github.com/aether-lang-dev/aether/blob/main/docs/closures-and-builder-dsl.md)):

```aether
sector("FILTER HALL") {
    objective("FIND THE FILTER BYPASS")
    prompt("OPEN FILTER BYPASS")
    map() {
        row("###########")
        row("#X   a  ~ #")
        ...
    }
    panel_route() { at(7, 9) at(8, 6) }
    ceiling(1, 1, 9, 4, 6.4)
    log("SHIFT LOG 01:52  -  SURGE ALARM.  THE CORE WANTS A FULL SEAL.")
}
```

`campaign()` is a `builder`: its block declares everything, then it reads
each map into walls, machines and controls. The tests write their own small
sectors the same way. The sound's layers are builders too, configured before
they render:

```aether
tone(t, 0.0, 0.22, 170.0 * p, 55.0 * p) { sweep(0.018) decay(0.05) level(0.85) drive(1.0) }
```

## Build, run, test

Needs the Aether toolchain (`ae`, 0.1060 used), and checkouts of ae3d and
aether-ui (default `~/scm/ae3d`, `~/scm/aether-ui`; `AE3D_ROOT` and
`AETHER_UI_ROOT` override).
aether-ui draws with [ae2d](https://github.com/aether-lang-dev/ae2d), a
submodule of it: run `git submodule update --init` in the aether-ui checkout.
`build.sh` puts it on the module path.

```sh
./build.sh                         # build/low-water
./build/low-water                  # --mission N --sector N --smoke --playtest --version --help
./run.sh check                     # the rules: 26 checks
./run.sh check_sound               # the sound: 3 checks
./run.sh sim                       # the autopilot through every mission, headless
./run.sh script examples/autopilot-tour.rexx   # a Rexx script driving the game
./tests/check_scripts.sh           # every example script, each a check
./tests/run_specs.sh               # AetherUIDriver: 11 specs against the running game
./build/low-water --smoke          # the autopilot plays all four missions in the window
./build.sh tools/gallery.ae gallery && ./build/gallery build/shots
```

The sector view is Ae3D's Vulkan renderer presenting into an aether-ui
`native_view` where the toolkit has one a Vulkan surface is made from
alone (AppKit, Win32) and there is a Vulkan driver; it is the OpenGL
renderer in a `gpuview` everywhere else (GTK, Android, UIKit today).
`LOW_WATER_RENDERER=opengl` keeps OpenGL anywhere; the gallery draws with
OpenGL unless `LOW_WATER_RENDERER=vulkan`, which draws into a Vulkan target
it keeps.

The score is read from `../assets/music` (`LOW_WATER_MUSIC` overrides).
Progress is kept in `$XDG_DATA_HOME/low-water/progress.txt`.

## Scripting with Rexx

As in [Voxael](https://github.com/paul-hammant/voxael/tree/port/aether-voxel), a Rexx script can drive
the game: `tools/script.ae` embeds [RexxAE](https://github.com/aether-lang-dev/RexxAE)
(a sibling checkout, default `../../RexxAE` or `~/scm/RexxAE`; `REXXAE_ROOT`
overrides) and plays one run headless, with no window or sound. Every `LW_*`
function goes through the game's own rules, as the autopilot and the window
do, so a script is a player, a test, or a question put to the levels.

| | |
|---|---|
| `LW_MISSIONS()` | the campaign: `[{number, name, code, sectors}]` |
| `LW_START(mission [, difficulty])` | a fresh run; `'relaxed'`, `'standard'` or `'hard'` |
| `LW_SECTOR(n)` | skip to a sector, as the level select does |
| `LW_STATE()` | the run: sector, status, health, position, heading, weapon, rounds, flood, water, panel in reach, machines left... |
| `LW_MACHINES()` | `[{number, kind, x, z, health, mode, alive, distance}]` |
| `LW_PLACES()` | where the sector's controls are: start, panel, exit, next breaker, valve, terminal, caches |
| `LW_LOG()` | the crew log on the sector's terminal, when in reach |
| `LW_EVENTS()` | `{name: count}` of game events (`Crit`, `MachineDeath`, `Surge`...) since last asked |
| `LW_WAIT(frames)`, `LW_MOVE(frames, forward, strafe)` | step the game at 60 frames a second |
| `LW_GOTO(x, z [, frames])` | walk there round the walls; true on arrival |
| `LW_TURN(degrees)`, `LW_FACE(x, z)`, `LW_AIM(machine)`, `LW_SIGHT(machine)` | look about, and aim as the autopilot does |
| `LW_PRESS(control [, frames])`, `LW_WEAPON(n)` | fire, use, reload, jump, crouch, sprint, aim; switch weapon |
| `LW_AUTOPILOT(frames [, 'sector' \| 'end'])` | let the autopilot play on |
| `LW_RETRY()` | after a loss, back to the checkpoint |

```rexx
CALL LW_START 1
LET p = LW_PLACES()
IF LW_GOTO(p.panel.x, p.panel.z) = false THEN EXIT 10
IF LW_PRESS('use') <> 'gate' THEN EXIT 11
```

The examples: `service-lock.rexx` plays the opening sector by hand (opens
the floodgate, takes the carbine, shoots both machines, leaves by the
hatch); `autopilot-tour.rexx` lets the autopilot play the campaign and
keeps each sector's time and health; `standing-still.rexx` asks how long a
runner can stand still in each of the 21 sectors before the flood or the
machines end it (Eel Cistern is the one where the machines win). The whole
campaign runs in under half a second.

Two things about RexxAE's Rexx to keep in mind: a property cannot be read
off a call (`LW_STATE().health` is not the health; assign the state first),
and a variable's value is substituted into a compound's tail, so a variable
named like a property (`name`, `time`) changes what `mission.name` reads.
A script that loops without end is stopped after some seconds.

A live mode, a script driving the game in its window through a command
directory as Voxael's `--live` does, is not done yet.

## Decisions about the original

- **Controls**: as the original: Shift held sprints, Ctrl (or C) crouches,
  the right button held aims, and the mouse looks with the pointer captured
  while a mission plays (released for every menu and the pause). The
  Left/Right arrows also turn.
- **HUD**: words are native text widgets laid over the 3D view (the
  original drew a 5x7 bitmap font); bars, the crosshair and markers are drawn
  on the canvas.
- **Random numbers** come from the game's own generator, so a seed gives the
  same run everywhere; runs do not match the SBCL build sample for sample.
- **Q** goes to the campaign screen and says so (the original said "QUIT TO
  TITLE").

## What was run where

Last run 2027-01-02, on release 1.2.2 with Aether 0.1060.0, ae3d `fc5f1692`
and aether-ui `c82fb61f`: on macOS and on CachyOS the build, `check` (26),
`check_sound` (3), `sim` (won at frame 4912) and the three example scripts
pass. On CachyOS under a headless weston `--smoke` passes, and the specs have
10 passing and 2 failing (the walk to the floodgate: its prompt and the gate
opening, as on 2026-12-26). The gallery and Windows were not run.

Before that, run 2027-01-01, on release 1.2.2 with Aether 0.1055.0, ae3d `87dcf59d`
and aether-ui `9b01f3e8`: on macOS the build, `check` (26), `check_sound` (3),
`sim` (won at frame 4912) and the three example scripts pass. The specs,
`--smoke`, the gallery and Linux were not run. This ae3d needs Aether 0.1055.0
or later.

Before that, run 2026-12-31, on release 1.2.2 with Aether 0.1053.0, ae3d `01e96072`
and aether-ui `56928c93`: on macOS the build, `check` (26), `check_sound` (3),
`sim` (won at frame 4912) and the three example scripts pass. The specs,
`--smoke`, the gallery and Linux were not run. `build.sh` now rebuilds a
native object when a file beside its source is newer: aether-ui's
`aether_ui_control.c` includes the driver, and a stale object failed the link.

Before that, run 2026-12-26, on release 1.2.2 with Aether 0.1023.0, ae3d `baeeb058`
and aether-ui `c717d903` (ae2d now a submodule of it), on CachyOS only: the
build, `check` (26), `check_sound` (3), `sim` (won at frame 4912), the three
example scripts and `--smoke` pass; the specs have 10 passing and 2 failing
(the walk to the floodgate: its prompt and the gate opening), the same two
against aether-ui `a1830384`. The gallery, macOS and Windows were not run.

Before that, run 2026-12-24, on release 1.2.2 with Aether 0.1023.0, ae3d `207fbdd7`
and aether-ui `a1830384`: on macOS the build, `check` (26) and `sim` (won at
frame 4912); tracking-only, no source change. `check_sound`, the specs,
`--smoke`, the gallery and Linux were not run.

Before that, run 2026-12-23, on release 1.2.2 with Aether 0.1020.0, ae3d `92750efa`
and aether-ui `e0b8f325`: on macOS the build, `check` (26) and `sim` (won at
frame 4912); tracking-only, no source change. `check_sound`, the specs,
`--smoke`, the gallery and Linux were not run.

Before that, run 2026-12-21, on release 1.2.2 with Aether 0.1010.0, ae3d `940dca81`
(origin/main) and aether-ui `fa1223f9`: on macOS the build, `check` (26) and
`sim` (won at frame 4912, the same frame as before). `check_sound`, the specs,
`--smoke` and the gallery were not run (they play sound or open windows), nor
was Linux. `build.sh` no longer lists aether-ui's backend sources: `import ui`
brings them, and listing them linked the backend twice (710 duplicate symbols);
it passes `-DAETHER_UI_WITH_DRIVER` for the specs' driver.

Before that, run 2026-12-12, on release 1.2.2 with Aether 0.984.0, ae3d `e1ce3497`
and aether-ui `466fb5da`: on macOS the build, `check` (26), `check_sound` (3)
and `sim` (won at frame 4912); on CachyOS all of those, the 11 specs and
`--smoke` under a headless weston, and the gallery (22 sectors). The route
ends on the same frame on both. Earlier runs, on the lines below, were on
Aether 0.975. 0.984.0 is the first the port needs: GAPS rows 7 and 11.

- **macOS 27** (Apple M6, OpenGL 4.1 over Metal): every command above passes.
- **Linux, CachyOS** (GTK 4.24 on Wayland, Intel ADL-N, OpenGL 4.6 core):
  every command above passes. The specs and `--smoke` run on the GPU under a
  headless weston, with the window shown:
  `AETHER_UI_HEADLESS= ./tests/under_weston.sh ./tests/run_specs.sh`.
- **Linux, Ubuntu 22.04** (GTK 4.6, llvmpipe): it builds, the checks and the
  autopilot pass, and the sector draws, but at a frame every six seconds or so
  on the software renderer, too slow for the specs.
- **Windows 11** (MSYS2 MINGW64, lavapipe registered as the Vulkan driver):
  it builds, the checks pass, the autopilot's route matches Linux frame for
  frame, and `LOW_WATER_RENDERER=vulkan ./build/gallery` draws every sector
  with Vulkan. aether-ui's Win32 backend has no GPU view, so the game draws
  only with Vulkan in a native view there; presenting into the window was
  not proven (the lab machine has no one logged in, and lavapipe's present
  fails from an SSH session).

Needed besides the toolchain: GLFW (ae3d links it everywhere; MSYS2's
`mingw-w64-x86_64-glfw`), and on Linux GTK 4 and epoxy. The lab lanes keep
ae3d and aether-ui beside the low-water checkout, which `build.sh` and
`run_specs.sh` look for first.

## Not ported yet

- `--record` (video through ffmpeg), `--timing`'s frame report and
  `--title-loop` (the README GIF).
- `tools/sim-human.lisp`'s imperfect playthroughs (`make balance`).
- The stencilled sector signs (they need the 5x7 font as geometry) and some
  of the finer dressing (the burst main's torn plates, the lockers' papers).
- The procedural shading is approximated with generated textures rather than
  the original fragment shader's per-pixel patterns (wet puddles, tide
  stains, edge wear).
- Packaging (RPM, DEB, Windows installer).
