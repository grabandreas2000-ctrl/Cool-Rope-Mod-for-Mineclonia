# Cool Rope for Mineclonia

A Luanti/Mineclonia mod featuring a web projectile and an original radioactive crawler.

## Controls

- With an empty main hand, press PC left-click once to shoot a web.
- Press PC left-click again to remove the projectile or attached rope.
- On mobile, tap the place/touch control once to shoot and again to remove the web.
- A web attached to a block pulls the player toward the anchor and allows pendulum movement until toggled off.
- Hold `Aux1` near a wall or ceiling to crawl.
- Run `/cool_rope_test_spider` to spawn a test crawler nearby.

## Notes

The web line is tracked independently for each player. Projectile collision uses a swept raycast between server updates to reduce missed hits. Rope movement uses capped acceleration and a soft length constraint to preserve sideways momentum.
