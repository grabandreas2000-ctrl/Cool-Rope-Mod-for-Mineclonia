# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a rope projectile and an original radioactive crawler.

## Installation

1. Extract the mod folder into the Luanti mods directory for the world.
2. Enable `cool_rope` in the world settings.
3. Restart the world.

The `mcl_end` integration is optional. Automatic crawler spawning is enabled when supported End-city blocks are registered.

## Controls

- **Shoot:** tap/right-click (`place`) while powers are active and the main hand is empty.
- **Swing:** when the projectile hits a block, it anchors and rope physics take over automatically.
- **Reel in:** right-click again while attached to toggle reeling.
- **Release:** tap/left-click (`dig`) to remove the rope.
- **Wall crawl:** hold `Aux1` near a wall or ceiling.
- **Test crawler:** run `/cool_rope_test_spider`; it spawns a crawler on a nearby clear floor. No server privilege is required.

## Features

- 30-node maximum rope range with retained tangential momentum.
- Normal falls do not hurt powered players; reaching the bottom of the map is lethal.
- Powers multiply movement speed by 4 and jump strength by 2.
- Original low-poly crawler mesh and chance-based spawning near loaded End-city ship materials.

## Spider spawning

The crawler spawn chance is configured by `cool_rope_spider_spawn_chance` (default `0.05`, or 5% per ABM check). Spawn attempts happen only in loaded areas containing registered End-city purpur blocks or End-stone bricks, and require two clear blocks above the surface. Explore or revisit an End ship to load its area. If no compatible Mineclonia End nodes are registered, the mod writes a warning to the server log.
