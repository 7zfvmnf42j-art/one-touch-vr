# ONE TOUCH VR

A new VR football game for Meta Quest, starting with Quest 3S.

## Vision
A fast, responsive VR football game with its own identity. Inspired by the pick-up-and-play feel of VR football games, with original presentation and gameplay.

## First playable milestone
- VR-ready training pitch
- Ball with Rigidbody-based physics
- Two goals and basic score tracking
- Player locomotion through XR Origin
- Simple training scene builder
- Quest/Android OpenXR project foundation

## Project status
Early prototype foundation. This repository is a source project, **not an installable APK yet**.

## Requirements
- Unity 6 (6000.0)
- Android Build Support, Android SDK & NDK, OpenJDK
- XR Interaction Toolkit
- XR Plug-in Management
- OpenXR Plugin

## Getting started
1. Open this folder in Unity 6.
2. Let Unity resolve packages.
3. Enable Android Build Support in Unity Hub.
4. In Project Settings > XR Plug-in Management, enable OpenXR for Android.
5. In OpenXR settings, enable the Meta Quest support feature group available in your installed package version.
6. Run the menu item **ONE TOUCH > Build Training Scene**.
7. Add the generated scene to Build Profiles and test on a Quest headset.

The scene builder creates a simple pitch, goals, ball, lighting and a basic scoreboard. Controller-based kicking and full match logic are planned for later milestones.
