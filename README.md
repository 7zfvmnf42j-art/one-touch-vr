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

This is an early playable-demo foundation, not the finished game. Online player movement, live ball synchronisation, 11v11 matches, career mode, AI teammates/opponents, a full shop backend and creator AI are not implemented yet.

## Firebase lobby backend foundation

The native Godot project now includes `firebase_backend.gd`, registered as the `FirebaseBackend` autoload. It provides REST helpers for creating, reading, listing, joining and leaving lobby records in Firebase Realtime Database.

Before it can connect, configure these project settings in Godot:

- `one_touch/firebase_database_url` — the HTTPS URL of your Firebase Realtime Database.
- `one_touch/firebase_auth_token` — a valid Firebase ID token if your database rules require authentication.

**Security:** do not make the database publicly writable. Set Firebase Realtime Database rules so users can only read/write the lobby records they are authorised to access. Never put a Firebase service-account key in the Quest app.

**Important limitations:** this is lobby metadata plumbing only. It does not yet provide player accounts, token refresh, a public matchmaking UI, dedicated match servers, real-time player/ball movement, or a 5,000-concurrent-player guarantee. Firebase Realtime Database is not being used to stream VR physics. A separate real-time match networking/server layer is still required.

## Build the standalone Quest APK

The active Quest APK workflow is:

`.github/workflows/build-godot-quest.yml`

It builds the native Godot project for Android/Meta Quest using Godot 4.6.2, Java 17 and the Android SDK. No browser or website is involved in launching the game.

The workflow checks project loading, a headless scene smoke test, APK archive integrity and signing, ARM64 OpenXR loader inclusion, and Quest VR manifest entries.

A green GitHub build confirms automated packaging checks passed. It does **not** prove the app has been tested on a physical Quest headset; headset launch, tracking and controller behaviour still need real-device testing.

## Repository layout

- `godot-one-touch/` — the actual native Quest game.
- `godot-one-touch/firebase_backend.gd` — Firebase Realtime Database lobby helper.
- `godot-one-touch/addons/quest_manifest/` — Quest-specific Android manifest export plugin.
- `Assets/`, `Packages/`, `ProjectSettings/` — older Unity experiment retained as legacy source; not used by the current APK workflow.
- `discord-cc-bot/` — separate Discord creator-application bot project.

The game to install on the Quest is the APK produced by the native Quest build workflow.
