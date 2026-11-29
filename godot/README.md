# Gravity Menagerie (Godot 4)

A faithful port of the original Processing game in `../Codes/UI`, built
with Godot 4.3 for phones and tablets (landscape). The rules, physics and
art are the same as the original; only the fixes listed below differ.

## Run it

Open this `godot/` folder in Godot 4.3 or newer and press Play. A mouse
works as a finger on desktop.

## How it plays

- **Levels 1 to 3:** put your finger on the black hole and it sits under
  your fingertip. Everything pulls on everything else. Keep the animals
  away from the spiked walls, the black hole and the wolf. Each level lasts
  20 seconds and your score is how long you survive.
- **Space Mode:** a sandbox. Fling the sheep around, or drag empty space to
  look around.

## Layout

- `scripts/physics.gd` moves everything each tick (gravity, bounces,
  deaths); `scripts/body.gd` is an animal's state and its faces. Together
  they replace `Animal.pde`.
- `scripts/level_screen.gd` is `Levels.pde` plus the level parts of
  `Screen.pde`. `menu_screen.gd`, `space_screen.gd` and
  `game_over_screen.gd` are the other screens; `main.gd` switches them
  (it was `UIManager` in `UI.pde`).
- `assets/` holds the original art, shrunk for phones (max 256 px for
  animals, down from up to 2,400 px).

## Differences from the original

Kept on purpose: the gravity constants and masses (including the pull
falling off with `1/r`), fully bouncy collisions, who kills whom, and the
dizzy/worried/angry faces.

Physics fixes (see the top of `scripts/physics.gd`):
- Runs on a fixed 60 Hz tick, so it is the same speed on every device.
- Everything moves together each tick, so the result no longer depends on
  the order animals are listed in.
- Bounces use the standard impulse for spinning discs: momentum is kept,
  energy is never created, and each touching pair is handled once (it was
  twice). The old formula could spin animals up to 400 times faster than
  any real hit would.
- Friction at the contact sets animals spinning; a hard enough hit makes
  them dizzy, and the spin wears off over a few seconds. Animals no longer
  start out spinning at random.
- Gravity is softened very close up, so the wolf passing over a sheep can't
  get a near-infinite kick.
- A sheep flung in Space Mode keeps the finger's speed (it used to keep 1%
  of it). The black hole still only drifts when let go, as before.
- Rabbit ears flop with the spin instead of whirling around.

Other fixes:
- In Space Mode only the sheep you touch follows your finger (both used to
  jump to it), and dragging uses world coordinates when the view is panned.
- Starting from the Level 2 or 3 card gives that level 20 s (it was 40 s or 60 s).
- Eaten food disappears instead of reappearing in the top-left corner.
- The black hole can be picked up within 90 px of its centre, since a
  fingertip covers more than the black hole itself.
- Buttons only fire on a tap, not at the end of a swipe.
- Backgrounds and cards keep their shape on any screen ratio instead of stretching.
- Android back button (or Escape) returns to the menu; the game pauses when
  the app goes to the background.

## Smoke test

```
godot --path godot -s tests/smoke_test.gd -- --shots=/tmp/shots
```

It needs a window (use `xvfb-run` on a server). The physics checks don't:

```
godot --headless --path godot -s tests/physics_test.gd
```

The smoke test drives the menu, grabs
the black hole, lets a run play out, throws sheep in Space Mode, and saves
screenshots if `--shots` is given.
