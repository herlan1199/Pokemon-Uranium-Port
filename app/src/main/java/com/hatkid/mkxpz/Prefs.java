package com.hatkid.mkxpz;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Build;
import android.provider.Settings;

/** Small typed wrapper over the app SharedPreferences. */
public final class Prefs
{
    public static final String WALLPAPER_ASK = "ask";
    public static final String WALLPAPER_REAL = "real";
    public static final String WALLPAPER_VIRTUAL = "virtual";

    private static final String FILE = "mkxpz_prefs";

    private Prefs() {}

    public static SharedPreferences get(Context ctx)
    {
        return ctx.getSharedPreferences(FILE, Context.MODE_PRIVATE);
    }

    /** Name used where a PC game would use the Windows/Linux user name. */
    public static String playerName(Context ctx)
    {
        String custom = get(ctx).getString("player_name", "");
        if (custom != null && !custom.trim().isEmpty())
            return custom.trim();
        return ownerFromDeviceName(deviceName(ctx));
    }

    /**
     * Device names often contain the owner ("Booker's Pixel", "Galaxy S24 de
     * Booker", "iPad von Anna"...): use that name, like a PC user name.
     */
    static String ownerFromDeviceName(String device)
    {
        String d = device.trim();
        java.util.regex.Matcher m = java.util.regex.Pattern
            .compile("^(.+?)[’']s\\s+\\S.*$").matcher(d);
        if (m.matches())
            return m.group(1).trim();
        m = java.util.regex.Pattern
            .compile("^.+?\\s(?:de|da|do|del|von|di|du)\\s+(.+)$", java.util.regex.Pattern.CASE_INSENSITIVE)
            .matcher(d);
        if (m.matches())
            return m.group(1).trim();
        return d;
    }

    public static void setPlayerName(Context ctx, String name)
    {
        get(ctx).edit().putString("player_name", name == null ? "" : name.trim()).apply();
    }

    /** User visible device name ("Galaxy S24", "Pixel 9"...). */
    public static String deviceName(Context ctx)
    {
        String name = null;
        try {
            if (Build.VERSION.SDK_INT >= 25)
                name = Settings.Global.getString(ctx.getContentResolver(), Settings.Global.DEVICE_NAME);
        } catch (Exception ignored) {}

        if (isBlank(name)) {
            try {
                name = Settings.Secure.getString(ctx.getContentResolver(), "bluetooth_name");
            } catch (Exception ignored) {}
        }

        if (isBlank(name)) {
            String model = Build.MODEL == null ? "" : Build.MODEL;
            String manufacturer = Build.MANUFACTURER == null ? "" : Build.MANUFACTURER;
            if (!manufacturer.isEmpty() && !model.toLowerCase().startsWith(manufacturer.toLowerCase()))
                name = capitalize(manufacturer) + " " + model;
            else
                name = capitalize(model);
        }

        if (isBlank(name))
            name = "Android";

        return name.trim();
    }

    public static String wallpaperMode(Context ctx)
    {
        return get(ctx).getString("wallpaper_mode", WALLPAPER_ASK);
    }

    public static void setWallpaperMode(Context ctx, String mode)
    {
        get(ctx).edit().putString("wallpaper_mode", mode).apply();
    }

    public static boolean showGamepad(Context ctx)
    {
        return get(ctx).getBoolean("show_gamepad", true);
    }

    public static void setShowGamepad(Context ctx, boolean show)
    {
        get(ctx).edit().putBoolean("show_gamepad", show).apply();
    }

    public static int gamepadOpacity(Context ctx)
    {
        return get(ctx).getInt("gamepad_opacity", 30);
    }

    public static void setGamepadOpacity(Context ctx, int value)
    {
        get(ctx).edit().putInt("gamepad_opacity", value).apply();
    }

    public static int gamepadScale(Context ctx)
    {
        return get(ctx).getInt("gamepad_scale", 100);
    }

    public static void setGamepadScale(Context ctx, int value)
    {
        get(ctx).edit().putInt("gamepad_scale", value).apply();
    }

    public static boolean gamepadDiagonal(Context ctx)
    {
        return get(ctx).getBoolean("gamepad_diagonal", false);
    }

    public static void setGamepadDiagonal(Context ctx, boolean value)
    {
        get(ctx).edit().putBoolean("gamepad_diagonal", value).apply();
    }

    /** mkxp-z "subImageFix": works around GPU drivers that draw tiles/text wrong. */
    public static boolean gpuFix(Context ctx)
    {
        return get(ctx).getBoolean("gpu_fix", true);
    }

    public static void setGpuFix(Context ctx, boolean value)
    {
        get(ctx).edit().putBoolean("gpu_fix", value).apply();
    }

    /* Opciones de arranque */
    public static int fps(Context c) { return get(c).getInt("fps", 40); }
    public static void setFps(Context c, int v) { get(c).edit().putInt("fps", v).apply(); }
    public static boolean fillWidth(Context c) { return get(c).getBoolean("fill_width", false); }
    public static void setFillWidth(Context c, boolean v) { get(c).edit().putBoolean("fill_width", v).apply(); }
    public static boolean smooth(Context c) { return get(c).getBoolean("smooth", true); }
    public static void setSmooth(Context c, boolean v) { get(c).edit().putBoolean("smooth", v).apply(); }
    public static boolean frameSkip(Context c) { return get(c).getBoolean("frame_skip", false); }
    public static void setFrameSkip(Context c, boolean v) { get(c).edit().putBoolean("frame_skip", v).apply(); }


    /** Fast-forward multiplier for the Pokémon Uranium port: 1x, 1.5x, 2x, 3x. */
    public static int fastForwardMultiplier(Context c) {
        int value = get(c).getInt("uranium_fast_forward", 1);
        return value < 1 || value > 4 ? 1 : value;
    }
    public static void setFastForwardMultiplier(Context c, int value) {
        get(c).edit().putInt("uranium_fast_forward", Math.max(1, Math.min(4, value))).apply();
    }
    public static int fastForwardFramerate(Context c, int base) {
        switch (fastForwardMultiplier(c)) {
            case 2: return Math.round(base * 1.5f);
            case 3: return base * 2;
            case 4: return base * 3;
            default: return base;
        }
    }
    public static String fastForwardLabel(Context c) {
        switch (fastForwardMultiplier(c)) {
            case 2: return "1.5×";
            case 3: return "2×";
            case 4: return "3×";
            default: return "1×";
        }
    }

    public static boolean showHidden(Context ctx)
    {
        return get(ctx).getBoolean("fm_show_hidden", false);
    }

    public static void setShowHidden(Context ctx, boolean value)
    {
        get(ctx).edit().putBoolean("fm_show_hidden", value).apply();
    }

    public static int fmSort(Context ctx)
    {
        return get(ctx).getInt("fm_sort", 0);
    }

    public static void setFmSort(Context ctx, int value)
    {
        get(ctx).edit().putInt("fm_sort", value).apply();
    }

    private static boolean isBlank(String s)
    {
        return s == null || s.trim().isEmpty();
    }

    private static String capitalize(String s)
    {
        if (s == null || s.isEmpty())
            return "";
        return Character.toUpperCase(s.charAt(0)) + s.substring(1);
    }
}
