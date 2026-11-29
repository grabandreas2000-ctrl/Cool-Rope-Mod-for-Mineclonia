# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a web projectile and an original radioactive crawler.

## Controls

- With an empty main hand, press PC left-click once to shoot a web.
- Press PC left-click again while the web is deployed to remove it and immediately fire a fresh web.
- On mobile, tap the place/touch control to shoot; tap again to replace the current web.
- Hold the PC right-click/place control for a quarter-second to remove the deployed projectile or rope.
- The default maximum web range is 50 blocks.
- The rope reels in strongly with damped tension while preserving tangential momentum for pendulum movement.
- Hold `Aux1` near a wall or ceiling to crawl.
- Run `/cool_rope_test_spider` to spawn a test crawler nearby.

## Notes

The web line is tracked independently for each player. Projectile collision uses a swept raycast between server updates to reduce missed hits. Rope movement uses capped, damped tension and a soft length constraint for responsive swinging. Entity definitions are guarded against duplicate registration.
