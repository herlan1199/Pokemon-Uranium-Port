package com.hatkid.mkxpz.launcher

import java.io.File

/** URCL runtime policy. Ruby 3.1 and Ruby 1.8.7 are separate native engine variants. */
object UrclRuntime {
    enum class Profile { R3, R3_R18_COMPAT, R18_NATIVE }
    data class Decision(val profile: Profile, val reason: String, val confidence: Int)

    fun detect(game: GameInfo): Decision {
        val scripts = game.scriptsOverride.orEmpty().lowercase()
        return when {
            game.rgssVersion == 1 || scripts.endsWith("scripts.rxdata") ->
                Decision(Profile.R3_R18_COMPAT, "RGSS1 / RPG Maker XP: habilitar compatibilidad heredada", 85)
            else -> Decision(Profile.R3, "RGSS${game.rgssVersion}: runtime Ruby 3 estándar", 75)
        }
    }

    /** True only when the APK packages both members of the Ruby 1.8.7 engine pair. */
    fun nativeRuby18Available(contextDir: File): Boolean =
        File(contextDir, "libmkxpz_ruby18.so").isFile && File(contextDir, "libruby18.so").isFile
}
