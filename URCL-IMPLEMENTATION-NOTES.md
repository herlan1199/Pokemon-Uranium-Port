# URCL compatibility work — implementation notes

## Included in this revision

- Smart Extraction no longer deletes the imported `.rgssad` source after extraction, including when the extraction manifest is already current. This preserves a pristine recovery source and allows future re-analysis/re-extraction.
- The analyzer cache version is now 3, so older cached reports are regenerated.
- The analyzer reports a Ruby recommendation based on the detected RGSS generation and explicitly marks native runtime verification as **not verified**. A compiled `libruby.so` alone does not prove mkxp-z loads it.
- A structured `compatibility` array is added to the analysis JSON. It classifies detected Windows API, registry, external DLL, custom resolution, MIDI, mouse, and keyboard dependencies as partial or unsupported and records the script names where detected.
- The launcher analysis summary displays the recommendation, verification state, and compatibility findings.

## Important limitation — Ruby 1.8.7 is not activated by this change

The repository contains `build-ruby18.sh` and `ruby.mk`, but the existence of these files does not establish that the current mkxp-z native binary is linked against Ruby 1.8.7. The current launch configuration has no proven dual-runtime dispatcher. This revision deliberately does not pretend that a Java preference or JSON flag can switch the embedded Ruby VM.

Before claiming native Ruby 1.8.7 support, the native build must:

1. Build mkxp-z against Ruby 1.8.7 headers and library for each ABI.
2. Confirm all Ruby C API bindings compile against 1.8.7 (the existing bindings may target a newer Ruby API).
3. Produce a runtime identity from native code (`RUBY_VERSION`, ABI/build identifier) and expose it to Android diagnostics.
4. Keep Ruby 3.x and Ruby 1.8.7 in separate native variants/processes or implement a verified dispatcher. Do not load two incompatible MRI runtimes into one process without a deliberate isolation design.
5. Run RGSS1 regression tests for Marshal, encoding, regexp, graphics, audio, input, save/load, map transitions, and battles.

## Remaining compatibility work

`win32api.rb` remains a compatibility shim, not a full Win32 implementation. Each API used by the game must be mapped to a meaningful Android/mkxp-z behavior or reported unsupported. DLL calls, registry values, MIDI, and resolution hooks need per-function implementations and tests. No `Scripts.rxdata` patching is performed by this revision.

## Validation

This source revision has not been validated by an Android NDK release build in this environment. Build it in the project's configured GitHub Actions/Codemagic environment and inspect the generated analysis JSON on-device. Do not treat analyzer detection as proof that a feature is actually exercised at runtime.


## Pokémon Uranium-specific Win32 and text-entry pass

- The uploaded `Scripts.rxdata` was deserialized and inspected read-only. See `URCL-POKEMON-URANIUM-WIN32-INVENTORY.md` for the 135 references/116 DLL-function combinations identified, including dynamic `ws2_32`, `RPG.net.dll`, `KleinBitmap.dll`, and Uranium.ini module loading.
- The Android text-entry bridge now hooks the actual `pbEnterText` signature and enforces its min/max lengths.
- The Win32 shim now has explicit error handling, `GetLastError` state, Android monotonic time, a limited `RtlMoveMemory` for Ruby strings, actual Android player-name retrieval, SDL viewport rectangles, Android Activity focus, and local Winsock byte/IP conversions.
- Real Winsock operations, MCI/waveOut, registry, shell/COM, console, and third-party PE DLL exports are still unsupported. They are logged and return failure values; no PE loader or fabricated module handle was added.
- Host-side Ruby smoke test: `ruby tools/urcl_win32api_smoke_test.rb`.
- Android Gradle/NDK build and device gameplay test remain outstanding. The uploaded `Scripts.rxdata` was not modified (SHA-256 recorded in the inventory report).
