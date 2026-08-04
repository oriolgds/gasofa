# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter Embedding / Play Core optional references
-dontwarn com.google.android.play.core.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Isar database native bindings
-keep class dev.isar.** { *; }
-dontwarn dev.isar.**

# General attributes
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
