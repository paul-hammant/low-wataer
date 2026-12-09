# Gaps met while porting

What Aether, ae3d or aether-ui could not do (or did differently) and what the
port does meanwhile. Each row is a candidate issue upstream.

| # | Where | What was needed | Smallest repro | Meanwhile |
|---|---|---|---|---|
| 1 | aether-ui, AppKit | A `zstack` that fills its window (`fill_width`/`fill_height`, or `weight(1)` in its block) | `window("x", 800, 500) { z = zstack() { gpuview_create(800, 500) }; fill_height(z) }` reports the zstack 36 pt tall in `/widgets` | `set_height(stage, HEIGHT)`: the window is a fixed 1280 x 720 |
| 2 | aether-ui, AppKit | Modifier keys on their own (Shift for sprint, Ctrl for crouch) | `canvas_on_key` never fires for Shift or Ctrl: `AetherCanvasView` has no `flagsChanged:` | A shifted `W` arrives as `W`, which sprints; `C` crouches (as the Lisp also allowed) |
| 3 | aether-ui | Relative mouse / pointer capture for mouse-look | no API; `canvas_on_move` gives absolute positions, which stop at the screen's edge | Look by mouse movement over the view, and with the Left/Right arrows |
| 4 | aether-ui | A right-button release (aim is held in the original) | `canvas_on_right_click` fires on press only | Right click toggles aim |
| 5 | ae3d, OpenGL | Instanced models left still for two frames vanish | fill an instanced `loader.cube` with a few hundred stretched copies once, render it for three frames: nothing is drawn (copies refilled every frame draw) | The sector's dressing is recorded once and refilled into the per-frame batches |
| 6 | ae3d | `model_recalculate_bounds` on an instanced model gives the origin, radius 10, whatever its copies | see `view/module.ae`, `flush` | Each batch keeps its own extent and sets the bounds itself |
| 7 | aetherc | A program's function named like a libm function (`log`) collides with ae3d's calls to it in the generated C | a module exporting `log(_ctx: ptr, s: string)` imported beside `ae3d.lightgrid` fails the C compile | The crew-log word is `crew_log` |
| 8 | aether-ui driver | `/screenshot` cannot see a GPU view's pixels (it captures the views, not the GL surface) | screenshot the gpuview demo: the GPU panel is white | Specs read `/gpuview/1/pixel`; `tools/gallery.ae` renders offscreen PNGs for art review |
