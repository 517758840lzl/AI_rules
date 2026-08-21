# Flutter release 默认开 R8。
# 使用 google_mlkit_face_detection 时拷到新项目：
#   android/app/proguard-rules.pro
#
# 背景：AGP 9+ 的 R8 会把 ML Kit 反射用到的类裁掉 / 把 Kotlin 空检查改成
# null.getClass()，release 活体表现为 InputImage NPE、界面完全没反应。
# Debug 和 AGP 8.11.x（如 active-loan）不受影响。
#
# Flutter 插件会自动把 android/app/proguard-rules.pro 加进 release。

-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }
-keepclasseswithmembernames class * {
    native <methods>;
}
