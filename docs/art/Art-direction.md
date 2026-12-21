# Two Thursdays • Art direction 01

The seven numbered PNGs are original generated concept studies for Bad Standing. They show one possible playthrough. The art book pairs each with a camera question. The playable prototype still uses its original geometry.

## Character continuity

Use 01 for facial identity and 02 for the gameplay silhouette. The lead is 21 in this treatment. His nationality and field of study remain open. Build him at human scale. His confidence comes through relaxed shoulders, measured eye contact and pauses. Keep the eyes natural, the brows mobile and the hair in distinct sculpted masses that survive a wide camera.

Use the full-length views for gear. The bag hangs from the left shoulder to the right hip. Ignore the reversed strap in the bust sketch. Attach the silver watch to his left wrist. Give the shirt, sweater, jacket and satchel separate meshes with compatible attachment points. During the first party, leave the sweater and bag at home and check the jacket at the door. Carry the pale-blue sleeves and brown boots through the brawl.

Nell's green, Bea's burgundy and the rival's salmon should read across a room. Echo each hue in a different garment on a later day. Their personalities live in their reactions. Let Bea notice the joke before the player speaks again. Let the rival look at the empty chair, make eye contact and wait. His offer of coffee belongs to one branch of the story.

## Camera experiments for Godot 4

These are starting values for a 16:9 test using Camera3D with KEEP_HEIGHT and a 1.8 m character. Measure in engine and adjust. Save profiles by activity so other settings can share the camera behavior.

| Activity | Vertical field of view | First placement | What should stay visible |
| --- | --- | --- | --- |
| Walking | 64° | 3.2 m behind the player, 1.7 m up, offset toward the right | Player on the left third with feet clear and a readable path ahead |
| Arrival | 45° | Place a camera along the wall and frame the distant doorway past the player's profile | Phone, line, person checking names |
| Conversation | 38° | 1.6 m from the center of the group at eye height | Three eyelines and the rival beyond them |
| Fight | 52° | Start 4.5 m from the midpoint, 2.2 m up, widen as a third person approaches | Both fighters' feet, hands and a flanking threat |
| Precept | 40° | Behind the lead's left shoulder, focus across the seat | Chair back, bandage and cup |
| Host | 46° | From the corridor, looking past the guest | Host in the light and two returning friends |

During combat, give the player movement priority. Test against a wall and beside a table. Keep the hearth on the left at the transition and ease back to exploration once the opponent disengages. Never let the camera crossing the line between fighters reverse movement input.

## First production test

1. Block out one common room in meters with a fireplace, an arch, windows and a doorway. Start with movable furniture and one simple collision shape per piece. Separate the historic surfaces from the room's activity markers.
2. Bring in one shared humanoid rig and test a licensed walk, idle and dodge. Check foot planting, shoulder clearance and elbow positions before investing in clothing. Reserve custom posing for the joke, the slip and the chair offer.
3. Use baked lighting for the room and a small number of local lights for faces. Keep crowd movement away from the gap between the principal characters. Test a low-detail audience behind the playable area.
4. Measure the same 60-second path with 3, 12 and 24 visible students on the M2 Air at 1080p. Record frame times, memory and motion during the camera change. A proposed first target is 30 fps with 12 guests. This has not been benchmarked.
5. Restage the gathering in the dorm using the same actors, conversation markers and invitation rules. Keep the dramatic change in who controls the door visible without an interface.

## Source photographs

- References/Ivy_Club_Princeton.JPG — [Smallbones, 18 February 2012, CC0](https://commons.wikimedia.org/wiki/File:Ivy_Club_Princeton.JPG). Reference for the street elevation at 43 Prospect Avenue. The crowd and events are fictional.
- References/Blair.jpg — [Julian Lupyan, 1 November 2025, CC0](https://commons.wikimedia.org/wiki/File:Blair_Arch,_Princeton,_New_Jersey.jpg). Reference for the courtyard face. Check period landscaping, routes, dimensions and adjacent structures separately before modeling.
- No floor plans or measured elevations have been inferred from these photographs. The classroom, dorm and club interiors are design proposals.
