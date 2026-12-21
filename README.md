# Bad Standing

A Godot 4.7.2 campus game prototype set at a fictional Ivy Club party in Princeton in fall 2012. Walk through the rooms, talk to guests, dance and challenge one or two opponents. The project includes Character Lab and Combat Lab for testing the same characters and motion system outside the party.

## Vision and concept art

[Game vision](VISION.md) · [Two Thursdays concept book (PDF)](docs/art/Two-Thursdays.pdf) · [Art direction](docs/art/Art-direction.md) · [All mockups and references](docs/art/README.md)

The concept art follows the same students across two Thursday nights. It shows the visual target for the game. The [shared Godot foundation](VISION.md#one-godot-foundation-two-games) section explains what Bad Standing and Wanderlust will build together and what is playable today.

## Run on macOS

```sh
git clone https://github.com/anka-ventures-labs/bad-standing.git
cd bad-standing
```

1. Open the standard Godot 4.7.2 editor. In Project Manager select **Import** and choose `project.godot` in this folder.
2. Let the initial asset import finish. The editor imports files sequentially to avoid a parallel font import crash.
3. Press **F5** (or **Fn + F5**) and then **3** for After Hours. Use **0** to return to the labs. For a direct launch open `thursday/ivy.tscn` and press **F6**.

All gameplay assets are tracked here. Developing and playing locally requires no plug-ins, external game checkout, asset downloads or Git LFS. The optional browser viewer and asset conversion utilities have separate dependencies described in [INTEGRATION.md](INTEGRATION.md). Desktop uses Forward+ and web uses Compatibility. Try a 1280 × 720 window first.

## Development map

| Area | Entry points |
| --- | --- |
| Prototype and party logic | `thursday/ivy.tscn`, `thursday/night.gd`, `thursday/room.gd` |
| Labs | `lab/main.tscn`, `lab/main.gd` |
| Character assets and animation | `cast/`, `motion/bank.gd`, `thursday/actor.gd` |
| Combat and physical knockdowns | `motion/moves.json`, `thursday/bout.gd`, `thursday/fall.gd` |
| Verification | `tests/motion.gd`, `tests/night.gd`, [test notes](verification/README.md) |

The party and labs share character and combat code. Some of that code still relies on this game's rig, props, sounds and scene layout. Keep location-specific content separate when adapting it to another world.

## Controls

### 1 · Character Lab

Start with the drink. Tap V twice to frame the right hand. Drag to orbit, scroll to zoom, use Space to pause, then scrub or step with comma and period. C switches between the imported pose and the wrist filter. The two numbers show the source and live bend between the forearm and middle knuckle in degrees. A genuine grip can look identical in both modes. The filter limits excessive bend and relaxes idle fingers. It does not straighten every intended gesture or correct forearm twist.

Use up and down to change collections, left and right for individual clips, A to change performer and T for speed. The clip list follows the actor's rig set. Try dancing, texting, sitting and a boxing round. The orange timeline mark in a strike excerpt denotes estimated peak extension. H hides the interface. Click the on-screen controls for the same actions.

### 2 · Combat Lab

The selected performer enters practice at striking distance. Press J for a jab, K for a cross, U for a hook, I for a body shot and E to shove. Move back into range with WASD after knockback. X shows collision targets and knuckle markers. T slows playback, P pauses, M mutes and R resets the round. Drag to orbit.

F switches between practice and live sparring. Tap Shift or L on the orange PARRY prompt and counter with K. Holding guard costs stamina on contact and leaves the body open. Use Space plus a direction to slip, especially against shoves. Each attack checks the moving hand against the target's head, neck and trunk. The marker at contact and the landed count are separate because a blocked punch can touch without landing cleanly.

### 3 · After Hours

A fictional Ivy Club party with 29 characters. Meet Nell by the fireplace with E and follow the group to the dance floor. Try G to dance, E at the bar for a cup, B to sip and Q to throw. Click to capture or release the pointer. V changes perspective. F challenges Grant, T calls out two opponents and Q switches targets during a fight. Use L to guard. P opens controls. During the party, 1 / 2 / 3 jump between rooms. **0 returns to the labs.**

Web entry points are the default Character Lab, ?combat and ?ivy. Native builds accept the user argument --combat after the Godot argument separator --.

## Shared assets and integration

Read [INTEGRATION.md](INTEGRATION.md) for the Godot and Three.js entry points, tests, data format and build commands. See [NOTICE.md](NOTICE.md) and [motion/CREDITS.txt](motion/CREDITS.txt) for sources.

The 252 entries include eight original Wanderlust tracks, 129 additional Microsoft Rocketbox animations, three CMU boxing recordings, one guard excerpt and 111 strike excerpts. The fight rotates through 14 selected excerpts. Style and contact labels are estimates. The CMU sessions are solo shadowboxing. The opponent's reaction, footwork adjustments, shove, slips, hand poses and knockdowns use procedural motion or physics. Feet can slide, props can intersect fingers, and some one-shot actions jump when the viewer loops them. The training opponent is scripted.
