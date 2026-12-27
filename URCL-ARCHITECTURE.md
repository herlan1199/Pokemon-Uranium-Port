# URCL Android architecture (implementation status)

## Product decisions
- Native engine: existing mkxp-z Android port.
- UI: Jetpack Compose launcher; SDL/mkxp-z remains the game renderer.
- Distribution target: `arm64-v8a`, Android 7.0+.
- Game targets: RPG Maker XP (RGSS1), VX (RGSS2), VX Ace (RGSS3), Pokémon Essentials and Pokémon Uranium.
- Cheats are intentionally excluded.

## Runtime policy
`UrclRuntime` recommends `R3_R18_COMPAT` for RGSS1 (Ruby 3.1 plus conservative Ruby 1.8 shims) and `R3` for RGSS2/RGSS3. A second native engine is now wired into the Android build: `mkxp-z-ruby18` links only to `libruby18.so`. The normal engine remains `mkxp-z` -> `libruby.so`.

The launcher offers `AUTO`, `RUBY31`, and `RUBY187`. `AUTO` keeps Ruby 3.1 by default and only selects native Ruby 1.8.7 for RGSS1 when the analyzer finds an explicit legacy-encoding signal. The user can force either engine in settings. If the alternate pair is not packaged, the launcher falls back to Ruby 3.1 compatibility. Each game runs in its own process and loads exactly one engine pair; the two Ruby VMs are never initialized together.

This is the intended dual-runtime architecture, but the Ruby 1.8.7 C/C++ binding and final ELF dependency graph still need a successful Android CI build to be considered verified.

## Script repair safety
The current implementation uses a conservative prelude and compatibility diagnostics. It does not rewrite `Scripts.rxdata`, and it does not attempt unsafe regex-based source rewriting. Ruby 1.8 parser syntax that Ruby 3.1 cannot parse must be handled by a parser-aware transformation or the native Ruby 1.8 engine; a post-load monkey patch cannot fix syntax errors that occur before execution.

## Win32API bridge
`assets/patches/win32api.rb` maps a set of commonly requested window, keyboard, timing, INI and path functions to Android/mkxp-z-safe behavior. Windows registry, arbitrary DLL exports, GDI calls and native Windows dialogs do not have universal Android equivalents. Unmapped calls must be treated as unsupported and tested game-by-game; this shim is not a Windows API emulator.

## Verification required
A successful Gradle build is not proof of game compatibility. Test at minimum: XP boot and map transitions, Essentials battle entry/exit, Uranium battle/map transitions, audio, save/load, touch input, and scripts that invoke Win32API. Validate both the normal APK and native ELF dependencies on an ARM64 device.


## Dual native Ruby engines (URCL 2.0)

The Android package now declares two independent native dependency graphs:

- `libmkxp-z.so` -> `libruby.so` (Ruby 3.1, primary engine).
- `libmkxp-z-ruby18.so` -> `libruby18.so` (Ruby 1.8.7, alternate engine).

`MainActivity.getLibraries()` loads exactly one engine pair for each game process. The game process is isolated, so the app never initializes both Ruby VMs in one process. `AUTO` keeps Ruby 3.1 for normal RGSS1/2/3 games and may select Ruby 1.8.7 for RGSS1 when the analyzer reports the configured high-risk legacy indicators. `RUBY31` and `RUBY187` are manual overrides. If the Ruby 1.8.7 pair is missing, the launcher logs a warning and falls back to Ruby 3.1 compatibility.

The Android CI builds Ruby 1.8.7 alongside Ruby 3.1 and packages both engines in the same ARM64 APK. This source change establishes the build/runtime architecture; actual Ruby 1.8.7 binding compatibility and Pokémon Uranium runtime stability still require a successful CI native build and on-device regression tests.
