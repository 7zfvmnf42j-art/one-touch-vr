# ONE TOUCH VR

One Touch is being built as a native Meta Quest VR football prototype. The current APK project is **Godot 4.6.2** in `godot-one-touch/`.

## Current Quest prototype

- OpenXR startup for Quest headsets
- Arm64 Android export
- Training pitch, stands and two goals
- Physics-based football
- Player body, tracked controller-driven virtual feet
- Left-stick movement and right-stick turning
- Trigger-held foot kicks
- Basic player/shop menu and score display

This is an early playable-demo foundation, not the finished game. Online multiplayer, 11v11 matches, career mode, AI teammates/opponents, a full shop backend and creator AI are not implemented yet.

## Build the Quest APK

The only active Quest APK workflow is:

`.github/workflows/build-godot-quest.yml`

It uses Godot 4.6.2, Java 17 and the Android SDK. No Unity licence or Unity secrets are required.

The workflow checks:
- Godot project and editor-plugin loading
- A headless scene smoke test
- APK archive integrity and Android signing
- Arm64 OpenXR loader inclusion
- Quest VR manifest category and launch activity

A green GitHub build confirms the APK passed those automated checks. It does **not** prove the app has been tested on a physical Quest headset; headset launch and controller behaviour still need real-device testing.

## Repository layout

- `godot-one-touch/` — current native Quest game project.
- `godot-one-touch/addons/quest_manifest/` — export plugin that adds the Quest-specific manifest entries during Godot export.
- `Assets/`, `Packages/`, `ProjectSettings/` — older Unity experiment retained as legacy source; it is not used by the current APK workflow.
- `docs/index.html` and `website/` — older browser/WebXR experiments, not the native Quest game.
- `discord-cc-bot/` — separate Discord creator-application bot project.

Do not use the old Unity or browser experiments as the current Quest APK build.
