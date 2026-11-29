# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a rope projectile and an original radioactive crawler.

## Installation

1. Extract the mod folder into the Luanti mods directory for the world.
2. Enable `cool_rope` in the world settings.
3. Restart the world.

The `mcl_end` integration is optional; automatic crawler spawning is registered when `mcl_end:purpur_block` is available.

## Controls

- **Shoot:** tap/right-click (`place`) while powers are active and the main hand is empty. Each new click launches a web in the direction you are looking.
- **Swing:** when the projectile hits a block, it anchors and the rope physics take over automatically.
- **Reel in/out:** right-click again while attached to toggle reeling.
- **Release:** tap/left-click (`dig`) to remove the rope.
- **Wall crawl:** hold `Aux1` near a wall or ceiling.
- **Test crawler:** `/cool_rope_test_spider` (requires server privilege).

## Features

- 30-node maximum rope range; momentum and tangential swing velocity are retained while the rope constrains outward movement.
- Normal fall damage is disabled while powers are active. Reaching the bottom void boundary is lethal.
- Powers multiply movement speed by 4 and jump strength by 2.
- Original low-poly mesh and chance-based spawning for the radioactive crawler, plus a privileged test-spawn command.

## Notes

The model in `models/cool_rope_radioactive_spider.obj` is newly authored for this mod. Check that each texture and sound file you distribute is original or appropriately licensed.
