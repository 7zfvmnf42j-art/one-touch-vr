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


---

# Historical One Touch requirements gathered across earlier chats

This section captures earlier decisions and requests so they are not lost. It is a product specification/backlog, not a statement that every feature is already built. Latest explicit directions take priority when requirements conflict.

## Product identity and delivery constraints
- The game is **One Touch VR / One Touch**. “Half Time VR” and “Halftime” are outdated names.
- Target: native standalone **Meta Quest 3S**, using the existing Godot 4.6.2 + OpenXR project. Do not replace it with a browser-only/WebXR demo or assume the user has a PC.
- The user primarily works from an iPhone 12 and Quest 3S, has no PC, and wants a free/low-cost workflow wherever practical.
- First priority is a genuinely playable Quest APK: VR pitch, controllable player, kickable football, counted goals, playable training match and working in-headset menus. Multiplayer/leagues follow the playable core.
- Give truthful progress updates before APK testing. Distinguish source-added, build-passed and physical-headset-tested. Never claim a feature is done unless implemented.
- Keep Quest 3S performance stable. Aim for detailed, polished football presentation without uncanny/obviously AI-looking models or unauthorised copied assets.

## Player rig, controls and football
- Preserve the VRFS-like controller-foot approach: each controller directly drives its corresponding boot. No visible hands instead of boots, forced knee constraints, stuck feet, feet spawning far from the player, or automatic gait fighting controller movement.
- Support free foot movement, high kicks and overhead-style contact where physically reasonable. Movement and kick direction must follow input.
- Improve full player presence with a coherent stylised body, arms, legs, boot-shaped feet, sensible proportions and animations. Avoid the camera appearing inside the player's body.
- Ball should be responsive and kickable while moving; support ground shots, volleys, rolling, bounce, spin/curl and goal scoring. Root-cause turning, movement and ball-contact bugs.
- Include goals, goalkeeper/opponent where needed, match reset, score/time, boundaries and clear goal feedback.

## Menus, modes and training
- Menus are in-game VR menus operated with a pointer/controller. Use familiar VR-football usability but a distinct One Touch visual identity; do not copy VRFS exactly.
- Hub sections requested: Play, solo/training, multiplayer/friends, map select, locker, profile, settings, shop/bundles, trophy room, tutorial, creator/CC and in-game Discussion Room.
- Add a proper loading transition before the pitch appears; hide the pitch/board while the selected map loads. Support map switching and clean return to hub.
- Training drills/tutorial should teach dribbling, shooting, passing, volleys and controller-foot skills.
- Profile should show player name, Player ID, rating and legitimate statistics. Do not fabricate ratings or stats.

## Maps, stadiums, awards and visuals
- Build a dedicated Ballon d’Or/awards hall map, not just a trophy icon in a menu.
- Awards requested: Ballon d’Or, World Cup, Champions League/Champions Cup, Europa League/Europa Cup, FA/National Cup, league trophy, Golden Boot and Golden Glove. Use legally usable assets or original inspired designs where exact meshes/logos are not licensed.
- Trophies should be physical objects players can grip, lift, carry and return to stands, with sensible scale, collisions and grab points.
- Improve stadiums, goals, pitch, lighting, crowds and player models within Quest 3S performance limits. Use original One Touch branding, not unauthorised real-club branding.
- Include themed/event maps such as Christmas presentation when requested. Keep the seasonal One Touch logo presentation, including the Christmas version requested through 2027, until asked to change it.

## Multiplayer and networking
- Long-term online VR football goal: 1v1 through 11v11. Start with a reliable small test group (earlier target around four testers), then scale only after load/latency testing.
- Add private/friends rooms, IDs, team selection, ready state, match start/end, join/leave and reconnect handling.
- Evaluate genuinely free/low-cost networking and relay options. Do not promise unlimited free servers or 5,000 concurrent users without verified limits, pricing and load tests.
- Synchronise players and match state, especially ball physics and goals. Server-authoritative results and anti-cheat are needed before ranked play.
- Add ranked/world rankings and leagues only after reliable match results and identity exist.

