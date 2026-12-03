# ONE TOUCH VR

A new, original VR football game for Meta Quest, starting with Quest 3S.

## First demo target
- A 30 x 20 metre training pitch with halfway line, centre circle and penalty-area markings
- Two colour-coded goals with scoring triggers
- A physics-based football
- A first-person OpenXR player prototype
- Left thumbstick movement and right thumbstick turning
- Controller-trigger kick prototype
- A score display positioned in front of the VR camera

## Current project status
This is an early Unity source project, not an installable game yet. The source has not been compiled in Unity or tested on a Quest headset, so the demo is not confirmed playable and there is no APK in this repository.

## Requirements
- Unity 6 (6000.0.40f1)
- Android Build Support, Android SDK & NDK, OpenJDK
- XR Plug-in Management and OpenXR Plugin
- Input System package (included in the project manifest)

## Create the training scene
1. Open the project in Unity 6 and wait for packages to resolve.
2. Switch the project to the Android build platform.
3. In Project Settings > XR Plug-in Management, enable OpenXR for Android and configure the Quest-compatible interaction profile available in your installed OpenXR package.
4. From the Unity menu, select **ONE TOUCH > Build Training Scene**.
5. Check that `Assets/Scenes/TrainingGround.unity` is listed in Build Profiles.
6. Build to Android and test on a Quest 3S.

## Prototype controls
- Left thumbstick: move.
- Right thumbstick horizontal: turn.
- Either controller trigger: kick when the tracked controller is moving and close to the ball.

The controller spheres are temporary debug visuals standing in for feet. The XR input, comfort, kick detection, scoring and Android build still need real Unity and headset testing. Multiplayer, career mode and online services are not part of this first demo.
