package com.hatkid.mkxpz.launcher

import java.io.File

object UrclCompatibility {
    data class Finding(val level: String, val message: String)

    fun inspect(game: GameInfo): List<Finding> {
        val out = mutableListOf<Finding>()
        if (game.rgssVersion == 1) out += Finding("INFO", "RGSS1: activar perfil Ruby heredado y revisar encoding")
        if (game.rgssVersion == 2) out += Finding("INFO", "RGSS2: perfil Ruby estándar con compatibilidad selectiva")
        if (game.rgssVersion == 3) out += Finding("INFO", "RGSS3: perfil Ruby estándar")
        val scripts = game.scriptsOverride?.let { File(game.dir, it) }
        if (scripts == null || !scripts.isFile) out += Finding("WARN", "No se pudo verificar el archivo de scripts")
        if (File(game.dir, "Game.rgssad").exists() || File(game.dir, "Game.rgss2a").exists() || File(game.dir, "Game.rgss3a").exists())
            out += Finding("INFO", "El proyecto contiene un archivo de recursos RGSS cifrado")
        if (game.incomplete) out += Finding("ERROR", "La importación del juego está incompleta")
        return out
    }
}
