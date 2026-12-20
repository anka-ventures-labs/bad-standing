# Sharing motion between games

Use the same cast and motion directories for both engines. The adapter targets the Microsoft Rocketbox Bip01 rig. Alternate appearances pm and pf reuse m07 and f03 geometry. Actors can use different proportions. A different bone hierarchy or local rest axes require retargeting before these poses will match. The Godot game uses the original 81-bone import order for its contact and prop landmarks.

## Godot 4.7.2

Copy cast/ and motion/ to the other project root, retaining both license files. Set the export include filter to include motion/*.bin, motion/*.json, motion/*.txt, cast/*.bin, cast/*.json and cast/LICENSE.md. Keep the meshes and textures in the export. The packed sampler is independent of the room, character controller, UI and combat scene.

```gdscript
const Bank = preload("res://motion/bank.gd")
var bank

func prepare(skeleton: Skeleton3D):
    bank = Bank.new(skeleton)

func sample_pose(phase: float):
    bank.reset()
    bank.apply("m_walk", phase)
    bank.apply("m_drink_idle", phase, 0.9, true)
    bank.ease_hands(30.0)
```

Phase runs from 0 to 1. For loops use elapsed seconds modulo clip duration, divided by duration. For locomotion with recorded travel, use distance traveled divided by travel, modulo one. The final two arguments to apply are blend weight and upper-body mask. Use the f_ equivalents for the female clips. Boxing clips work with both groups.

For a partial port that already uses AnimationPlayer, build a small native AnimationLibrary once per skeleton layout and path. Both AnimationPlayer and AnimationTree can then play the tracks. Build only the actions needed in this location. The direct sampler caches up to 26 packed files and avoids building a whole library in memory.

```gdscript
var origin = player.get_node(player.root_node)
var library = bank.make_library(
    ["m_walk", "m_drink_idle", "box1_338"],
    origin.get_path_to(skeleton),
    ["m_walk", "m_drink_idle"])
player.add_animation_library("shared", library)
player.play("shared/box1_338")
```

Avoid driving the same bones with two full-body players in one frame. Native tracks contain raw poses. Apply any hand correction after animation and before attaching props. thursday/actor.gd shows the combined walk, idle, drink and dance layers. thursday/bout.gd owns the Godot fight state and calls an actor's boxing(), landmark() and ragdoll interface. lab/main.gd and thursday/night.gd demonstrate the same controller in two venues. To reuse the full actor keep thursday/, scripts/, surfaces/ and art/ with the two shared directories. To use the controller alone provide the same actor and sound interfaces.

## Three.js and Wanderlust

The Three distribution is ready to serve locally. Run `python3 -m http.server 8000 --bind 127.0.0.1` in the directory containing index.html and open http://127.0.0.1:8000/. The viewer loads the same GLBs and packed tracks on demand. It previews body motion without the Godot props, simulation or party.

In a Vite project put the two asset folders under public/shared/ or map the existing files there while building. Copy bridge/player.js into the source tree and use Three.js 0.187.0. In the standalone distribution, player.js sits beside index.html. If the game already ships the cast, retain just one copy and point the loader at it. Wanderlust's src/cast.js can take a decoded clip directly.

```js
import {library, handFilter, toAnimationClip} from './player.js'
import {applyClip} from './cast.js'
const bank = await library(new URL('/shared/', location.origin))
const id = bank.moves.cross.takes[0]
const clip = await bank.load(id)
const filter = handFilter(model) // construct in the rest pose
function pose(phase) {
  filter.restore()
  applyClip(model, clip, phase)
  filter(15)
}
```

Use toAnimationClip(id, clip) with THREE.AnimationMixer in a conventional Three project. Call filter.restore() before mixer.update(dt) and filter(limit, fingerRelease) after. See bridge/viewer.js. The Three adapter shares motion data, wrist adjustment and attack definitions. Godot runs the playable combat simulation. Transferring the full fight to a browser-native Three game would still require binding the attack rules, controller and collisions to that game.

## Data and sources

- cast/rocketbox.json holds the eight original tracks and character metadata. motion/social.json and motion/boxing.json map keys to names, ordered bones, durations, provenance and source digests. The derived boxing start and end values use source frame numbers at 120 Hz. Output boxing samples use 60 Hz. The social tracks use 30 Hz.
- Each clip_KEY.bin begins with little-endian uint32 frame count and bone count. Then come frame-count triples of float32 root positions in metres, then frame-major signed int16 local quaternion components (x, y, z, w). Divide by 32767 and normalize. Straight-line travel was removed. Godot uses spaces in bone names, Three GLTFLoader uses underscores.
- motion/moves.json stores take IDs, player duration in seconds, typical first-contact fraction for cues, reach in metres, base damage and stamina. A shove uses a procedural two-hand pose. The cue is independent of the actual swept contact check. Guard, counter, AI and intoxication modifiers live in bout.gd.
- Attribution and redistribution information is in motion/CREDITS.txt, cast/LICENSE.md and NOTICE.md. The Three build includes vendor/LICENSE. Keep notices with copied assets.

## Rebuild and test

All converted data is bundled. Run these commands from the Godot project directory.

```sh
godot --headless --import
godot --headless --fixed-fps 60 -s tests/motion.gd
godot --headless --fixed-fps 60 -s tests/night.gd
mkdir -p ../builds/Web/motion
godot --headless --export-release Web
python3 tools/build_three.py ../builds/Web/motion/three /path/to/node_modules/three
```

Use matching Godot templates for export. For the single-file HTML run tools/offline.py from the directory above the project after copying art/*LICENSE.txt, cast/LICENSE.md, NOTICE.md and motion/CREDITS.txt beside the Web index.html.

To regenerate sources, use Python with NumPy, SciPy, curl and FBX2glTF from fbx2gltf@0.9.7-p1. The importers write to the adjacent motion directory. Run them from an empty scratch directory outside the project so cached FBX and AMC files stay out of Godot. Only rebuild in a working copy.

```sh
python3 /path/to/MotionLab/tools/rocket.py /path/to/FBX2glTF
python3 /path/to/MotionLab/tools/boxing.py
```

The importer pins Microsoft source revision and verifies Git blob IDs. The boxing importer checks the four CMU source files against the original SHA-256 digests. tools/rig.json is the reference rest pose from m08, regenerated with `godot --headless -s tools/rig.gd` from the imported project.

### Web preview with resumable downloads

For the hosted preview use the following steps in place of the plain Web export above. Run from MotionLab with Godot 4.7.2 and its Web release template installed. Keep the staging directory outside the project. Generate the single-file offline version separately from a plain Web export.

```sh
python3 tools/web_export.py ../web-staging
python3 tools/web_delivery.py ../web-staging ../builds/Web/motion
python3 tools/build_three.py ../builds/Web/motion/three /path/to/node_modules/three
```

Serve the resulting directory over HTTPS or localhost. The link with ?ivy uses the party pack directly. Key 0 navigates to ?labs to load the full library. The default URL and ?combat use the full lab pack. The export runs in a temporary copy, enables WebP compression for web textures and includes only party and combat motions in the direct club pack. Keep the file list in web_export.py up to date when adding gameplay clips. Native builds and source textures stay unchanged.

The shell downloads compressed content in parts of up to 950,000 bytes. Each piece is validated by size and SHA-256, with four attempts per piece. Cache Storage lets the retry button reuse validated pieces where available. The preview requires a modern browser with WebGL 2 and DecompressionStream.
