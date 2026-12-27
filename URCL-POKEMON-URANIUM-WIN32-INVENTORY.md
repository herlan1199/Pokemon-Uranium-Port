# Pokémon Uranium — inventario Win32API desde Scripts.rxdata

> Fuente: `Scripts.rxdata` subido en esta conversación. Se deserializaron 258 entradas Marshal y se inspeccionó el código Ruby comprimido. Este inventario representa referencias estáticas; no demuestra que cada función se ejecute en una partida. Para eso se usa `urcl_win32api_trace.log`.

- Referencias encontradas (incluye llamadas dinámicas resolubles): **135**
- Combinaciones DLL/función únicas: **116**
- `Scripts.rxdata` se mantuvo intacto. SHA-256 del original analizado: `82b56244c69b20bf239f82e0e56f7142c7dccfcbd69b4e0b3e0dc99eccf4c879`.

## Clasificación de las funciones

| DLL | Función | Referencias | Script / sección | Estado del bridge |
|---|---|---:|---|---|
| `./rubyscreen.dll` | `SwapRgb` | 1 | Sprite_Resizer (línea 661) | No implementada: código de fallo registrado; sin emulación |
| `advapi32` | `RegCloseKey` | 1 | * SpriteWindow (línea 428) | No implementada: código de fallo registrado; sin emulación |
| `advapi32` | `RegOpenKeyExA` | 1 | * SpriteWindow (línea 427) | No implementada: código de fallo registrado; sin emulación |
| `advapi32` | `RegQueryValueExA` | 1 | * SpriteWindow (línea 429) | No implementada: código de fallo registrado; sin emulación |
| `advapi32.dll` | `GetUserName` | 1 | * PSystem_Utilities (línea 603) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `audio.dll` | `AudioContextFadeIn` | 1 | Audio (línea 84) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextFadeOut` | 1 | Audio (línea 82) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextFree` | 1 | Audio (línea 37) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextGetPosition` | 1 | Audio (línea 83) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextInitialize` | 1 | Audio (línea 31) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextIsActive` | 1 | Audio (línea 79) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextPlay` | 1 | Audio (línea 80) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextSEPlay` | 1 | Audio (línea 86) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextSetVolume` | 1 | Audio (línea 85) | No implementada: código de fallo registrado; sin emulación |
| `audio.dll` | `AudioContextStop` | 1 | Audio (línea 81) | No implementada: código de fallo registrado; sin emulación |
| `gdi32` | `AddFontResource` | 1 | PSystem_System (línea 178) | No implementada: código de fallo registrado; sin emulación |
| `gif.dll` | `CopyDataString` | 1 | * SpriteWindow (línea 284) | No implementada: código de fallo registrado; sin emulación |
| `gif.dll` | `FreeDataString` | 1 | * SpriteWindow (línea 285) | No implementada: código de fallo registrado; sin emulación |
| `gif.dll` | `GifToPngFiles` | 1 | * SpriteWindow (línea 282) | No implementada: código de fallo registrado; sin emulación |
| `gif.dll` | `GifToPngFilesInMemory` | 1 | * SpriteWindow (línea 283) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `AllocConsole` | 1 | DebugConsole (línea 44) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `CreateConsoleScreenBuffer` | 1 | DebugConsole (línea 45) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `FormatMessageA` | 1 | * SpriteWindow (línea 426) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `GetCurrentThreadId` | 2 | PSystem_Controls (línea 4), Win32API (línea 3) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `GetLastError` | 1 | DebugConsole (línea 122) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `kernel32` | `GetPrivateProfileString` | 2 | * SpriteWindow (línea 656), RGSS Linker (línea 11) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `kernel32` | `GetUserDefaultLangID` | 1 | * PSystem_Utilities (línea 105) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `GetUserGeoID` | 1 | * PSystem_Utilities (línea 95) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `ReadConsole` | 1 | DebugConsole (línea 48) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `RtlMoveMemory` | 6 | * SpriteWindow (línea 490), * SpriteWindow (línea 516), AudioUtilities (línea 94), Sockets (línea 4), Sprite_Resizer (línea 659), Sprite_Resizer (línea 660) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `kernel32` | `SetConsoleActiveScreenBuffer` | 1 | DebugConsole (línea 46) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `SetConsoleScreenBufferSize` | 1 | DebugConsole (línea 49) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `SetConsoleTitle` | 1 | DebugConsole (línea 50) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `WriteConsole` | 1 | DebugConsole (línea 47) | No implementada: código de fallo registrado; sin emulación |
| `kernel32` | `WriteProfileString` | 1 | PSystem_System (línea 179) | No implementada: código de fallo registrado; sin emulación |
| `kernel32.dll` | `FreeLibrary` | 1 | Audio (línea 75) | Bloqueada explícitamente: no se inventan handles DLL |
| `kernel32.dll` | `GetCurrentProcess` | 1 | Main (línea 38) | No implementada: código de fallo registrado; sin emulación |
| `kernel32.dll` | `GetSystemPowerStatus` | 1 | * PField_Field (línea 2234) | No implementada: código de fallo registrado; sin emulación |
| `kernel32.dll` | `LoadLibrary` | 2 | * SpriteWindow (línea 279), Audio (línea 74) | Bloqueada explícitamente: no se inventan handles DLL |
| `kernel32.dll` | `SetPriorityClass` | 1 | Main (línea 39) | No implementada: código de fallo registrado; sin emulación |
| `msvcrt` | `_read` | 1 | Sockets (línea 397) | No implementada: código de fallo registrado; sin emulación |
| `msvcrt` | `_write` | 1 | Sockets (línea 476) | No implementada: código de fallo registrado; sin emulación |
| `nodeactivate` | `InFocus` | 1 | Main (línea 20) | No implementada: código de fallo registrado; sin emulación |
| `nodeactivate` | `Start` | 1 | Main (línea 19) | No implementada: código de fallo registrado; sin emulación |
| `ole32.dll` | `CoTaskMemFree` | 1 | * SpriteWindow (línea 551) | No implementada: código de fallo registrado; sin emulación |
| `rgss linker.dll` | `RGSSLinker_Initialize` | 1 | RGSS Linker (línea 10) | No implementada: código de fallo registrado; sin emulación |
| `rubyscreen.dll` | `TakeScreenshot` | 2 | PSystem_System (línea 94), Sprite_Resizer (línea 209) | No implementada: código de fallo registrado; sin emulación |
| `shell32.dll` | `SHGetKnownFolderPath` | 1 | * SpriteWindow (línea 550) | No implementada: código de fallo registrado; sin emulación |
| `shell32.dll` | `SHGetPathFromIDList` | 1 | * PSystem_Utilities (línea 79) | No implementada: código de fallo registrado; sin emulación |
| `shell32.dll` | `SHGetSpecialFolderLocation` | 1 | * PSystem_Utilities (línea 78) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `FindWindowEx` | 1 | Win32API (línea 5) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `GetAsyncKeyState` | 1 | PSystem_Controls (línea 37) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `GetClientRect` | 1 | Win32API (línea 47) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `GetCursorPos` | 1 | PSystem_Controls (línea 261) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `GetForegroundWindow` | 1 | PSystem_Controls (línea 38) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `GetSystemMetrics` | 4 | PSystem_Controls (línea 260), Scene_Movie (línea 21), Win32API (línea 69), Win32API (línea 82) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `GetWindowRect` | 1 | Win32API (línea 55) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `GetWindowThreadProcessId` | 2 | PSystem_Controls (línea 5), Win32API (línea 4) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `PostMessage` | 1 | PSystem_System (línea 180) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `RegisterHotKey` | 1 | Sprite_Resizer (línea 15) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `ReleaseCapture` | 1 | PSystem_Controls (línea 263) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `ScreenToClient` | 1 | PSystem_Controls (línea 276) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32` | `SendMessage` | 1 | Scene_Movie (línea 20) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `SetCapture` | 1 | PSystem_Controls (línea 262) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `SetWindowLong` | 2 | Win32API (línea 67), Win32API (línea 80) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `SetWindowPos` | 3 | Win32API (línea 39), Win32API (línea 68), Win32API (línea 81) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `SetWindowTextA` | 1 | Win32API (línea 9) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `ShowCursor` | 1 | Mouse Input (línea 38) | No implementada: código de fallo registrado; sin emulación |
| `user32` | `ShowWindow` | 1 | Win32API (línea 61) | No implementada: código de fallo registrado; sin emulación |
| `user32.dll` | `GetKeyboardState` | 1 | TextEntry (línea 782) | Parcial: equivalente Android/SDL limitado al formato de argumentos observado |
| `user32.dll` | `MapVirtualKey` | 1 | TextEntry (línea 781) | No implementada: código de fallo registrado; sin emulación |
| `user32.dll` | `PeekMessage` | 1 | TextEntry (línea 609) | No implementada: código de fallo registrado; sin emulación |
| `user32.dll` | `ToUnicode` | 1 | TextEntry (línea 780) | No implementada: código de fallo registrado; sin emulación |
| `winmm` | `mciGetErrorString` | 1 | AudioUtilities (línea 1298) | No implementada: código de fallo registrado; sin emulación |
| `winmm` | `mciSendString` | 3 | * PSystem_Utilities (línea 53), AudioUtilities (línea 1297), Scene_Movie (línea 17) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutClose` | 2 | AudioUtilities (línea 154), AudioUtilities (línea 89) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutGetNumDevs` | 1 | AudioUtilities (línea 90) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutOpen` | 1 | AudioUtilities (línea 85) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutPrepareHeader` | 1 | AudioUtilities (línea 86) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutSetVolume` | 1 | AudioUtilities (línea 88) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutUnprepareHeader` | 1 | AudioUtilities (línea 153) | No implementada: código de fallo registrado; sin emulación |
| `winmm.dll` | `waveOutWrite` | 1 | AudioUtilities (línea 87) | No implementada: código de fallo registrado; sin emulación |

## Llamadas construidas dinámicamente que también se identificaron

| DLL | Función | Condición / origen |
|---|---|---|
| `ws2_32` | `accept` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `bind` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `closesocket` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `connect` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `gethostbyaddr` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `gethostbyname` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `gethostname` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `getservbyname` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `htonl` | Implementada como conversión de bytes/dirección IPv4 sin sockets |
| `ws2_32` | `htons` | Implementada como conversión de bytes/dirección IPv4 sin sockets |
| `ws2_32` | `inet_addr` | Implementada como conversión de bytes/dirección IPv4 sin sockets |
| `ws2_32` | `inet_ntoa` | Implementada como conversión de bytes/dirección IPv4 sin sockets |
| `ws2_32` | `listen` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `recv` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `select` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `send` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `setsockopt` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `shutdown` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `socket` | Constante `DLL` del módulo `Sockets` |
| `ws2_32` | `WSAGetLastError` | Constante `DLL` del módulo `Sockets` |
| `RPG.net.dll` | `InputGetWheelDelta` | Solo se importa si existe `RPG.Net.dll` en la carpeta del juego |
| `KleinBitmap.dll` | `save_pallete` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `modify_pallete` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `scroll_up` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `scroll_down` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `scroll_right` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `scroll_left` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `to_retro` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `modify_color` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `add_outline` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `to_negative` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `set_pattern` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `version` | Función seleccionada dinámicamente por `klein_dll` |
| `KleinBitmap.dll` | `compare_bitmap` | Función seleccionada dinámicamente por `klein_dll` |
| `RGSS Linker.dll` / DLL configurada en `Uranium.ini` | `RGSSLinker_Initialize` / export configurada | Carga modular desde `Uranium.ini`; el nombre del módulo puede variar |
## Hallazgos principales

- `user32`: se usan APIs de ventana, entrada, mensajes, captura de ratón y hotkeys. Android no tiene HWND; el shim evita buscar una ventana Win32 y usa el viewport SDL. El chequeo `pbSameThread` se adapta al foco real de la Activity Android.
- `kernel32`: además de temporizadores y memoria, el juego importa APIs de consola, prioridad de proceso, idioma, energía y carga de bibliotecas. Las APIs de consola y proceso no tienen equivalente directo en este port.
- `winmm`: se importan `mciSendString`/`mciGetErrorString` para grabación/vídeo y `waveOut*` para salida de audio. El bridge devuelve códigos de fallo específicos y no informa éxito falso.
- `audio.dll`, `gif.dll`, `rubyscreen.dll`, `RGSS Linker.dll` y `NoDeactivate` son dependencias externas propias/auxiliares. No se ha encontrado su binario ni especificación ABI en `Scripts.rxdata`; no se puede recrear su comportamiento por nombre solamente.
- `advapi32` consulta el registro de Windows; Android no tiene ese registro. Las consultas no implementadas fallan en vez de fabricar handles o datos.
- `Sockets` contiene 20 llamadas `ws2_32` construidas mediante la constante `DLL`; `htonl`, `htons`, `inet_addr` e `inet_ntoa` tienen implementación de conversión local. Las operaciones de socket reales fallan explícitamente con `WSAENOTINITIALISED`. También se identificaron `RPG.net.dll!InputGetWheelDelta` (condicional) y 13 exports de `KleinBitmap.dll`. `RGSS Linker` carga además módulos configurables desde `Uranium.ini`.

## Implementación realizada en esta actualización

- Lectura/escritura INI con buffers Ruby.
- Conversión de orden de bytes y direcciones IPv4 (`htonl`, `htons`, `inet_addr`, `inet_ntoa`); no se emula una pila Winsock completa.
- `RtlMoveMemory` limitado a buffers Ruby `String`; no se afirma compatibilidad con punteros C arbitrarios.
- Estado de teclado SDL, coordenadas de ratón y rectángulos del viewport donde hay datos disponibles.
- `GetTickCount`/`timeGetTime` con `SystemClock.elapsedRealtime()` de Android; `Sleep` usa espera real.
- Diálogos Android para `MessageBox`.
- `GetUserName` implementa el contrato de dos buffers usado por el script (buffer de texto y tamaño empaquetado little-endian).
- El helper de ventana de Uranium deja de buscar un HWND real y usa dimensiones SDL; el control de foco usa `Activity.hasWindowFocus()`.
- El teclado nativo intercepta el método real `pbEnterText(helptext,minlength,maxlength,initialText,mode,pokemon)` identificado en `TextEntry`, preservando límites mínimo/máximo y el valor devuelto.
- Se corrigió la detección de foco para que las consultas de teclado del código de Uranium no fallen simplemente porque Android no tiene `GetForegroundWindow`.

## Límites que siguen abiertos

- No hay cargador PE de DLL Windows. `LoadLibrary` devuelve `ERROR_MOD_NOT_FOUND`; por tanto, `audio.dll`, `gif.dll`, `rubyscreen.dll` y otras DLL no se ejecutan.
- No se implementan MCI/waveOut, APIs de consola, registro, sockets, shell/COM, convertidores GIF/capturas ni `RGSSLinker_Initialize`. Sus llamadas quedan registradas como `UNSUPPORTED` y reciben códigos de fallo específicos cuando se conocen.
- Las firmas `imports`/`exports` declaradas por cada script no garantizan que punteros Ruby equivalgan a punteros nativos C. La copia de memoria solo es válida para buffers Ruby representados como `String`.
- Debe validarse con una sesión real: iniciar juego, crear nombre, entrar/salir de casas, iniciar batalla, reproducir audio, abrir vídeos, guardar/cargar y revisar `urcl_win32api_trace.log`.

## Archivos de diagnóstico

- `urcl_win32api_trace.log`: imports, llamadas, errores y funciones no soportadas observadas en runtime. Se deduplican firmas para que el archivo no crezca una línea por fotograma.
- `winapi.txt`, `winapib.txt`, `winapif.txt`: trazas antiguas de depuración que pueden ser generadas por scripts del juego.
