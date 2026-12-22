-keep class com.kolibrika.paramo.MainActivity { *; }
-keep class com.kolibrika.paramo.AppMonitorService { *; }
-keep class com.kolibrika.paramo.DelayActivity { *; }
-keep class com.kolibrika.paramo.TimeExpiredActivity { *; }
-keep class com.kolibrika.paramo.TimeExpirationReceiver { *; }
-keep class com.kolibrika.paramo.BootReceiver { *; }

-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
}
