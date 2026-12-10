# Gaps met while porting

What Aether, ae3d or aether-ui could not do (or did differently) and what the
port does meanwhile. Each row is a candidate issue upstream.

| # | Where | What was needed | Smallest repro | Meanwhile |
|---|---|---|---|---|
| 1 | aether-ui, AppKit | A `zstack` that fills its window (`fill_width`/`fill_height`, or `weight(1)` in its block) | `window("x", 800, 500) { z = zstack() { gpuview_create(800, 500) }; fill_height(z) }` reported the zstack 36 pt tall in `/widgets` | **Fixed in aether-ui** (gameinput_demo spec): `weight(1)` in the stage's block, and the spec checks the stage fills the window |
| 2 | aether-ui, AppKit | Modifier keys on their own (Shift for sprint, Ctrl for crouch) | `canvas_on_key` never fired for Shift or Ctrl: `AetherCanvasView` had no `flagsChanged:` | **Fixed in aether-ui**, every backend: `Shift_L`/`Shift_R` held sprints, `Control_L`/`Control_R` held crouches, as the original; `C` still crouches |
| 3 | aether-ui | Relative mouse / pointer capture for mouse-look | there was no API; `canvas_on_move` gives absolute positions, which stop at the screen's edge | **Fixed in aether-ui**: `canvas_on_pointer_delta` looks, and `canvas_capture_pointer` holds the pointer while the runner plays (not under the driver); the arrows still turn |
| 4 | aether-ui | A right-button release (aim is held in the original) | `canvas_on_right_click` fired on press only | **Fixed in aether-ui**: `canvas_on_right_press` / `canvas_on_right_release` hold aim |
| 5 | ae3d | Instanced models filled once and left still (a sector's dressing) | copies written while the draw count was 0 were dropped (`inst_set_trs` checked the count, not the capacity): nothing drawn | **Fixed in ae3d** (`tests/test_instance_still.ae`): the dressing fills its own batches once a sector |
| 6 | ae3d | `model_recalculate_bounds` on an instanced model holding its copies whole | it gave the origin, radius 10 (every copy dropped, row 5), and a fixed 10 m over the copies' places besides | **Fixed in ae3d**: each copy's mesh sphere moved and scaled by its own matrix; `flush` calls it |
| 7 | aetherc | A program's function named like a libm function (`log`) collides with ae3d's calls to it in the generated C | a module exporting `log(_ctx: ptr, s: string)` imported beside `ae3d.lightgrid` fails the C compile | The crew-log word is `crew_log` |
| 8 | aether-ui driver | `/screenshot` could not see a GPU view's pixels (it captured the views, not the GL surface) | screenshot the gpuview demo: the GPU panel was white | **Fixed in aether-ui** (AppKit, Android; GTK4 and Win32 already did); `tools/gallery.ae` still renders offscreen PNGs for art review |
| 9 | ae3d, OpenGL | Rendering into the framebuffer its host bound (a GtkGLArea's, or aether-ui's offscreen target headless) | `bind_output` bound framebuffer 0 with no target: headless, `/gpuview/1/pixel` read 0 everywhere | **Fixed in ae3d** (`tests/test_host_framebuffer.ae`): the specs check the pixel headless |
