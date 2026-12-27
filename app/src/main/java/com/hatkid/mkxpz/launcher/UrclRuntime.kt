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
                Decision(Profile.R18_NATIVE, "RGSS1 / RPG Maker XP: probar primero Ruby 1.8.7 nativo; Ruby 3.1 queda como fallback", 85)
            else -> Decision(Profile.R3, "RGSS${game.rgssVersion}: runtime Ruby 3.1 estándar", 75)
        }
    }

    /** True only when the APK packages both members of the Ruby 1.8.7 engine pair. */
    fun nativeRuby18Available(contextDir: File): Boolean =
        File(contextDir, "libmkxp-z-ruby18.so").isFile && File(contextDir, "libruby18.so").isFile
}
