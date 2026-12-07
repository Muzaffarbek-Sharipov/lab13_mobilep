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
