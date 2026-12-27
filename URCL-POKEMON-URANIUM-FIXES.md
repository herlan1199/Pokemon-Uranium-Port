# URCL – Pokémon Uranium runtime/UI fixes

## Implemented in this source update

- Moved the in-game hamburger menu from the top center to the upper-right corner.
- Moved the FPS label to the upper-left so it no longer collides with the menu.
- Added a Pokémon Uranium FPS reporter that reads `Graphics.average_frame_rate` from mkxp-z and sends the measured renderer FPS to the Android overlay. It does not fabricate a display refresh-rate value.
- Added emulation speed levels: 1x, 1.5x, 2x and 3x. The selected level is persisted and applied to the next game launch by changing the configured mkxp-z frame rate relative to the selected base (40/60 FPS).
- Kept the game's aspect ratio and disabled integer-only scaling. With fullscreen enabled this makes the game viewport fit the full available screen height; on wider screens the remaining space is letterboxed rather than distorting the image.
- Routed Windows `MessageBox[A/W]` calls through the existing Android bridge to a real Android `AlertDialog`, including caption and Yes/No result IDs.
- Implemented actual INI writes for `WritePrivateProfileString` and monotonic time for `GetTickCount`/`timeGetTime` where supported.
- Unsupported Win32API imports are now logged explicitly instead of silently appearing to succeed.

## Important native compatibility boundary

This is a port of Pokémon Uranium, not a Windows emulator. Android cannot load arbitrary Windows PE DLLs or provide the Windows registry/Win32 subsystem. A generic DLL name/function pair is not enough to reproduce an arbitrary DLL: each imported function needs its signature, argument layout, return semantics and game-specific behavior. The compatibility layer now handles known APIs and reports unresolved imports; it does **not** claim that every external DLL has been implemented.

For any unresolved import, collect the exact `[URCL] Unsupported Win32API: <dll>!<function>` log entry and implement that function specifically. Do not replace it with guessed success values. `0` is only the failure fallback for unknown APIs, not proof of compatibility.

## Fast-forward behavior

The speed selection is applied on the next launch because mkxp-z reads `fixedFramerate` during initialization. It changes game update cadence and therefore can make animations, battles and movement run faster. It is not frame interpolation and high levels may expose timing assumptions in the game. Normal 1x remains the default.

## Validation status

Source edits are applied, but this environment did not run a complete Android NDK/Gradle release build or a device gameplay test. Verify the APK on-device, especially MessageBox return paths, save/load, battle timing and transitions. The original `Scripts.rxdata` is not modified by these changes.


## URCL keyboard + Win32API inventory update

- The actual uploaded `Scripts.rxdata` was inspected (258 Marshal script entries) without modifying it. The inventory found 135 statically resolvable references and 116 DLL/function combinations, including calls whose DLL names are resolved through constants (`ws2_32`, `RPG.net.dll`, `KleinBitmap.dll`) and modules configured through `Uranium.ini`.
- The name-entry hook targets the real Pokémon Uranium method `pbEnterText(helptext,minlength,maxlength,initialText,mode,pokemon)`. The Android dialog enforces minimum and maximum lengths, opens the system IME, returns the entered text, and hides the keyboard on dismissal.
- The Android bridge exposes monotonic elapsed time and Activity focus. Uranium's foreground-window check is adapted to Activity focus; its window-resizer helper is redirected to SDL viewport dimensions rather than a fabricated HWND.
- `RtlMoveMemory` is supported only for Ruby `String` buffers; it is not a general native pointer implementation. `GetUserName` follows the actual buffer/size-pointer contract used in the uploaded scripts.
- Winsock byte-order/IP conversion helpers (`htonl`, `htons`, `inet_addr`, `inet_ntoa`) are implemented. Real socket operations fail explicitly with `WSAENOTINITIALISED`; they are not simulated.
- `mciSendString` and `waveOut*` return explicit unsupported-function errors. Registry, shell/COM, console, external DLL, GIF, screenshot, and RGSS Linker functions remain unsupported until their exact behavior can be implemented. `LoadLibrary` never returns a fake module handle.
- `URCL-POKEMON-URANIUM-WIN32-INVENTORY.md` contains the per-function inventory. `app/src/main/assets/patches/win32api_inventory.json` contains machine-readable references. `urcl_win32api_trace.log` records actual runtime calls and unsupported functions during gameplay.
- A host-side Ruby smoke test is included at `tools/urcl_win32api_smoke_test.rb`.

### Important verification boundary
The inventory is based on static references in the uploaded `Scripts.rxdata`; it does not prove that each function executes in a real game session. The runtime trace is required to establish which paths are actually taken. The Android source was not built with Gradle/NDK here, and no device gameplay validation was performed. No `Scripts.rxdata` modification was made.
