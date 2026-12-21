# Bad Standing • Design brief 03

[Two Thursdays concept book](docs/art/Two-Thursdays.pdf) · [Art direction](docs/art/Art-direction.md) · [Concept gallery](docs/art/README.md) · [Play the prototype](README.md)

## The promise

In September you stand on Prospect Avenue waiting for a guy you barely know to put you on the list at Ivy. In February that same guy is standing in your stairwell asking if he can bring six friends upstairs.

The fantasy is being powerful enough to turn down the most exclusive invitation on campus and still have the best night of your life. Joining a club is a choice. The test of your influence is who still shows up when the club withdraws its support.

## Agreed direction

- A personal free-roam game built on the Godot foundation we share with Wanderlust. Make one night worth replaying on an M2 MacBook Air before expanding the amount of campus you can walk around.
- Princeton in the early 2010s. Preserve the geography, buildings, university rhythms, eating clubs and Bicker. Invent the people and their private lives. Keep fictional scandals distinct from historical claims.
- A protagonist with a defined place in the world and a customizable appearance and personal choices. The motivating fantasy is a tough international outsider moving through old-money circles.
- Aim for photoreal materials, light and movement at street level. Keep the deliberate silhouettes, color and framing of the concept art. At Ivy, you should recognize a friend across the room by the way they stand and catch a change of expression when you step closer.
- Adult comedy, social satire and intimate drama. Give friendship, attraction, hookups, jealousy and breakups as much development attention as combat and campus politics.
- Frequent, replayable brawls with weight, timing, grappling and short-lived injuries. Keep ordinary fights fun and let rivalries draw the player into rematches.
- Use existing technology and licensed content first. Make custom work portable to another club, campus or setting.

## One Godot foundation, two games

We’ve decided to port **Wanderlust** to Godot. Both games will build on the same free-roam systems and asset library. Wanderlust starts with the pleasure of driving a coast road and deciding where to stop. Bad Standing starts with the pleasure of walking into a crowded room and knowing something about everyone in it. Each game should make the other better without requiring the other game to be installed.

Consider the coffee at Friday’s precept. The rival you fought last night has put a cup beside the only empty chair. The player can sit down, pick it up, take a sip and put it back. Wanderlust needs those same movements at a roadside café. A fix for the wrist angle or a chair clipping through the player should improve both scenes. Only Bad Standing needs to know who bought the coffee and why that might be funny.

### What travels between worlds

| Shared in Godot | Defined by each game, place and era |
| --- | --- |
| Terrain, road and building import, world streaming, doors and transitions between streets and interiors | Route, building dates, local architecture, room layouts and which doors open tonight |
| Walking, driving, getting in and out of vehicles, activity cameras, collision and physical reactions | Available vehicles, traffic rules, campus shortcuts and the consequences of starting a fight |
| Rigs, movement clips, clothing attachments, grasping, seating, gaze and crowd behavior | Faces, wardrobe, personal habits, dialogue and relationships |
| Materials, reusable building pieces, foliage, lighting, weather and spatial audio | Local stone, seasonal planting, time of day, music and the sound of a particular room |
| Schedules, witnessed events, persistent identities and saved state | Who remembers the punch, who spreads the story and whether it matters at Bicker |

**How we build it.** Start with a playable scene. Prefer Godot’s physics, animation and navigation tools and well-licensed assets. When both games need a custom system, give it one maintained implementation, a small test scene and a version each game can adopt independently. Keep local rules in data and game scripts. A new setting should be able to change its map, calendar, transport, clothing and institutions without editing the character controller. A 1970s setting, for example, should be able to deliver an invitation by landline without changing how a promise is remembered.

**What exists today.** The [prototype](README.md) runs the Ivy party, Character Lab and Combat Lab in Godot. The party and labs already share characters, motion playback and fighting code. The [animation adapters](INTEGRATION.md) let us compare the same clips in Godot and Three.js during the port. The full Wanderlust migration, shared world and vehicle systems, and persistent campus social simulation are still ahead. The Three.js viewer remains useful for checking existing work during that transition.

**How we judge it.** Use the same short route, crowd and camera changes in native macOS and browser builds. Record frame times, memory, time to first control and visible differences on the M2 Air. Keep the highest visual detail the machine can sustain. Scale distant crowds, shadow detail and reflections first so a slower device still gives the player the same timing, choices and consequences.

## The lead

A middle-class Asian international student. Growing up, he was usually the smartest person in the room. He came to believe that entitled him to run it. Princeton is full of people who grew up thinking the same thing.

He has a scientist’s appetite for an explanation and a private fascination with power. He notices who glances at whom before answering a question. He remembers a throwaway remark three weeks later. In a loud room he gets one person to lean in. People tend to underestimate him until they talk to him alone or pick a fight with him.

His blind spot is the pleasure he takes in being right about people. He can spend an hour figuring out why someone did him a favor and overlook the possibility that they just like him. Let the player decide when he indulges that instinct and when he risks trusting someone.

