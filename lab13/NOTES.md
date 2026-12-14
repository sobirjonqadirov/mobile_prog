## Part 1

1. The first question asks whether the animation looks like a drawing or can be built with Flutter widgets.

2. Pre-canned (3), Hero (8), and animated lists (10). Flutter or the package manages their controllers.

3. With timeDilation = 5.0, the page transitions became slower when opening and closing a demo.

## Part 2

1. A second tap turns the box around from its current size.

2. `begin` is used when the tween widget is first created. Later changes start from the current value.

3. `elasticOut` goes past the target and comes back. It still uses the same tween; the curve can go beyond 1.

- `easeOutBack` adds a small overshoot before settling.
- Without `ValueKey(count)`, the number changes but its fade and scale transition does not run.

## Part 3

1. Skipping `_controller.dispose()` leaves its ticker running. Going back triggers "disposed with an active Ticker" when `super.dispose()` runs.

2. Damping 12 gives a bouncy return; 30 is overdamped. Critical damping is `2 * sqrt(180 * 1) = 26.83`. A release from rest at this value returns without overshooting.

3. Width and corners overlap at 0.50-0.60; corners and colour overlap at 0.75-0.80. For a strict sequence, use 0-0.25, 0.25-0.50, 0.50-0.75 and 0.75-1.00.

4. `AnimatedBuilder` rebuilds its builder's subtree. Calling `setState` on every tick rebuilds the whole screen's State widget.

- Stop pauses the controller; the latest status can still say forward or reverse.

## Part 4

1. Duplicate tags cause "There are multiple heroes that share the same tag within a subtree." It appears when a route transition starts.

2. The item is already removed from the data, but its row still needs to be drawn during the exit animation. The builder uses the saved item.

3. `SharedAxisTransition` makes screens feel connected in order, so I would use it for onboarding. I would use `FadeThroughTransition` for Inbox and Starred tabs.

- For the grid, I used `AnimatedGrid`, a `GlobalKey<AnimatedGridState>` and a two-column grid delegate. Adding and removing items still uses the same data and matching indexes.

## Tags

Lab 13 uses a `lab13-` prefix because earlier labs use the same checkpoint names. For example, `lab13-p2-implicit` matches the handout's `p2-implicit`.


