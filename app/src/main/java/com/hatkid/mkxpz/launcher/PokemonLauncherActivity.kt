package com.hatkid.mkxpz.launcher

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Add
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.hatkid.mkxpz.MainActivity
import com.hatkid.mkxpz.Prefs

private val Night = Color(0xFF090D18)
private val Panel = Color(0xFF151D2D)
private val Gold = Color(0xFFFFCB55)
private val Muted = Color(0xFF9BA8BC)

class PokemonLauncherActivity : ComponentActivity() {
    private var refreshKey by mutableIntStateOf(0)

    override fun onResume() { super.onResume(); refreshKey++ }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = android.graphics.Color.rgb(9, 13, 24)
        window.navigationBarColor = android.graphics.Color.rgb(9, 13, 24)
        setContent {
            MaterialTheme(colorScheme = darkColorScheme(
                primary = Gold, onPrimary = Color(0xFF211600), background = Night,
                surface = Panel, onSurface = Color(0xFFF4F6FA), secondary = Color(0xFF75C9B2)
            )) {
                UrclLauncher(
                    refreshKey = refreshKey,
                    games = { GameLibrary.scan(this, true) },
                    onImport = { startActivity(Intent(this, LauncherActivity::class.java)) },
                    onPlay = { game ->
                        val i = Intent(this, MainActivity::class.java).apply {
                            putExtra(MainActivity.EXTRA_GAME_PATH, game.dir.absolutePath)
                            putExtra(MainActivity.EXTRA_GAME_TITLE, game.title)
                            putExtra(MainActivity.EXTRA_GAME_ID, game.id())
                            putExtra(MainActivity.EXTRA_RGSS, game.rgssVersion)
                            putExtra(MainActivity.EXTRA_ONESHOT, game.isOneShot)
                            putExtra(MainActivity.EXTRA_URCL_MODE, Prefs.urclMode(this@PokemonLauncherActivity))
                            game.scriptsOverride?.let { putExtra(MainActivity.EXTRA_SCRIPTS, it) }
                        }
                        startActivity(i)
                    },
                    showControls = { Prefs.showGamepad(this) },
                    onControlsChange = { Prefs.setShowGamepad(this, it) },
                    gpuFix = { Prefs.gpuFix(this) },
                    onGpuFixChange = { Prefs.setGpuFix(this, it) },
                    urclMode = { Prefs.urclMode(this) },
                    onUrclModeChange = { Prefs.setUrclMode(this, it) },
                    urclRuntime = { Prefs.urclRuntime(this) },
                    onUrclRuntimeChange = { Prefs.setUrclRuntime(this, it) }
                )
            }
        }
    }
}

