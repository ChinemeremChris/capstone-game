Zombie Horde - 8 Directional Top-Down Zombies - FREE SAMPLER
================================================================
2 top-down zombies, each with 15 animations in 8 directions.

CHARACTERS
  - Civilian Male 1
  - Civilian Female 2

ANIMATIONS (every animation in all 8 directions)
  - idle            10 frames @ 8 fps  (loop)
  - idle2           12 frames @ 8 fps  (loop)
  - walk            12 frames @ 9 fps  (loop)
  - run              8 frames @ 12 fps  (loop)
  - crawl           12 frames @ 8 fps  (loop)
  - attack_claw     10 frames @ 14 fps  (plays once)
  - attack_bite     10 frames @ 12 fps  (plays once)
  - attack_smash    10 frames @ 14 fps  (plays once)
  - attack_vomit    12 frames @ 12 fps  (plays once)
  - hurt             6 frames @ 12 fps  (plays once)
  - death           14 frames @ 12 fps  (plays once)
  - death_no_blood  14 frames @ 12 fps  (plays once)
  - rise            14 frames @ 10 fps  (plays once)
  - scream          10 frames @ 10 fps  (plays once)
  - eat             12 frames @ 8 fps  (loop)

FILES
  characters/<name>/with_shadow/<animation>.png   sprite sheet WITH ground shadow
  characters/<name>/no_shadow/<animation>.png     sprite sheet WITHOUT shadow
  characters/<name>/<name>.json                   frame size, frame counts, fps, loop, pivot

SHEET LAYOUT
  One row per direction, top to bottom: E, SE, S, SW, W, NW, N, NE
  Columns = frames. Frames are 128x128 px (large zombies: 192x192), transparent.
  The character's feet are always at the same pivot point in every frame.

GODOT 4
  Open this folder in Godot 4.2+ and press F5 to browse every zombie, animation and direction.
  godot/sprite_frames/<name>.tres has animations named <animation>_<direction>, e.g. "walk_SE".

UNITY / GAMEMAKER / OTHERS
  Slice each sheet with a grid of 128x128 (or 192x192). Row = direction, column = frame.

Thank you for your support! See LICENSE.txt.
