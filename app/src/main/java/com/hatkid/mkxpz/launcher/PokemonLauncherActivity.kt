package com.hatkid.mkxpz.launcher

import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.hatkid.mkxpz.MainActivity
import com.hatkid.mkxpz.Prefs
import com.hatkid.mkxpz.analyzer.UrclSmartExtraction
import com.hatkid.mkxpz.filemanager.FileManagerActivity

/** Primer inicio: importar el juego. Después: menú principal. */
class PokemonLauncherActivity : ComponentActivity() {
    private var game by mutableStateOf<GameInfo?>(null)
    private var busy by mutableStateOf(false)
    private var resumes by mutableIntStateOf(0)

    override fun onResume() {
        super.onResume()
        val games = GameLibrary.scan(this, false).filter { !it.incomplete }
        // El importado más reciente; se prefiere Uranium
        val uranium = games.filter {
            it.title.contains("uranium", true) || it.dir.name.contains("uranium", true)
        }
        game = uranium.ifEmpty { games }.maxByOrNull { it.dir.lastModified() }
        resumes++
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme(colorScheme = darkColorScheme(primary = Color(0xFFFFCB55))) {
                Surface(Modifier.fillMaxSize()) {
                    Column(
                        Modifier.verticalScroll(rememberScrollState()).safeDrawingPadding().padding(24.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Text("POKÉMON URANIUM", fontSize = 28.sp, fontWeight = FontWeight.Black)
                        val g = game
                        // Se vuelve a leer las opciones cada vez que se regresa al menú
                        key(resumes) { if (g == null) ImportButtons() else Menu(g) }
                    }
                }
            }
        }
    }

    @Composable
    private fun Wide(text: String, enabled: Boolean = true, onClick: () -> Unit) {
        Button(onClick, Modifier.fillMaxWidth().height(52.dp), enabled = enabled) { Text(text) }
    }

    @Composable
    private fun ImportButtons() {
        Text("Importa tu juego para empezar.")
        Wide("Importar ZIP") { importar("zip") }
        Wide("Importar carpeta") { importar("tree") }
        TextButton({ startActivity(Intent(this, LauncherActivity::class.java)) }) {
            Text("Administrar importaciones")
        }
    }

    @Composable
    private fun Menu(g: GameInfo) {
        var fps by remember { mutableIntStateOf(Prefs.fps(this)) }
        Wide(if (busy) "Preparando…" else "Jugar", !busy) { play(g) }

        Text("Opciones de arranque", fontWeight = FontWeight.Bold)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf(30, 40, 60).forEach { v ->
                FilterChip(fps == v, { fps = v; Prefs.setFps(this@PokemonLauncherActivity, v) }, { Text("$v FPS") })
            }
        }
        Text("40 es la velocidad original; otro valor cambia el ritmo del juego.", fontSize = 12.sp)
        Option("Llenar todo el ancho (deforma la imagen)", Prefs.fillWidth(this)) { Prefs.setFillWidth(this, it) }
        Option("Suavizado", Prefs.smooth(this)) { Prefs.setSmooth(this, it) }
        Option("Saltar fotogramas", Prefs.frameSkip(this)) { Prefs.setFrameSkip(this, it) }
        Option("Controles táctiles", Prefs.showGamepad(this)) { Prefs.setShowGamepad(this, it) }
        Option("Corrección gráfica (GPU)", Prefs.gpuFix(this)) { Prefs.setGpuFix(this, it) }

        Text("Juego", fontWeight = FontWeight.Bold)
        Wide("Modificar archivos del juego", !busy) {
            startActivity(Intent(this, FileManagerActivity::class.java)
                .putExtra(FileManagerActivity.EXTRA_START_PATH, g.dir.absolutePath))
        }
        Wide("Administrar juegos importados", !busy) {
            startActivity(Intent(this, LauncherActivity::class.java))
        }
    }

    @Composable
    private fun Option(label: String, initial: Boolean, save: (Boolean) -> Unit) {
        var on by remember { mutableStateOf(initial) }
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text(label, Modifier.weight(1f))
            Switch(on, { on = it; save(it) })
        }
    }

    private fun importar(kind: String) =
        startActivity(Intent(this, LauncherActivity::class.java).putExtra("pick", kind))

    private fun play(g: GameInfo) {
        busy = true
        Thread {
            val error = runCatching {
                UrclSmartExtraction.extractIfNeeded(g.dir, object : UrclSmartExtraction.Progress {
                    override fun update(name: String?, done: Long, total: Long) {}
                    override fun cancelled() = false
                })
            }.exceptionOrNull()
            runOnUiThread {
                busy = false
                if (error != null) {
                    Toast.makeText(this, "Error: ${error.message}", Toast.LENGTH_LONG).show()
                    return@runOnUiThread
                }
                val i = Intent(this, MainActivity::class.java)
                    .putExtra(MainActivity.EXTRA_GAME_PATH, g.dir.absolutePath)
                    .putExtra(MainActivity.EXTRA_GAME_TITLE, g.title)
                    .putExtra(MainActivity.EXTRA_GAME_ID, g.id())
                    .putExtra(MainActivity.EXTRA_RGSS, g.rgssVersion)
                g.scriptsOverride?.let { i.putExtra(MainActivity.EXTRA_SCRIPTS, it) }
                startActivity(i)
            }
        }.start()
    }
}
