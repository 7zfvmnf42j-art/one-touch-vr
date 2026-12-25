# Open-source integration notes

This file records how external projects are being evaluated for One Touch VR.
It is not a claim that the listed projects have been copied into the game.

## Current integration

- `godot-one-touch/systems/football_physics.gd` centralises One Touch's ball tuning and controller-foot kick impulse calculation.
- `main.gd` calls that helper for ball setup and off-centre foot strikes.
- The existing One Touch controller-to-boot tracking and no-knee leg presentation are preserved.
- No third-party source files, models, textures, sounds or other assets have been copied in this change.

## Candidate projects

| Project | Potential use | Decision for One Touch |
| --- | --- | --- |
| [AKM-8byte/FreeKick](https://github.com/AKM-8byte/FreeKick) | Godot football/free-kick mechanics and ball behaviour reference. | Study selected mechanics; do not replace One Touch's XR game loop with its free-kick game. Upstream repository is identified as MIT-licensed; verify the exact file and asset notices before copying anything. |
| [msub2/Godot-XR-Avatar](https://github.com/msub2/Godot-XR-Avatar) | Godot XR tracking and avatar rig reference. | Its conventional full-body IK is not a drop-in replacement for One Touch's hand-controller-driven boots. Keep as a reference unless an isolated component can be used without adding knee constraints or limiting foot reach. |
| [uno1982/WildOxGodotVRTemplate](https://github.com/uno1982/WildOxGodotVRTemplate) | Quest renderer, OpenXR setup and full-body rig reference. | Do not copy code or assets until the applicable licence and version compatibility are checked. Its ordinary full-body IK should not override the One Touch foot-control design. |
| [aliyavuzz/Godotball](https://github.com/aliyavuzz/Godotball) | Football simulation and ball-physics research. | Do not vendor until its licence, engine version, native dependencies and Quest performance are verified. |
| [DmitryMustk/HeadBall](https://github.com/DmitryMustk/HeadBall) | Impulse-based football contact and kick-response reference. | MIT-licensed C99/raylib project, not a Godot add-on; use as a design reference rather than importing its game runtime. |

## Integration rules

1. Preserve direct controller-to-boot tracking: do not substitute walking-only animation or a knee-limited IK rig.
2. Keep football physics independent from the XR rig so ball tuning can be tested without changing tracking.
3. Only copy upstream code after checking its current licence and retaining required copyright notices.
4. Do not import third-party models, textures, sounds or logos without checking their separate asset licences.
5. Run the Godot headless smoke test and Quest APK checks after every integration.
6. A successful automated build is not a physical Quest 3S test. Real headset testing is still required for tracking, foot alignment, kicks and frame rate.
