# Keep rules required by google_mlkit_digital_ink_recognition on release
# builds (AGP 9 runs R8 full mode by default). Without these the app crashes
# on launch: WorkManager cannot create WorkDatabase_Impl via reflection, and
# ML Kit's internal Random subclass loses fields to optimization.
# See https://github.com/flutter-ml/google_ml_kit_flutter/issues/926.

-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
-keep class com.google.android.gms.internal.mlkit_vision_digital_ink.** { *; }
-keep class com.google.mlkit.** { *; }
