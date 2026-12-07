# Lab 13 notes – Motion Lab

## Part 1

**First question of the decision tree** (docs.flutter.dev/ui/animations, "Choosing an approach"):
*"Is my animation more like a drawing?"* If yes, it is a job for a design tool (Lottie / Rive) and not for widgets.
Only after that it asks about text/numbers, if it repeats forever, if several widgets move together and so on, and that
is where implicit vs explicit is decided.

**Rows of T2 that are really controllers:** 3 · Pre-canned (`OpenContainer` and `PageTransitionSwitcher` create their own
`AnimationController`), 8 · Shared element (the Hero flight runs on the route's transition controller) and
10 · Animated list (`AnimatedList` makes one controller per inserted/removed item). I never write `AnimationController`
in those demos but it is there.

**timeDilation = 5.0:** the page transition of `MaterialPageRoute` (the slide/zoom when a demo opens and when I go back)
also became slow, and the ink splash on the cards too. I did not write any of them. In the app I put a `1× / 5×` pill in
the header so I can switch slow motion on without restarting.

## Part 2

**T4 – `Curves.easeOutBack`:** I put it on the `AnimatedAlign` (the dot on the track). It goes a little past the end of
the track and then comes back, so it feels like it has weight and "lands". With plain `easeOut` it just stops.

**T5 – removing `ValueKey(count)`:** the number still changes but without any fade or scale. `AnimatedSwitcher` compares
the old and the new child with `Widget.canUpdate` (same type + same key). Two `Text` widgets without keys are "the same
child", so it only updates the text and there is nothing to switch. The key is what tells it "this is a new child".

**Tapping the FAB twice quickly:** the box does not jump and does not restart from 100. It turns around from the size it
has at that moment and goes back. So an implicit animation always starts from the value that is on the screen now, not
from the old begin value.

**`begin: 0.5`:** when the screen opens the logo starts in the middle and animates to `end: 0` (to the left), so `begin` is
used on the first build only. After that every tap animates from the current value to the new `_target`, and `begin`
is ignored.

**Curve that overshoots:** `elasticOut`. The logo goes past the right end and comes back a few times. It is still a tween
between 0 and 1: the tween only maps t to a value (`begin + (end - begin) * t`), the curve just gives t values a bit
bigger than 1 for a moment. (`bounceOut` looks similar but never goes past 1, it bounces *under* the end.)

## Part 3

**No `_controller.dispose()` after Repeat:** going back to the home list prints
`_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.` and then explains that the State created a
Ticker through `SingleTickerProviderStateMixin` and it was still ticking when `dispose()` ran. The stack points to
`super.dispose()` in my `dispose()` (that is where the mixin checks), and the ticker itself comes from `vsync: this` in
the line that creates the `AnimationController`. Repeat never ends on its own, so the ticker is always active there.

**damping 12 → 30:** with 12 the card shoots past the centre, comes back and wobbles 2–3 times. With 30 it just slides back
and stops, no wobble, a bit "heavier". Critical damping is 2 × √(180 × 1) ≈ 26.8, so any damping ≥ 26.8 gives no overshoot.
30 is already over-damped.

**Parts that run at the same time (sample):** width `Interval(0.25, 0.6)` and radius `Interval(0.5, 0.8)` overlap between
0.5 and 0.6, and radius with colour `Interval(0.75, 1.0)` overlap between 0.75 and 0.8. In my demo every part starts where
the previous one ends: opacity 0–0.25, width 0.25–0.6, radius 0.6–0.8, colour 0.8–1.0. I added a small timeline under the
shape that shows the four intervals and a red marker for the controller value, so you can see it.

**AnimatedBuilder vs setState in addListener:** with `setState` the whole `build` of the State runs on every frame
(Scaffold, AppBar, all the buttons). `AnimatedBuilder` listens to the animation itself and only rebuilds what is inside its
`builder`, the rest of the screen stays as it is. In the physics demo the sample does use `setState` in the listener, that is
fine there because the whole body depends on `_dragAlignment` anyway.

**T10 bounce:** the drop controller is a normal bounded one (0..1). After `GravitySimulation` completes I run a
`SpringSimulation(spring, 1, 1, -4)` on the same controller: it starts at the floor with an upward velocity, and because
the controller is clamped to 1 the spring can never go "below the floor", so it looks like a ball bouncing and settling.
A `_bounced` flag stops the second `completed` from starting another bounce forever.
