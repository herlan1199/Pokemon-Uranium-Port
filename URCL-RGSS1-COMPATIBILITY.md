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
