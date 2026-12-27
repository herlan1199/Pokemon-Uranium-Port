# URCL — RGSS1 Ruby compatibility

This build adds a narrowly scoped compatibility mode in mkxp-z's script loader.

## Why

RGSS1 scripts target Ruby 1.8 semantics, where strings are byte sequences. The Android port currently evaluates decompressed scripts as UTF-8. In Ruby 3.1 this causes legacy `/n` regular expressions containing escaped multibyte byte sequences to fail during parsing, and can cause UTF-8/ASCII-8BIT conflicts in dynamically interpolated regexps.

## Change

`binding-mri.cpp` now evaluates **RGSS1 script source only** as `ASCII-8BIT`, preserving the original bytes and restoring Ruby 1.8-style byte strings. RGSS2 and RGSS3 continue to evaluate as UTF-8. No `Scripts.rxdata` content is rewritten.

## Scope and validation

- The change is limited to the script source encoding passed to `eval`.
- A local Ruby 3.3 check using the extracted Pokémon Uranium `Section054` passed parsing and initialization of the CJK regular-expression constants through the previously failing lines 69–83 when the source is ASCII-8BIT. The same source as UTF-8 reproduces the `too short escaped multibyte character` error.
- The full Android/NDK build has not been run in this environment. Runtime compatibility still needs to be verified on-device, especially text matching and CJK line breaking.

## Build

GitHub Actions, ndk-build (`Application.mk`), and Gradle packaging are configured for ARM64-v8a only and continue to produce a Release APK.


## URCL runtime selection policy

- `AUTO` prefers the separately linked Ruby 1.8.7 engine for RGSS1 when both
  `libruby18.so` and `libmkxp-z-ruby18.so` are packaged.
- If either native library is absent, launch falls back to the existing Ruby 3.1
  engine and its RGSS1 compatibility path.
- Explicit `RUBY31` and `RUBY187` selections remain supported.
- The launcher loads exactly one engine pair per Android process; it never loads
  both Ruby VMs together.
- This policy change does not establish that the Ruby 1.8.7 backend is fully
  compatible with Pokémon Uranium. The native build, binding API, game boot,
  battles, map transitions, save/load, and regression tests still have to pass.

## Launcher runtime selector

The Compose launcher exposes a persistent `VERSIÓN DE RUBY` section with three
choices: `Automático`, `Ruby 1.8.7`, and `Ruby 3.1`. The same preference is
available in engine settings and is stored through `Prefs.urclRuntime`.

- `Automático`: selects the runtime from the detected RGSS version; RGSS1 uses
  Ruby 1.8.7 only when both native libraries are present.
- `Ruby 1.8.7`: explicit request for the isolated legacy engine. The launcher
  blocks game start if either required native library is missing, instead of
  silently launching the game on Ruby 3.1.
- `Ruby 3.1`: explicitly keeps the existing engine path.

The selector does not rewrite `Scripts.rxdata`. The Ruby 1.8.7 native backend
remains experimental until the NDK build and device-level game tests pass.
