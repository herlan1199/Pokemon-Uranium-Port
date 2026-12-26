# R8 is enabled for release. Keep only entry points reached from JNI/reflection.

# JNI resolves these classes/methods by their original names.
-keep class org.libsdl.app.** { *; }
-keep class com.hatkid.mkxpz.MainActivity { *; }
-keep class com.hatkid.mkxpz.oneshot.OneshotBridge { *; }

# Preserve native method names/signatures across the app.
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}

# Android framework-instantiated components and custom views.
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.content.ContentProvider
-keep public class * extends android.view.View { public <init>(...); }

# Keep source/line metadata for useful crash traces without retaining debug code.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod,SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Remove AndroidX/Compose compile-only lint metadata.
-dontwarn javax.annotation.**
