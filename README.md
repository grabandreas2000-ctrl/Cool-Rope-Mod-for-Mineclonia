# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a rope projectile and an original radioactive crawler.

## Installation

1. Extract the mod folder into the Luanti mods directory for the world.
2. Enable `cool_rope` in the world settings.
3. Restart the world.

The `mcl_end` integration is optional; automatic crawler spawning is registered when `mcl_end:purpur_block` is available.

## Controls

- **Shoot:** tap/right-click (`place`) while powers are active. A shot launches in the direction you are looking, with or without an immediate ray hit.
- **Attach:** the projectile anchors to blocks or catches eligible entities it hits.
- **Pull/reel:** tap `place` a second time after attaching to toggle reeling in. Tap again to stop reeling. Releasing the button does not break the rope.
- **Detach:** death, leaving the server, or exceeding the maximum rope range removes the line.
- **Wall crawl:** hold `Aux1` near a wall or ceiling.
- **Test crawler:** `/cool_rope_test_spider` (requires server privilege).

## Features

- 30-node maximum rope range; momentum and tangential swing velocity are retained while the rope constrains outward movement.
- Normal fall damage is disabled while powers are active. Reaching the bottom void boundary is lethal.
- Powers multiply movement speed by 4 and jump strength by 2.
- A small original low-poly mesh is used for the radioactive crawler.
- Optional, chance-based spawning on loaded Mineclonia purpur blocks, plus a privileged test-spawn command.

## Notes

The model in `models/cool_rope_radioactive_spider.obj` is newly authored for this mod. This code change does not constitute a legal audit of other assets; check that each texture and sound file you distribute is original or appropriately licensed.
