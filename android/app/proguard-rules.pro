# Flutter-specific rules.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-keep class io.flutter.embedding.**  { *; }

# Keep program classes that are referred to by name in code.
-keep public class * extends java.lang.Exception
-keep class com.google.common.io.Files

# Needed by the Flutter WebView plugin.
-keep class io.flutter.plugins.webviewflutter.** { *; }

# Needed by the Google Sign-In plugin.
-keep class com.google.android.gms.auth.api.signin.** { *; }
-keep class com.google.android.gms.common.api.Scope { *; }

# Firebase SDK rules.
-keep class com.google.firebase.** { *; }
-keepnames class com.google.android.gms.measurement.AppMeasurement
-keepnames class com.google.android.gms.measurement.AppMeasurement$OnEventListener

# Needed by the Google Maps plugin.
-keep class com.google.android.gms.maps.** { *; }
-keep class com.google.maps.** { *; }
-keep class com.google.maps.android.** { *; }

# For Google Play services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Fix for Play Core missing classes (Flutter deferred components)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
