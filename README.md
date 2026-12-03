# ONE TOUCH VR

A new VR football game for Meta Quest, starting with Quest 3S.

## Current prototype milestone
- Training pitch, ball physics, goals and basic score tracking
- Basic OpenXR-compatible first-person player rig
- Left stick movement and right stick turning
- Tracked controller visuals used as virtual feet
- Trigger-and-swing kick prototype: press a controller trigger while moving that controller into the ball

## Project status
Early source prototype only. This repository is **not an installable APK** and has not yet been compiled or tested in Unity or on Quest hardware.

## Requirements
- Unity 6 (6000.0)
- Android Build Support, Android SDK & NDK, OpenJDK
- XR Plug-in Management and OpenXR Plugin
- Input System package (included in the project manifest)

## Setup
1. Open the project in Unity 6 and let packages resolve.
2. In Project Settings > XR Plug-in Management, enable OpenXR for Android.
3. Enable the Meta Quest feature group available in your installed OpenXR package.
4. Open the menu item **ONE TOUCH > Build Training Scene**.
5. Add `Assets/Scenes/TrainingGround.unity` to the Android Build Profile and test on Quest.

## Prototype controls
- Left thumbstick: move.
- Right thumbstick horizontal: turn.
- Either controller trigger: kick when the tracked controller is moving and close to the ball.

The controller spheres are temporary debug visuals, not final feet or player models. The rig uses Unity XR device tracking directly; this is a basic prototype and still needs headset validation, comfort tuning, proper controller bindings, and visual polish.
