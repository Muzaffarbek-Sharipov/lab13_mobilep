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
