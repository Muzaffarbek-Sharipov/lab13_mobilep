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

## Part 4

**Two Heroes with the same tag on one screen:** nothing happens while the screen is just shown. The error comes the moment
I navigate (push or pop), when the HeroController collects the heroes of the route:
`There are multiple heroes that share the same tag within a subtree.` ... `each Hero must have a unique non-null tag.
In this case, multiple heroes had the following tag: box-0`. So the tag must be unique per route, not per app.

**Why `removeItem` needs a builder:** the item is already removed from `_items`, so the list can not call `itemBuilder`
for that index anymore (it would build the *next* item, or throw a range error for the last one). But the row still has
to stay on the screen for 300 ms while it fades and shrinks. So I give it the widget myself – in the shopping list it is
built from the removed `Entry`, so it still shows its own name with "removing…".

**FadeThrough or SharedAxis:** `SharedAxisTransition` tells the user that the two screens are next to each other in space
(it slides along an axis, and back goes the other way). `FadeThroughTransition` says "these two are not related", it just
fades out and in. In my app: FadeThrough between the Inbox / Starred / Tour tabs of the bottom navigation, SharedAxis
(horizontal) for the three onboarding steps with Back and Next, because step 2 is "to the right" of step 1.

**T14.5 – AnimatedGrid:** I added a list/grid toggle in the app bar instead of a second screen. What changed:
the key becomes `GlobalKey<AnimatedGridState>`, `AnimatedGrid` needs a `gridDelegate`
(`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`) and a `childAspectRatio` so the tiles are not square.
`insertItem` / `removeItem` have exactly the same signature, so add / remove / clear only needed an `if (_grid)` to pick
the right key. The remove animation looks different: in a grid the cell has a fixed size, so `SizeTransition` only shrinks
the card inside the cell, and the other cards jump to their new place at the end instead of sliding up.

**Clear all:** removes the first item, waits 80 ms, removes the next one, so the rows leave one after another. The button
is disabled while it runs so it can not start twice.

## Part 5

### Asset sources and licences

| File | Source | Author | Licence |
|---|---|---|---|
| `assets/lottie/heart.json` | LottieFiles, "Heart" – https://lottiefiles.com/free-animation/heart-BQWbmaMLBM (downloaded as `.lottie`, the JSON taken from `animations/` inside it) | Nik Reyb | Lottie Simple License (free for personal and commercial use, no attribution required) – https://lottiefiles.com/page/license |
| `assets/rive/vehicles.riv` | Rive example file "vehicles" (the same one the lab sample loads from `cdn.rive.app/animations/vehicles.riv`), copied from the example assets of the `rive` 0.13.20 package – https://github.com/rive-app/rive-flutter | Rive | MIT (rive-flutter repository licence) |

The Rive file has a state machine called `bumpy` with one **trigger** input `bump`. In `onInit` I create
`StateMachineController.fromArtboard(artboard, 'bumpy')`, add it to the artboard and keep
`findInput<bool>('bump') as SMITrigger`. The "Bump the truck" button (or a tap on the truck) calls `fire()`.
The controller is disposed in `dispose()` together with the Lottie controller.

The Lottie is a like button: first tap `forward()`, second tap `reverse()`, the duration is set in `onLoaded` from
`composition.duration`.

### Questions

**Removing `super(repaint: progress)`:** the wave freezes in the position of the first frame. The controller keeps
ticking but nobody tells the painter. `shouldRepaint` returning `true` does not help, because it is only asked when the
`CustomPaint` widget is *rebuilt* with a new painter object, and nothing rebuilds the widget while the animation runs
(that is the whole point of `repaint:`, it skips the rebuild and only repaints).

**fr / ip / op of my Lottie:** `"fr":30, "ip":0, "op":61` → (61 − 0) / 30 = 2.033 s. `composition.duration` is the same
2.033 s (2033 ms): the lottie package computes it as `(endFrame - startFrame) / frameRate`, so the two match.

**Rive state machine vs Lottie:** a Rive file has inputs (bool, number, trigger) and listeners, so the *file itself*
decides how to react – e.g. the truck goes from idle to the bump animation when I fire `bump`, and returns to idle by
itself. A Lottie is only a timeline: I can play, reverse or seek it, but it can not have states or react to input.

**CustomPainter or Lottie:** CustomPainter when the drawing depends on data or on the theme – the progress ring shows any
value and uses the colours of the current theme (it works in dark mode without a second file), and it is a few lines of
Dart instead of a JSON file of several KB. It also can be tested (`shouldRepaint` test). Lottie when a designer made a
complex illustration that would take hours to draw by hand.

## Stretch goals

1. **Fling to dismiss** (physics demo): in `onPanEnd`, if the release speed is over 1500 px/s the card is thrown in that
   direction with a `FrictionSimulation(0.2, 0, speed)` on the same unbounded controller. When it is off the screen
   (|alignment| > 2.2) it is put above the screen and a spring brings it back to the centre. A slow release still
   springs back as before. Tested in `a fast fling throws the card away and it comes back`.
2. **Circular theme reveal** (home screen, moon/sun button): the home page is drawn twice in a `Stack` – the current
   theme below, the new theme on top inside a `ClipPath` with `CircleRevealClipper`, whose radius comes from an explicit
   controller (`super(reclip: progress)`, so only the clip is recomputed every frame). The circle grows from the point
   where I tapped up to the farthest corner, then `themeMode` is switched and the top copy is removed. The copy gets a
   `ScrollController` with the same offset so the list does not jump. `themeAnimationDuration` is zero, otherwise
   MaterialApp would fade the colours a second time after the circle.
