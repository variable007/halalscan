# ML Kit Text Recognition — R8 strips optional language recognizers
# but the plugin references their options classes reflectively.
-dontwarn com.google.mlkit.vision.text.**
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }

# Firebase + Firestore
-dontwarn com.google.firebase.**
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Flutter plugin registration (reflection)
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }

# Flutter Play Store split (dynamic feature) — optional dependency.
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Remaining generic supressions (R8 strictness)
-dontwarn java.lang.invoke.**
-dontwarn javax.annotation.**
