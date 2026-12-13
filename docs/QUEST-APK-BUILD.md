# Building the ONE TOUCH Quest APK

The current native Quest project is `godot-one-touch/`. The build is handled by GitHub Actions using Godot 4.6.2, Java 17 and the Android SDK.

## Build

1. Open the repository's **Actions** tab.
2. Select **Build One Touch Quest APK**.
3. Run the workflow on the `main` branch.
4. Wait for every step to pass.
5. Download the `One-Touch-Quest3S-APK` artifact from the completed run, or use the APK attached to the matching `quest-build-N` release.

No Unity account, Unity licence file, or Unity secrets are required for this build.

## What the workflow checks

- The Godot project and Quest manifest export plugin load.
- The main scene starts in a headless smoke test.
- The APK is a valid ZIP archive and has a valid Android signature.
- The APK contains the arm64 OpenXR loader.
- The final APK manifest contains the Meta Quest VR category and a launcher activity.

## Important testing limit

A successful workflow proves the automated packaging checks passed. It cannot test the app on a physical Quest 3S. The first real-headset test must still confirm that the app opens in VR, tracking works, and the controllers respond correctly.

The current project is a small training prototype. Multiplayer, career mode, 11v11 teams and the planned creator systems are not implemented yet.