Appearance and personal decisions remain customizable. Country of origin, field of study and fighting background are still open. His analytical habits and ambition belong to him as an individual.

## Calendar • sophomore fall 2012 through spring 2013

Open in sophomore fall for both the first playable night and the initial campaign. This puts February Bicker within reach while leaving a semester to change the odds. The protagonist has history and very little pull. Establish first year through choices in play. A friend remembers a favor you did him. The first thing he wants to know is whether you’re finally calling it in.

In February 2013, Tiger Inn, Cap and Gown, Cottage and Cannon Dial Elm offered dual Bicker. Ivy and Tower stayed single. The player who wants Ivy has a reason to care about the quality of a friendship long before applications open. Sign-in clubs, independent friends and hosting your own nights remain viable paths to influence. Getting hosed can start a great second act.

Separate a party guest list, the path to membership, and life as a member. A guest can be popular and have no vote. A member can have a vote and no friends. For Ivy, prototype a series of conversations and private assessments. Confirm the exact 2013 procedure before fixing the number and format of interviews.

## The first playable story • Thursday on Prospect

Everything below is a fictional scenario. The goal is to create the conditions for it to happen in play.

**10:40 PM, a dorm room.** Your roommate got you on the list at Ivy. He couldn't get himself on. He wants you to come back for him. You can spend a favor, make a promise or leave him to figure it out. Your decision affects who will have your back later.

**11:20 PM, 43 Prospect Avenue.** Inside, you meet Nell and her friend Bea. They're both adults with their own plans. Nell grew up in a family that talks about eating clubs like inherited property. She catches you watching a quiet senior at the end of the bar. “You’ve been staring at that guy for ten minutes.” He says, “I’m trying to figure out why everyone asks him before they say yes.” She laughs. “Because he’s the only one with a car.” Let her get the better of him. Bea remembers you from a precept where you both got thrown out. She gets the first laugh. Who keeps the conversation going matters as much as who started it.

**12:15 AM, the party turns.** Two guys from the same fraternity start giving your roommate grief if he got in. If he stayed outside, one recognizes you from an earlier pickup game and wants a rematch of a different kind. One belongs to the club. The other is somebody's guest. A joke can end it. A shove can turn it into a fight. Physical play includes stepping off line, guarding, counters, clinching, breaking a grip, and managing two opponents in a crowd. A drink can loosen your tongue earlier in the night and cost you a counter now. The player can win, lose, run, or let a friend intervene.

**1:10 AM, outside.** Maybe all three of you want to head home together. Maybe Bea wants breakfast and Nell stays to help a friend. Each person chooses independently, and leaving together leaves the question of intimacy open. Adult hookups depend on mutual interest and capacity to consent. Let the player experience the anticipation, awkwardness, comedy and aftermath. Someone can be into you and still think you're an asshole.

**Friday morning.** If you fought, there’s a Facebook photo that makes it look like you swung first. The guy you hit has saved you a seat at precept. Find out whether he wants another round, help with the problem set, or someone to split the cost of a broken window. If you kept the peace, the story might be about who left with whom. If you left your roommate outside, you may be the last to hear it.

**Next Thursday.** The same people have plans before you start making calls. You can go back to Ivy or pull together a rival night with a borrowed room, a friend’s speakers and a guest list assembled by text. Bea might have a better offer. Your roommate might help even if nobody else does. A six-person kitchen hangout can become the place everyone wishes they were. Let the player enjoy a small night that stays small, too.

**February.** If you bicker Ivy, a member might ask about a friendship that went sour. What matters is who knows about it and how you answer. If you skip Bicker, make the alternatives just as playable. You may have promised a place at dinner to three people who got hosed.

## How it should feel to play

### Reading people

Keep concrete facts visible on a period phone. Show texts, invitations, plans, favors you agreed to, and what someone actually said. Show uncertainty through behavior. A person can flirt in private, leave your text unanswered, then save you a seat in public. Keep attraction, fear and loyalty scores hidden.

Give the protagonist a small notebook. The player can connect observations and choose a working theory. What he writes can be wrong. A theory can suggest a specific question, introduction or dare. Other characters can surprise him. The same observation can become an act of kindness or an opportunity to gain leverage.

### Fighting for fun

A shove, a challenge or an old rivalry can start a fight. Use fast input response, a readable guard, slips, counters, clinch escapes and throws. The wide camera must keep a second opponent readable in a tight room. Let the player call it off, accept a handshake, or go another round.

A normal loss costs a little time, some pride and maybe a split lip. A normal win might earn a drink, a friend or a rematch. No routine expulsion, week-long injury timers or mandatory disciplinary scenes. Let spectators react to how the player fights. Stepping back when someone is down and piling on should earn different responses.

### Testing power

Give each potential guest a real choice between competing plans. A host can supply the room, music, introductions or an excuse for friends to see each other. Record who extended an invitation and why someone accepted. If a club cancels an event, the people who were there for each other may still meet elsewhere. Use the same rules for dinner, a dorm party, a study group or an off-campus trip.