@Composable
private fun UrclLauncher(
    refreshKey: Int,
    games: () -> List<GameInfo>,
    onImport: () -> Unit,
    onPlay: (GameInfo) -> Unit,
    showControls: () -> Boolean,
    onControlsChange: (Boolean) -> Unit,
    gpuFix: () -> Boolean,
    onGpuFixChange: (Boolean) -> Unit,
    urclMode: () -> String,
    onUrclModeChange: (String) -> Unit,
    urclRuntime: () -> String,
    onUrclRuntimeChange: (String) -> Unit
) {
    var settings by remember { mutableStateOf(false) }
    var selectedInfo by remember { mutableStateOf<GameInfo?>(null) }
    var controls by remember { mutableStateOf(showControls()) }
    var fix by remember { mutableStateOf(gpuFix()) }
    var repairMode by remember { mutableStateOf(urclMode()) }
    var runtimeMode by remember { mutableStateOf(urclRuntime()) }
    val gameList = remember(refreshKey) { games().filterNot { it.incomplete } }

    Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFF101B31), Night)))) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(start = 20.dp, end = 20.dp, top = 28.dp, bottom = 32.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            item {
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                    Column(Modifier.weight(1f)) {
                        Text("URCL · ANDROID", color = Gold, fontSize = 12.sp, fontWeight = FontWeight.Bold, letterSpacing = 3.sp)
                        Text("RGSS PLAYER", color = Color.White, fontSize = 30.sp, fontWeight = FontWeight.Black, letterSpacing = 1.sp)
                        Text("RPG Maker XP · VX · VX Ace", color = Muted, fontSize = 12.sp)
                    }
                    IconButton(onClick = { settings = true }) {
                        Icon(Icons.Default.Settings, contentDescription = "Ajustes", tint = Color.White)
                    }
                }
            }
            item {
                Surface(shape = RoundedCornerShape(22.dp), color = Panel, tonalElevation = 3.dp) {
                    Column(Modifier.fillMaxWidth().padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("UNIVERSAL RGSS COMPATIBILITY LAYER", color = Gold, fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.4.sp)
                        Text("Una biblioteca para tus juegos RPG Maker", color = Color.White, fontSize = 19.sp, fontWeight = FontWeight.Bold)
                        Text("mkxp-z nativo · perfiles URCL · controles táctiles · ARM64", color = Muted, fontSize = 12.sp)
                        Button(onClick = onImport, modifier = Modifier.fillMaxWidth().height(50.dp), shape = RoundedCornerShape(14.dp)) {
                            Icon(Icons.Default.Add, contentDescription = null)
                            Spacer(Modifier.width(8.dp)); Text("IMPORTAR JUEGO", fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
            item {
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                    Text("BIBLIOTECA", color = Muted, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 2.sp, modifier = Modifier.weight(1f))
                    Text("${gameList.size} juegos", color = Muted, fontSize = 11.sp)
                }
            }
            if (gameList.isEmpty()) {
                item {
                    Surface(shape = RoundedCornerShape(18.dp), color = Panel) {
                        Column(Modifier.fillMaxWidth().padding(20.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text("Todavía no hay juegos", color = Color.White, fontWeight = FontWeight.Bold)
                            Text("Importa una carpeta o ZIP de RPG Maker XP, VX o VX Ace.", color = Muted, fontSize = 13.sp)
                        }
                    }
                }
            } else {
                items(gameList, key = { it.id() }) { game ->
                    val decision = UrclRuntime.detect(game)
                    Surface(shape = RoundedCornerShape(18.dp), color = Panel) {
                        Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Column(Modifier.weight(1f)) {
                                    Text(game.title, color = Color.White, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                                    Text(game.description(), color = Muted, fontSize = 12.sp)
                                }
                                AssistChip(onClick = { selectedInfo = game }, label = { Text("URCL", fontSize = 10.sp) }, leadingIcon = {
                                    Icon(Icons.Default.Info, contentDescription = null, modifier = Modifier.size(14.dp))
                                })
                            }
                            Text("Runtime sugerido: ${decision.profile.name}", color = Color(0xFF75C9B2), fontSize = 11.sp)
                            Button(onClick = { onPlay(game) }, modifier = Modifier.fillMaxWidth().height(46.dp), shape = RoundedCornerShape(13.dp)) {
                                Icon(Icons.Default.PlayArrow, contentDescription = null)
                                Spacer(Modifier.width(7.dp)); Text("JUGAR", fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                }
            }
            item {
                Text("URCL · Ruby 3.1 + compatibilidad Ruby 1.8 · Sin cheats", color = Color(0xFF65748B), fontSize = 10.sp)
            }
        }
    }

    if (settings) {
        AlertDialog(
            onDismissRequest = { settings = false },
            title = { Text("Configuración del motor") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(13.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) { Text("Controles táctiles"); Text("Mostrar pad virtual", color = Muted, fontSize = 12.sp) }
                        Switch(checked = controls, onCheckedChange = { controls = it; onControlsChange(it) })
                    }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) { Text("Corrección gráfica"); Text("Compatibilidad con ciertos GPU", color = Muted, fontSize = 12.sp) }
                        Switch(checked = fix, onCheckedChange = { fix = it; onGpuFixChange(it) })
                    }
                    Text("Distribución ARM64-v8a · Android 7.0+ · Sin conexión requerida para jugar.", color = Muted, fontSize = 12.sp)
                    Text("Runtime Ruby", fontWeight = FontWeight.Bold)
                    listOf("AUTO" to "Automático · recomendado", "RUBY31" to "Ruby 3.1 · principal", "RUBY187" to "Ruby 1.8.7 · motor nativo alternativo").forEach { (value, label) ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            RadioButton(selected = runtimeMode == value, onClick = { runtimeMode = value; onUrclRuntimeChange(value) })
                            Text(label, color = Color.White, fontSize = 12.sp)
                        }
                    }
                    Text("Ruby 1.8.7 se activa solo si el APK contiene ambos binarios nativos. Cada partida carga un único motor en un proceso aislado.", color = Muted, fontSize = 11.sp)
                    Text("Reparación de scripts", fontWeight = FontWeight.Bold)
                    listOf("SAFE" to "Safe · sin prelude adicional", "COMPATIBILITY" to "Compatibility · shims Ruby 1.8", "ADVANCED" to "Advanced · compatibilidad + diagnóstico").forEach { (value, label) ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            RadioButton(selected = repairMode == value, onClick = { repairMode = value; onUrclModeChange(value) })
                            Text(label, color = Color.White, fontSize = 12.sp)
                        }
                    }
                    Text("RGSS1 usa Ruby 3.1 + shims por defecto; Ruby 1.8.7 nativo queda disponible como alternativa cuando el binario está incluido.", color = Muted, fontSize = 11.sp)
                }
            },
            confirmButton = { TextButton(onClick = { settings = false }) { Text("LISTO") } },
            containerColor = Panel
        )
    }

    selectedInfo?.let { game ->
        val decision = UrclRuntime.detect(game)
        val findings = UrclCompatibility.inspect(game)
        AlertDialog(
            onDismissRequest = { selectedInfo = null },
            title = { Text("Compatibilidad · ${game.title}") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Perfil: ${decision.profile}", fontWeight = FontWeight.Bold)
                    Text(decision.reason, color = Muted, fontSize = 12.sp)
                    findings.forEach { Text("${it.level}: ${it.message}", color = if (it.level == "ERROR") Color(0xFFFF8A80) else Muted, fontSize = 12.sp) }
                }
            },
            confirmButton = { TextButton(onClick = { selectedInfo = null }) { Text("CERRAR") } },
            containerColor = Panel
        )
    }
}
