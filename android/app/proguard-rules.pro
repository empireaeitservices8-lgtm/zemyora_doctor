# Flutter & Agora ProGuard / R8 keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter Play Core deferred components (optional)
-dontwarn com.google.android.play.core.**

# Agora RTC Engine
-keep class io.agora.** { *; }
-dontwarn io.agora.**

# Firebase Messaging
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
