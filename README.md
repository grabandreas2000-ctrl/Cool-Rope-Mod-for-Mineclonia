# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a web projectile and an original radioactive crawler.

## Controls

- Hold right-click / the `place` control with an empty main hand to fire a web.
- Keep holding after it attaches to a block to reel in and swing.
- Release the button to remove the projectile or rope. You can immediately fire another web.
- Hold `Aux1` near a wall or ceiling to crawl.
- Run `/cool_rope_test_spider` to spawn a visible test crawler nearby.

## Notes

The web pull uses a capped acceleration and rope-length constraint to preserve sideways momentum without uncontrolled speed. The crawler uses sprite rendering for compatibility because the previous mesh did not render on some clients. Automatic End-structure spawning only runs in loaded areas containing supported End blocks; the configured chance is evaluated per ABM check.
