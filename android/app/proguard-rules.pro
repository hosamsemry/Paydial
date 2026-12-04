# Flutter's engine AAR ships its own consumer ProGuard rules.
# Optional Play Store deferred-components classes referenced by Flutter embedding:
-dontwarn com.google.android.play.core.**

# Keep MainActivity privacy MethodChannel & native bridge
-keep class com.paydial.app.** { *; }

# flutter_local_notifications (scheduled notification models serialized via Gson)
-keep class com.dexterous.** { *; }

# Keep native JNI bindings used by sqlite3_flutter_libs / jni
-keepclasseswithmembernames class * {
    native <methods>;
}
