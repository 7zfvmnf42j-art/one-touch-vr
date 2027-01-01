# One Touch — Next Update Roadmap

This is the implementation plan for the next development session. These are planned features, not features currently shipped in the Quest APK.

## Release goal

Do not publish another APK as a finished visual overhaul until the changes below are implemented and the Quest build checks pass. Build 124 remains the latest verified APK baseline.

## Priority 0 — Fix the visual foundation

- Replace placeholder capsule/box player parts with a coherent footballer character model and consistent proportions.
- Improve stadium materials, pitch detail, lighting, goals, stands and crowd presentation while keeping Quest 3S performance in mind.
- Review first-person camera placement so the view is not obstructed by the avatar.
- Improve the VR leg rig and controller-to-foot mapping; validate movement direction and foot alignment.

## Priority 1 — New gameplay systems

### Ghost Training
- Record a player's movement and ball touches during a training attempt.
- Replay the attempt as a translucent ghost.
- Allow a new attempt to be compared against the ghost.
- Keep recordings local initially; do not imply online sharing is available.

### Changing Pitch Conditions
- Add selectable dry, wet and windy training conditions.
- Tune ball roll, bounce and flight consistently for each condition.
- Keep the default match mode predictable until physics are validated.

### Fan Creator
- Let players choose from safe, predefined banner layouts, colours and club text.
- Display the selected banner in the stadium.
- Avoid arbitrary uploaded text or images in the first version.

### Free Kick Laboratory
- Add a dedicated practice setup with a wall and target zones.
- Show a post-shot trajectory trace and basic shot feedback.
- Reuse the existing ball and kick system.

### Interactive Stadium
- Add accessible walkable areas such as tunnel, changing room and dugout as separate, performance-conscious spaces.
- Keep the pitch playable and avoid loading all areas at once.

### Player DNA
- Track match/training statistics such as touches, completed dribbles, shots and saves.
- Derive a descriptive play-style profile from actual recorded statistics.
- Do not invent ratings or claim statistics that were not recorded.

### Ball Collection
- Add selectable ball appearances with clear previews.
- Keep cosmetic changes visual only; do not let cosmetic selection change competitive physics.

### Creator Challenges
- Allow players to build challenges from approved templates: target shooting, dribbling gates and timed control drills.
- Store challenge definitions locally first.
- Add online publishing only after moderation, storage and backend support exist.

## Additional unique systems

- Footprint Replay: show a simplified trail of the player's foot positions during a training attempt.
- Crowd Reaction System: trigger crowd reactions for supported match events such as goals, saves and skill moves.
- Club Identity: allow club colours, chants from an approved audio set, and stadium presentation choices.
- Goal Replay Studio: capture match event data and offer replay camera views once stable replay recording exists.

## Definition of done for each feature

1. Implement the feature in the Godot project, not just as a menu label.
2. Add a clear in-game way to use it.
3. Run the headless Godot scene smoke test.
4. Export and verify the Quest APK.
5. Test on a physical Quest 3S before describing the feature as headset-tested.
6. Keep the previous known-good APK available until the new build is verified.

## Current baseline

- Latest verified source/build at roadmap creation: Build 124.
- Build 124 passed the automated Godot, APK package, Quest manifest and signature checks.
- A physical headset test has not been confirmed.


---

# One Touch full comeback scope — 1 January 2027

This section records the requested full feature set. A checklist entry is not a claim that the feature is already implemented. The existing Godot project must be changed and tested for each item before it is marked complete.

## Verified starting point from source inspection

- The active game is Godot 4.6.2 under `godot-one-touch/`; the old Unity folders are legacy material.
- A VR hub/menu, player profile, local player ID, controller-tracked boot visuals, training tutorial, three map themes, basic ball rigid-body physics, and an eight-award trophy room are present in source.
- Trophy grip/release logic is present, but it has not been confirmed working on a physical Quest 3S.
- The current trophy shapes are procedural placeholders/original low-poly designs, not detailed imported award models.
- The current CC form submits a pending Bronze request with no evidence URL field supplied by the UI. Its displayed tier list does not match the latest requested tier list.
- The bundle screen displays prices and descriptions, but source explicitly says checkout is not connected. No purchase is to be represented as working until a platform-approved checkout is integrated and tested.
- The online room code uses Supabase room records and a WebSocket broadcast foundation. This is not proof of authoritative shared ball physics, reliable player replication, matchmaking, or 11v11 readiness.
- The local admin panel is not a secure server-authorised gifting system. Client-side owner checks must not grant real online privileges.
- The in-game camera saves app-local PNG files; exporting to the Quest Gallery needs a native Android bridge.
- Creator tools currently report that the AI service is not connected.

