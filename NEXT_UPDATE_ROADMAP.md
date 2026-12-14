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
