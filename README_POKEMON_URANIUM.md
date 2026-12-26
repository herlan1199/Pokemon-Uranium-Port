# Pokémon Uranium Android — working project base

This project adapts the supplied mkxp-z Android Reworked source into a dedicated Pokémon Uranium launcher.

## Current changes

- Dedicated Jetpack Compose Material 3 launcher.
- Launcher filters imported game folders for Pokémon Uranium.
- Existing Java/SDL/mkxp-z runtime and touch/gamepad implementation are retained.
- Existing SAF/ZIP import and archive-analysis flow is retained through the original import screen.
- Android minimum SDK 24; target SDK 35; native build/package restricted to `arm64-v8a`.
- Game launch profile writes `fixedFramerate: 40`, `vsync: false`, `syncToRefreshrate: false`, `gameFolder`, fullscreen and an empty `RTP` array for non-OneShot games.
- GitHub Actions native matrix restricted to ARM64-v8a and release APK check updated accordingly.

## Build

The source ZIP does not include downloaded third-party native dependency source trees (SDL2, Ruby, OpenAL, etc.). The existing GitHub Actions workflow downloads and builds those dependencies before assembling the APK. Use GitHub Actions on a repository containing this project:

1. Push the project to GitHub.
2. Open **Actions → Android Build & Release**.
3. Run the workflow manually or push to the configured branch.
4. Download the `mkxp-z-android-apks` artifact and install the ARM64 APK.

The local native build requires Android SDK, NDK `25.2.9519653`, host Ruby and the dependencies fetched by `app/jni/get_deps.sh`.

## Important compatibility note

The project detects RGSS archive formats and can inspect `Game.rgssad`, but a successful archive scan is not proof that every Pokémon Uranium script or native feature works. Actual game startup, map transitions, battles, audio, saves and long-session stability still require testing on an ARM64 Android device. The 40 FPS setting is a target, not a performance guarantee.

The `screenScale` key is not a recognized mkxp-z configuration option in the supplied engine source, so this adaptation does not write an unsupported key. It enables integer scaling instead.

## Game files

The game itself is not included. Import the user's own Pokémon Uranium game folder or ZIP through the launcher. Keep the folder structure intact, including `Game.rgssad` and `Game.ini` when present.


## Gradle / Kotlin compatibility fix

This project uses Android Gradle Plugin 9.5.0, which provides built-in Kotlin
support. Therefore the legacy `org.jetbrains.kotlin.android` plugin must not
be applied in either the root or app Gradle plugin block. The Compose compiler
plugin (`org.jetbrains.kotlin.plugin.compose`) remains enabled.

The GitHub Actions workflow is Android-only. It builds native dependencies
for `arm64-v8a`, assembles the Release APK, checks packaged native libraries,
and optionally creates an Android GitHub Release. Linux/iOS packaging and
artifact-cleanup jobs have been removed.


## Release APK size optimizations

The Android release variant enables R8 code shrinking/obfuscation and resource shrinking.
The build is restricted to `arm64-v8a`, excludes the unused SDP library and the
large Material extended icon pack, and limits packaged resource locales to English
and Spanish. The native engine remains required and is not removed by R8.
Only the Release variant is assembled by GitHub Actions.


## URCL Smart Extraction

Pokémon Uranium RGSSAD v1 archives are extracted once into app-private storage. URCL fingerprints the archive, validates the extracted script database, and skips extraction on later launches unless the archive changes. mkxp-z then reads normal `Data/`, `Graphics/`, and `Audio/` directories; the original archive remains untouched. See [URCL-SMART-EXTRACTION.md](URCL-SMART-EXTRACTION.md).