## Identity, creator programme and CC badges
- Give every account a unique server-issued Player ID in the requested A-001 style. Prevent duplicates. Protect the owner role server-side; do not rely on a client-editable ID.
- CC applications measure **all-time views**, not average views. Staff approve or reject applications; no automatic badge based only on self-reported totals.
- Latest requested CC ranks: **Bronze, Silver, Platinum, Diamond, Sapphire and Emerald**. The earlier Gold tier is not in this latest list. **Verified** is a separate status.
- Bronze threshold: **2,500 all-time views**. Verified threshold: **1,000 followers**. Preserve these unless the user changes them.
- Application collects creator/platform links, evidence and all-time view/follower totals, then shows pending/approved/rejected status. Staff make the decision.
- Creator badges can appear in-game and on community profiles. Add the requested co-developer badge for **Decelio** through a protected owner/admin grant.

## Owner/admin tools and moderation
- Owner/admin panel requested for issuing approved badges, cosmetics/items and credits, managing CC applications and community moderation.
- Owner/staff powers must be checked on the backend and logged. A hidden button or hard-coded client string is not security.
- Add audit history for grants, removals, approvals, mutes/bans and privileged actions.
- Add reporting, mute/block and staff moderation for chat and multiplayer, with spam controls and safe handling.

## Locker, cosmetics, shop and bundles
- Locker displays equipped boots, kits, badges and cosmetics on the player.
- Support original custom kits, boots, badges and designs. Club-inspired colourways/Easter eggs are okay, but avoid protected names/logos and branded boot marks without permission.
- User asked about bundles and who receives the money, noting a card is attached to their VR account. Price labels are not checkout. Before any sales, verify platform merchant/payment recipient, guardian/platform requirements, store rules, fees and entitlement delivery. Do not collect card details in One Touch.
- Include planned free giveaways/rewards with recorded eligibility and inventory grants.
- Do not call existing bundle price labels working purchases until approved checkout and server-verified entitlement delivery are implemented and tested.

## In-game community and separate website
- Add a **Discussion Room inside the game**. User explicitly clarified this means in-game, not just Discord. Include live chat, general conversation, match/competition discussion, suggestions, announcements, player identity, report/mute/block and staff moderation.
- User also requested a real One Touch website/community platform, not merely an information page: accounts/profiles, creator applications, approved custom kit/badge requests, publishing/sharing custom boots/kits/badges/stadiums/cosmetics, free giveaways and useful game/community information. Treat this as a connected but separately deployed web project, not as part of the Quest APK.
- Discord can complement the in-game room, not replace it. User supplied invite https://discord.gg/H2z4CzHb3 and wanted moderation/match bots and creator application workflow; verify the invite before showing it publicly.
- Public website information should be viewable without forcing login; account-only actions (submissions, publishing, profile management) can require authentication.

## Camera, sharing and release
- Add an in-game camera/photo mode. App-local saving is a first step; Quest Gallery export requires tested native Android/Quest integration.
- Make builds shareable with copyable tester links. Check APK install/package conflicts instead of ignoring failures.
- Private APK testing comes before public store release; store submission only after stability and platform review.

## Exclusions and corrections
- Do not fold Great Leighs FC, FM roleplay, Roblox “Steal a Dog” or unrelated chats into One Touch.
- Do not replace the native Quest game with a browser demo.
- Do not claim website, checkout, real-time chat, AI creator, secure admin, production multiplayer, 11v11 or Quest Gallery export exists until implemented and tested.
- Do not remove working VR features while improving other systems.
- Do not copy VRFS menus/assets exactly; take inspiration from interaction patterns while retaining One Touch's identity.
- Preserve corrections: One Touch (not Half Time/Halftime); Discussion Room is in-game; CC uses all-time views (not averages); staff approve applications; latest CC tiers exclude Gold and include Sapphire.

## Historical playable milestone
An earlier conversation recorded a playable Quest 3S training build and the user confirmed “It works!” at that time. Historical Actions run: https://github.com/7zfvmnf42j-art/one-touch-vr/actions/runs/49034149627 . This does not prove the current branch or APK passes. Canonical repository: https://github.com/7zfvmnf42j-art/one-touch-vr