## P0 — Protect the playable VR foundation

- Preserve the current controller-to-foot control scheme: left controller drives left boot, right controller drives right boot; no unwanted knee constraints or automatic gait replacing the tracked feet.
- Fix and test foot placement, orientation, reach, kick contact and turning on Quest 3S.
- Keep the player model stylised and readable rather than uncanny; replace placeholder body parts with a coherent, performant footballer rig.
- Validate the ball's rolling, bounce, curl, volleys and moving-player kicks; test contact at different frame rates.
- Keep the in-game pointer menu, loading screen, player profile, map selection and tutorial working.
- Add a proper match reset and test goals, boundaries and score/time behaviour.

## P1 — Awards hall and maps

- Build a dedicated awards hall/map with eight liftable, clearly labelled original award models: Ballon d'Or-inspired award, World Cup-inspired trophy, Champions Cup, Europa Cup, National Cup, League Trophy, Golden Boot and Golden Glove.
- Use original models and names/artwork where required; do not copy protected trophy meshes or competition branding without permission.
- Improve trophy materials, silhouettes, scale, collision/grab positions and placement after release.
- Add an awards display for winners only when a real results/winner record exists.

## P1 — In-game Discussion Room

- Add a room inside One Touch, separate from Discord, with live text chat.
- Add distinct channels for general chat, match/competition discussion, suggestions and announcements.
- Show player display name and Player ID; support pagination/history and refresh/reconnect states.
- Add report, mute/block and staff moderation tools; validate message length and rate limits.
- Store messages through a backend with row-level security and server-side moderation permissions. Do not ship a fake local chat and call it live.

## P1 — Player identity, CC and creator systems

- Assign every account a unique server-issued Player ID in the requested A-001 style; do not trust a client-supplied ID.
- Reserve owner powers for a verified owner account using server-side role checks, not a hard-coded client string.
- CC ranks requested: Bronze, Silver, Platinum, Diamond, Sapphire and Emerald. Verified remains a separate staff-reviewed status.
- Bronze eligibility: 2,500 all-time views. Verified eligibility: 1,000 followers. Assess all-time views, not average views. Staff approve or reject applications.
- Add application evidence links and the all-time view/follower fields; show pending/approved/rejected status.
- Add secure staff tools for badge awards and audit logs. Add the requested co-developer badge for Decelio only after the owner grants it through a protected admin action.
- Make kit, badge and stadium creator tools real workflows; AI generation stays labelled unavailable until a secure service is connected.

## P1 — Multiplayer and free networking

- First prove a stable 2–4 player test room with player join/leave, reconnect, teams, presence and synced positions.
- Make the server authoritative for match state and ball results; separate reliable chat/events from frequent movement updates.
- Add match sizes progressively: 1v1, 2v2, 3v3, 4v4, then larger formats up to 11v11 only after load and latency tests.
- Compare free/low-cost relay and hosting options before choosing. Do not promise free hosting or 5,000 concurrent users without measured capacity and a cost plan.
- Add friend/private room codes, team selection, ready state and match start/leave flows.

## P2 — Game modes, presentation and progression

- Add solo/training, multiplayer, maps, locker, profile, settings and a complete in-game discussion entry point to the hub.
- Add training drills for dribbling, shooting, volleys, passing and controller-foot skills.
- Add a match loading transition that hides the pitch until the selected map is ready.
- Add an in-game photo camera; save locally first, then implement Quest Gallery export with the required Android bridge.
- Improve stadium, goals, crowd, lighting and player animations within Quest 3S performance limits.
- Add player statistics and rating only from recorded match data; do not fabricate stats.
- Add cosmetic bundles and a shop only after a safe, platform-compliant checkout and entitlement verification are available. The existing price labels are not a functioning store.
- Add owner gifting of cosmetics/badges/credits only through server-verified admin actions with audit records.

## Delivery gates

For every feature: inspect current source, make the smallest safe change, run Godot parse/import and headless scene smoke tests, run the Quest APK workflow, inspect its result, and then test the APK on a physical Quest 3S. Mark each feature as source-added, automated-test-passed, or headset-tested; never treat those statuses as interchangeable.
