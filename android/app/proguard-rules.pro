# ==========================================
# FLUTTER
# ==========================================
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# ==========================================
# PLAY CORE & GOOGLE SERVICES
# ==========================================
# 🔴 AJOUT CRUCIAL : Ignorer les avertissements des classes déplacées/supprimées
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
# Correction pour l'erreur SLF4J
-dontwarn org.slf4j.impl.StaticLoggerBinder
-keep class com.google.android.play.core.** { *; }
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# ==========================================
# VOTRE APPLICATION
# ==========================================
-keep class com.carrementweb.robus.** { *; }

# ==========================================
# ANDROIDX & GÉNÉRAL
# ==========================================
-keep class androidx.** { *; }
-keep interface androidx.** { *; }

-keepattributes *Annotation*, Signature, Exceptions, SourceFile, LineNumberTable
-keepattributes RuntimeVisibleAnnotations, RuntimeVisibleParameterAnnotations, EnclosingMethod, InnerClasses

-keepclasseswithmembers class * {
    public <init>(android.content.Context);
}

-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Supprimer les logs en release
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static int w(...);
    public static int e(...);
}