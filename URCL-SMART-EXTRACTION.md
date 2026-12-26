# URCL Smart Extraction

URCL now treats RGSSAD v1 as an import container, not as the runtime filesystem.

## Runtime flow

1. Import the game folder with Android's Storage Access Framework.
2. The launcher copies the source archive into the app-private `files/games/<game>/` directory.
3. URCL recognizes `Game.rgssad` or any `.rgssad` file and reads the archive header/version.
4. For RGSSAD v1, URCL indexes entries and decrypts each resource in 64 KiB streaming blocks into a staging directory.
5. It verifies that a supported RGSS script database (`Data/Scripts.rxdata`, `Data/xScripts.rxdata`, or the VX variants) exists.
6. The extracted files are committed to the game directory, and `.urcl-extraction.json` stores the archive SHA-256 and extracted file list.
7. mkxp-z starts against ordinary `Data/`, `Graphics/`, `Audio/`, and other resource folders.

## Reuse and archive updates

- Import-time extraction happens once.
- Before launching an internally imported game, URCL checks the archive SHA-256 on a worker thread.
- If the fingerprint matches and all manifest files exist, extraction is skipped.
- If the archive changed, URCL stages a fresh extraction and replaces only files listed in the previous URCL manifest. Saves and unrelated user files are not touched.
- The original RGSSAD file is preserved.

## Safety and performance

- No full-archive byte array is allocated; extraction is streamed through a 64 KiB buffer.
- Archive paths are normalized and canonicalized to prevent path traversal.
- Interrupted extraction does not publish a ready manifest; a later attempt can retry.
- Cancellation is supported during import and preparation.
- The archive is not read during gameplay; mkxp-z uses ordinary extracted files.

## Format support

The supplied Pokémon Uranium archive was identified as `RGSSAD\0x01` (RGSSAD v1). Its index contains 250 entries. A local JVM validation successfully decoded `Data/Scripts.rxdata` (974,669 bytes) and parsed its Ruby Marshal 4.8 payload as an array of 258 script records.

The extractor intentionally rejects other archive versions instead of guessing their encryption layout. RGSSAD v2/v3 support can be added independently after testing against representative files.

## Build validation status

`RgssArchive.java` compiled with `javac`, and the actual supplied archive passed the parser + Ruby Marshal validation above. A full Android/NDK Gradle build was not run in this environment because the Gradle 9.9.1 distribution was not cached and network access to `services.gradle.org` was unavailable.
