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

This is an early playable-demo foundation, not the finished game. Online multiplayer, 11v11 matches, career mode, AI teammates/opponents, a full shop backend and creator AI are not implemented yet.

## Build the standalone Quest APK

The active Quest APK workflow is:

`.github/workflows/build-godot-quest.yml`

It builds the native Godot project for Android/Meta Quest using Godot 4.6.2, Java 17 and the Android SDK. No browser or website is involved in launching the game.

The workflow checks project loading, a headless scene smoke test, APK archive integrity and signing, ARM64 OpenXR loader inclusion, and Quest VR manifest entries.

A green GitHub build confirms automated packaging checks passed. It does **not** prove the app has been tested on a physical Quest headset; headset launch, tracking and controller behaviour still need real-device testing.

## Repository layout

- `godot-one-touch/` — the actual native Quest game.
- `godot-one-touch/addons/quest_manifest/` — Quest-specific Android manifest export plugin.
- `Assets/`, `Packages/`, `ProjectSettings/` — older Unity experiment retained as legacy source; not used by the current APK workflow.
- `discord-cc-bot/` — separate Discord creator-application bot project.

The game to install on the Quest is the APK produced by the native Quest build workflow.
