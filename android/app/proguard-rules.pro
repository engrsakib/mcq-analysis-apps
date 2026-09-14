# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Firebase / Play Services metadata used at runtime
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses

# SVG and image plugins
-keep class com.caverock.androidsvg.** { *; }
