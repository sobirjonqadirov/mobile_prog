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

## Tags

Lab 13 uses a `lab13-` prefix because earlier labs use the same checkpoint names. For example, `lab13-p2-implicit` matches the handout's `p2-implicit`.