## Applying the foundation to Princeton

| Need | Adopt or source first | Build once and reuse |
| --- | --- | --- |
| Campus | OpenStreetMap geometry with attribution and license tracking, public elevation data, period maps and photos for comparison, QGIS and Blender | Import buildings and paths in meters, preserve stable place IDs, keep hand corrections separate so new imports don't erase them |
| Architecture | Licensed materials, modular interiors, furniture and vegetation | Reusable masonry, bays, trim, doors, stairs and windows. Hand-author landmarks and distinctive rooms |
| People | A common humanoid rig, licensed motion libraries, Godot animation blending, retargeting and navigation | Wardrobe, gaze, stance, hand placement, expressions, crowd reactions and activity-specific cameras |
| Combat | Godot collision and physics, authored or licensed movement clips | Timing windows, stamina, paired grapples, contact reactions, injuries and bystander decisions |
| Social life | Godot Resources for editable definitions, versioned saves for changing state | Individual memories, preferences, secrets, obligations, confidants, attraction, friendship, favors, social groups and invitations |
| Institutions | Source each school's actual customs | Configurable guest access, sponsorship, applications, interviews and decisions. Give each club its own rules and writing |

Keep a record of asset origin, license, era, scale, modifications and attribution. A reference photo can guide an original model without becoming its texture. A modern building footprint needs a date check. Preserve actual street relationships, approaches, walking routes and sightlines. Where interiors are undocumented, design plausible spaces and mark them as interpretations.

## What makes the simulation work

Store what happened separately from what each person believes. A witness might see the second punch, miss the first, and tell only their roommate. A friend might know the truth and lie for you. Use the same memory system for a broken promise, a kiss, an introduction, or a fight. Give people their own priorities so they sometimes act without the player.

Make influence visible through changed behavior. The first time you arrive, someone looks for your name on a list. Later they wave you in. Eventually they ask whether the person behind you is with you.

Simulate nearby people in detail. Elsewhere, update plans, encounters and messages when time advances. Save meaningful changes and relationships. A student across campus can follow a schedule until something changes their plans.

## Population targets

Start with 12 individually written recurring characters and 36 other persistent students. Give all 48 stable identities, a routine, affiliations and a few meaningful relationships. Bring someone into greater detail when the player gets to know them. Stage the crowd according to room size and measured frame time.

For a full campus, aim toward roughly 5,000 student records and about 100 deeply written roles. Store only meaningful relationships and events. Test a simulated semester at scale separately from rendering a crowded room. These are design targets pending M2 Air measurements.

## Proposed first acceptance test

Build one real route from a dorm through campus to Ivy, a party with about twelve recurring characters and a larger ambient crowd, a morning precept, and a jump forward to one Bicker conversation. Use a tight social camera where eyes and reactions are legible, a wider combat camera that keeps both threats in view, and a trailing camera on the walk home.

1. Play the same night three ways. Talk your way out, win a fight, and lose one. Each run must produce a different believable morning and a playable way forward.
2. Leave with both women, one, or neither across different runs. Each decision should make sense from that person's earlier behavior. The fight result alone must never determine the outcome.
3. Have a witness spread a misleading story. Confirm that someone with no connection to the witness doesn't magically know it.
4. Move the same party to a dorm common room. Change its host, guests, furniture, access rules, music and dialogue without editing combat or relationship code.
5. Run two competing Thursdays with the same cast. Take club access away on the second night. Friends should be able to bring the party somewhere else, and guests who only wanted the venue should make other plans.
6. Lose a fight and get right back to playing. Check that a rematch is available without having to reload.
7. Measure performance on the actual MacBook Air in the busiest room before committing to campus-wide detail.
8. Run the coffee interaction at precept and in a Wanderlust café with the same character rig and interaction code. Change the chair height and cup placement. Check the feet, wrist, grip and release in both scenes. The rival’s reason for saving the seat should stay entirely in Bad Standing.

## Research trail

- [Princeton Alumni Weekly, December 2012](https://paw.princeton.edu/article/multiclub-bicker-some-limits-return-street-february) and [April 2013 follow-up](https://paw.princeton.edu/article/brief-44) document the transition to dual Bicker.
- [The Daily Princetonian on Ivy's 2017 process](https://www.dailyprincetonian.com/article/2019/02/ivy-club-cards) gives later evidence of interviews and assessments. Use it as a lead for period research.
- [Ivy Club history and address](https://princetoneatingclubs.org/portfolio-item/ivy-club/) and a [dated 2012 CC0 exterior photograph](https://commons.wikimedia.org/wiki/File:Ivy_Club_Princeton.JPG) provide a starting point for the building.
- [Mapping Princeton, July 2012](https://www.princeton.edu/news/2012/07/09/video-feature-mapping-princeton) identifies historic maps and aerial imagery. [OpenStreetMap licensing](https://www.openstreetmap.org/copyright) governs reuse of its map data.
