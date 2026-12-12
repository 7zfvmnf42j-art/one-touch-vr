# Building the ONE TOUCH Quest APK

The APK workflow uses Unity 6.0.40f1 and GameCI. A successful build requires a valid Unity Personal licence.

## One-time Unity Personal setup

1. On a computer with Unity Hub installed, sign in to the Unity account that will be used for CI.
2. In Unity Hub, open Preferences/Settings > Licences, choose Add, then Get a free Personal licence.
3. Locate the generated `Unity_lic.ulf` file:
   - Windows: `C:\\ProgramData\\Unity\\Unity_lic.ulf`
   - macOS: `/Library/Application Support/Unity/Unity_lic.ulf`
   - Linux: `~/.local/share/unity3d/Unity/Unity_lic.ulf`
4. In this GitHub repository, open Settings > Secrets and variables > Actions and add:
   - `UNITY_LICENSE`: the complete contents of `Unity_lic.ulf`
   - `UNITY_EMAIL`: the Unity account email
   - `UNITY_PASSWORD`: the Unity account password
5. Keep these values private. Never commit the licence file or credentials to the repository.

## Run the build

Open Actions > Build ONE TOUCH Quest APK > Run workflow. When it succeeds, open the run and download the `ONE-TOUCH-Quest-APK` artifact. The APK has not been built until that artifact exists.

## Licence check

The `Unity licence setup check` workflow only checks whether the three required GitHub secrets are present. It does not create a licence file. The old automated activation-file action was retired, so the repository no longer calls it.

Official instructions: https://game.ci/docs/github/activation/
