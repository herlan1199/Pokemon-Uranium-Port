package com.hatkid.mkxpz.launcher

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.FolderOpen
import androidx.compose.material.icons.filled.Gamepad
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Settings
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

    override fun onResume() {
        super.onResume()
        refreshKey++
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = android.graphics.Color.rgb(9, 13, 24)
        window.navigationBarColor = android.graphics.Color.rgb(9, 13, 24)
        setContent {
            MaterialTheme(
                colorScheme = darkColorScheme(
                    primary = Gold, onPrimary = Color(0xFF211600),
                    background = Night, surface = Panel, onSurface = Color(0xFFF4F6FA),
                    secondary = Color(0xFF75C9B2)
                )
            ) {
                PokemonLauncher(
                    refreshKey = refreshKey,
                    games = { GameLibrary.scan(this, false).filter {
                        it.title.contains("uranium", ignoreCase = true) || it.dir.name.contains("uranium", ignoreCase = true)
                    } },
                    onImport = { startActivity(Intent(this, LauncherActivity::class.java)) },
                    onPlay = { game ->
                        val i = Intent(this, MainActivity::class.java).apply {
                            putExtra(MainActivity.EXTRA_GAME_PATH, game.dir.absolutePath)
                            putExtra(MainActivity.EXTRA_GAME_TITLE, game.title)
                            putExtra(MainActivity.EXTRA_GAME_ID, game.id())
                            putExtra(MainActivity.EXTRA_RGSS, game.rgssVersion)
                            putExtra(MainActivity.EXTRA_ONESHOT, game.isOneShot)
                            game.scriptsOverride?.let { putExtra(MainActivity.EXTRA_SCRIPTS, it) }
                        }
                        startActivity(i)
                    },
                    showControls = { Prefs.showGamepad(this) },
                    onControlsChange = { Prefs.setShowGamepad(this, it) },
                    gpuFix = { Prefs.gpuFix(this) },
                    onGpuFixChange = { Prefs.setGpuFix(this, it) }
                )
            }
        }
    }
}

@Composable
private fun PokemonLauncher(
    refreshKey: Int,
    games: () -> List<GameInfo>,
    onImport: () -> Unit,
    onPlay: (GameInfo) -> Unit,
    showControls: () -> Boolean,
    onControlsChange: (Boolean) -> Unit,
    gpuFix: () -> Boolean,
    onGpuFixChange: (Boolean) -> Unit
) {
    var settings by remember { mutableStateOf(false) }
    var controls by remember { mutableStateOf(showControls()) }
    var fix by remember { mutableStateOf(gpuFix()) }
    val gameList = remember(refreshKey) { games() }

    Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFF101B31), Night)))) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(start = 22.dp, end = 22.dp, top = 30.dp, bottom = 30.dp),
            verticalArrangement = Arrangement.spacedBy(18.dp)
        ) {
            item {
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                    Column(Modifier.weight(1f)) {
                        Text("POKÉMON", color = Gold, fontSize = 13.sp, fontWeight = FontWeight.Bold, letterSpacing = 4.sp)
                        Text("URANIUM", color = Color.White, fontSize = 34.sp, fontWeight = FontWeight.Black, letterSpacing = 2.sp)
                        Text("ANDROID EDITION", color = Muted, fontSize = 11.sp, letterSpacing = 3.sp)
                    }
                    IconButton(onClick = { settings = true }) {
                        Icon(Icons.Default.Settings, contentDescription = "Ajustes", tint = Color.White)
                    }
                }
            }
            item {
                Surface(shape = RoundedCornerShape(26.dp), color = Panel, tonalElevation = 4.dp) {
                    Column(Modifier.fillMaxWidth().padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text("TU AVENTURA", color = Muted, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 2.sp)
                        Text("Una nueva región te espera.", color = Color.White, fontSize = 21.sp, fontWeight = FontWeight.Bold)
                        Text("Motor nativo mkxp-z · RPG Maker XP", color = Muted, fontSize = 13.sp)
                        if (gameList.isNotEmpty()) {
                            val game = gameList.first()
                            Button(
                                onClick = { onPlay(game) },
                                modifier = Modifier.fillMaxWidth().height(54.dp),
                                shape = RoundedCornerShape(16.dp)
                            ) {
                                Icon(Icons.Default.PlayArrow, contentDescription = null)
                                Spacer(Modifier.width(8.dp))
                                Text("JUGAR ${game.title.uppercase()}", fontWeight = FontWeight.ExtraBold)
                            }
                            Text(game.dir.absolutePath, color = Muted, fontSize = 10.sp)
                        } else {
                            Text("Todavía no has importado los archivos del juego.", color = Color.White, fontSize = 14.sp)
                            Button(onClick = onImport, modifier = Modifier.fillMaxWidth().height(54.dp), shape = RoundedCornerShape(16.dp)) {
                                Icon(Icons.Default.FolderOpen, contentDescription = null)
                                Spacer(Modifier.width(8.dp))
                                Text("IMPORTAR POKÉMON URANIUM", fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                }
            }
            item {
                Text("CENTRO DE CONTROL", color = Muted, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 2.sp)
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    FeatureCard("Controles", "Táctiles y gamepad", Icons.Default.Gamepad, Modifier.weight(1f))
                    FeatureCard("Motor", "mkxp-z nativo", Icons.Default.Info, Modifier.weight(1f))
                }
            }
            item {
                OutlinedButton(onClick = onImport, modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp)) {
                    Icon(Icons.Default.FolderOpen, contentDescription = null)
                    Spacer(Modifier.width(8.dp))
                    Text("GESTIONAR ARCHIVOS DEL JUEGO")
                }
                Text("Los archivos del juego no se incluyen. Importa una copia legítima desde tu dispositivo.", color = Muted, fontSize = 11.sp)
            }
            item {
                Text("POKÉMON URANIUM ANDROID · ARM64", color = Color(0xFF65748B), fontSize = 10.sp, letterSpacing = 1.sp)
            }
        }
    }

    if (settings) {
        AlertDialog(
            onDismissRequest = { settings = false },
            title = { Text("Ajustes de juego") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text("Controles táctiles")
                            Text("Mostrar botones en pantalla", color = Muted, fontSize = 12.sp)
                        }
                        Switch(checked = controls, onCheckedChange = { controls = it; onControlsChange(it) })
                    }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text("Corrección gráfica")
                            Text("Compatibilidad con ciertos GPU", color = Muted, fontSize = 12.sp)
                        }
                        Switch(checked = fix, onCheckedChange = { fix = it; onGpuFixChange(it) })
                    }
                    Text("Límite objetivo: 40 FPS. El rendimiento real depende del dispositivo y del juego.", color = Muted, fontSize = 12.sp)
                }
            },
            confirmButton = { TextButton(onClick = { settings = false }) { Text("LISTO") } },
            containerColor = Panel
        )
    }
}

@Composable
private fun FeatureCard(title: String, subtitle: String, icon: androidx.compose.ui.graphics.vector.ImageVector, modifier: Modifier = Modifier) {
    Surface(modifier, shape = RoundedCornerShape(18.dp), color = Color(0xFF1B2940)) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Icon(icon, contentDescription = null, tint = Gold)
            Text(title, color = Color.White, fontWeight = FontWeight.Bold)
            Text(subtitle, color = Muted, fontSize = 11.sp)
        }
    }
}