3. **Implicit only** (Staggered → "Implicit only"): one `AnimatedOpacity` and one `AnimatedContainer`, a `_step`
   counter from 0 to 4, and every `onEnd` moves to the next step (or the previous one when going back).
   Comparing: the `Interval` version is much easier to change. All timings are in one place as fractions of one
   controller, parts can overlap, and reverse is just `reverse()`. In the chain, the order is hidden in `onEnd`
   callbacks, nothing can overlap (a step only starts when the previous ends), reverse needs its own direction flag,
   and to change one duration I had to think about the whole chain. It is fine for 2 steps, not for 4.
4. **Frame budget** – not done, I did not record it in DevTools.

## Checkpoint questions

**1. One frame of the explicit demo.**
The screen sends a vsync → `SchedulerBinding` calls every active `Ticker`. The ticker belongs to `_ExplicitDemoState`
(created by `SingleTickerProviderStateMixin` when the controller is made with `vsync: this`, in
`lib/demos/explicit_demo.dart`). The ticker calls the `AnimationController` (`_controller`, same file) with the elapsed
time; the controller computes `value = elapsed / 2 s` (linear) and notifies its listeners. `_turns` is a
`CurvedAnimation` (same file) – it has no value of its own, it reads `_controller.value` and passes it through
`Curves.easeInOut`. The `RotationTransition` (created in `build` of `explicit_demo.dart`, class from
`flutter/widgets/transitions.dart`) listens to `_turns`, so it is marked dirty and rebuilds only itself: it makes a
`Transform` with a rotation of `_turns.value * 2π`. That `Transform` updates its `RenderTransform` render object
(`flutter/rendering/proxy_box.dart`), which marks itself for paint, and in the paint phase the logo is drawn with the
new matrix and sent to the engine to rasterize. The `AnimatedBuilder` for the "% text" and the slider does the same in
parallel from the same controller.

**2. Implicit or explicit.**
Implicit: *4 · Implicit* (`AnimatedContainer`) – the box only has to follow a state (big / small), I don't care about
time, it just has to animate to the new value, and if I tap again it turns around by itself. Explicit:
*5 · Explicit* – I need to start, stop, reverse, repeat and scrub with a slider, so I must own the controller. Also
*9 · Staggered* (one timeline for four properties) and *6 · Custom* (repeats forever). I switch from implicit to explicit
when the animation must repeat, must be controlled (pause, seek, reverse on a button), several animations must be
synced on one timeline, or I need to react to its status (completed → do the next thing).

**3. Tween and Curve.**
The tween decides *which values* – the range (begin → end) and the type (double, Color, Offset, BorderRadius…). The curve
decides *how fast* we move through that range over time; it maps time 0..1 to progress 0..1. For
`Tween<double>(begin: 100, end: 200)` at half the duration: with `Curves.linear` the value is **150**. With
`Curves.easeIn` it is **smaller**: easeIn(0.5) ≈ 0.315, so the value is about 131.5 – easeIn starts slowly, so at half
time it has done less than half of the way.

**4. What Hero and AnimatedList need.**
A Hero needs a partner with the **same tag** on the route it navigates to (and the tag must be unique inside each
route). Without a matching tag there is simply no flight – the widget just appears with the page transition; with two
heroes with the same tag on one route, the push throws "multiple heroes that share the same tag".
`AnimatedList` needs to be **told about every change at the same index** as the data: change `_items` and then call
`insertItem` / `removeItem` with that index through the `GlobalKey`. If I change the list without telling it, it keeps
its own count: it shows the wrong item, misses one, or throws a RangeError in `itemBuilder`. And for a removal I must build the removed item myself in
`removeItem`, because it is not in the data anymore but still has to be on screen while it animates out.

**5. dispose() and vsync.**
A controller owns a `Ticker`, and the ticker is registered with the scheduler. If I don't dispose it, the ticker keeps
being called after the screen is gone: in debug it throws "was disposed with an active Ticker", in release it leaks
memory and CPU, and listeners that call `setState` would run on a State that is already gone. `vsync` is required because the controller must get its frames
from somewhere: the `TickerProvider` creates a ticker that is tied to the widget, so it is **muted when the widget is not
visible** (`TickerMode` – e.g. a route under another route, or a tab that is not shown). Without it a hidden animation
would still run 60 times a second and drain the battery, and tests could not control the time.

## Part 6 (Firebase)

My own Firebase project is **Motionlab** (`motion-c3f56`), connected to my copy of Motion Lab.

- `flutterfire configure --project=motion-c3f56 --platforms=web` registered the web app `motion_lab (web)` and generated `lib/firebase_options.dart` (and `firebase.json`). The file is generated, not typed – rerun the command after adding a platform.
- `main()` calls `WidgetsFlutterBinding.ensureInitialized()` and then `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` before `runApp`. The binding has to exist first because `initializeApp` talks to the platform side.
- The home header shows "Firebase connected · motion-c3f56" once the default app exists. The console only logs `Initializing Firebase firebase_core`, no errors.

Screenshots: [console, Project settings → Your apps](screenshots/p6_firebase_console.jpg) and [app running](screenshots/p6_app_running.jpg).
