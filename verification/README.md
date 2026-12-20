# Checks on this build

Linux x86_64, Godot 4.7.2 and desktop Chromium with software rendering. This is functional evidence only. The results are not measurements of Apple Silicon performance.

- motion.txt covers 12 appearances, all 252 reachable motions sampled per compatible rig group, wrist limits, AnimationPlayer agreement for three motions, the 14 selected strikes and shove at 0.98 m separation, distance rejection, guarding, sparring and reset.
- party.txt covers the playable night, including party interactions, a parry triggered by the actual prompt, counter, win, two opponents, loss and physical knockdown recovery.
- wanderlust.txt compares the right middle knuckle at 42 percent of each compatible clip on m08 and f03, using the existing Wanderlust src/cast.js applyClip via Vite SSR and the Three AnimationMixer adapter before hand filtering. Both used the same GLB. Shared boxing clips count once per rig. This tests format and sampling agreement on one pose per clip. It does not establish animation quality throughout a whole clip.
- The exported Web game was launched in Chromium, including both labs, the party and return to the labs. The self-contained HTML also ran from a local HTTP server. The standalone Three viewer was exercised with m08, pf, a dance, a complete-round selection and a single-strike selection.
- The Mac ZIP passed archive validation. The universal executable includes x86_64 and arm64. The resource pack started in a Linux headless Godot process. No macOS execution or Apple notarization was performed.

One fresh import on Linux with the Godot 4.7.2 editor crashed while importing both fonts in parallel. A second import succeeded. The packaged project disables parallel editor imports to avoid the race. This affects the editor import step only.
