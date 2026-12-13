# ONE TOUCH VR

One Touch is a **native, standalone Meta Quest VR football game prototype**. It is built with Godot 4.6.2 and OpenXR in `godot-one-touch/`.

The Quest game is an Android APK. It does not run in a web browser and does not use WebXR.

## Current Quest prototype

- OpenXR startup for Quest headsets
- ARM64 Android export
- Training pitch, stands and two goals
- Physics-based football
- Player body and controller-tracked virtual feet
- Left-stick movement and right-stick turning
- Trigger-held foot kicks
- In-headset player/shop menu and score display
- Four selectable football finishes (classic, neon, gold and street)
- Additional boot colour cosmetics
- Three selectable stadium lighting/colour themes (day, night and sunset)
- Pitch markings including penalty areas, six-yard boxes and a centre circle

This is an early playable-demo foundation, not the finished game. Online player movement, live ball synchronisation, 11v11 matches, career mode, AI teammates/opponents, a full shop backend and creator AI are not implemented yet.

## Talo online services integration

The native Godot project is configured to load the **Talo Godot plugin 1.0.0**, installed by the Quest build workflow from the official Talo repository. Version 1.0.0 is selected for the project's Godot 4.6.2 toolchain.

Talo can provide player authentication, presence, relationships, channels and real-time socket messaging. This is a backend foundation for accounts, friends and match-room communication. It does **not** automatically synchronise VR player transforms or authoritative ball physics, and it does not guarantee 5,000 simultaneous players.

**Setup still required:** create a Talo game in the Talo dashboard and provide its game access key through a secure build configuration. Do not commit access keys, passwords or verification secrets to this repository. Until the game key is configured, Talo services will not authenticate players or connect online. The game currently does not have a completed in-headset Talo login/lobby interface or real-time VR movement replication.

Official Talo documentation: https://docs.trytalo.com/1.x

## Firebase lobby backend foundation (legacy / not used for real-time gameplay)

The native Godot project also includes `firebase_backend.gd`, a REST helper for Firebase Realtime Database lobby metadata. It is retained for reference but is not the chosen account/multiplayer service. Firebase Realtime Database is not being used to stream VR physics.

## Build the standalone Quest APK

The active Quest APK workflow is:

`.github/workflows/build-godot-quest.yml`

It builds the native Godot project for Android/Meta Quest using Godot 4.6.2, Java 17 and the Android SDK. The workflow downloads the pinned Talo Godot plugin 1.0.0 before importing the project.

The workflow checks project loading, a headless scene smoke test, APK archive integrity and signing, ARM64 OpenXR loader inclusion, and Quest VR manifest entries.

A green GitHub build confirms automated packaging checks passed. It does **not** prove the app has been tested on a physical Quest headset; headset launch, tracking and controller behaviour still need real-device testing.

## Repository layout

- `godot-one-touch/` — the actual native Quest game.
- `godot-one-touch/firebase_backend.gd` — retained Firebase lobby helper (not the chosen online service).
- `godot-one-touch/addons/quest_manifest/` — Quest-specific Android manifest export plugin.
- `Assets/`, `Packages/`, `ProjectSettings/` — older Unity experiment retained as legacy source; not used by the current APK workflow.
- `discord-cc-bot/` — separate Discord creator-application bot project.

The game to install on the Quest is the APK produced by the native Quest build workflow.
