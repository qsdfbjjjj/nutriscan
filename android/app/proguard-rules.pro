# Platform Channel и Flutter
-keep class com.nutriscan.nutriscan.** { *; }
-keep class io.flutter.** { *; }
# Crashlytics: читаемые стектрейсы
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
# ML Kit (mobile_scanner)
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.play.core.**
