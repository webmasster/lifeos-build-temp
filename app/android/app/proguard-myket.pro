# Myket Billing Client SDK 2.3 — official R8/ProGuard rules
# (https://myket.ir/docs/en/technical/iab/android/).
# Applied only to the myket flavor (see build.gradle.kts).
-keep class ir.myket.billingclient.** { *; }
-keep interface ir.myket.billingclient.** { *; }
-keep class com.android.vending.billing.** { *; }
-keepclassmembers class ir.myket.billingclient.util.** {
    public <fields>;
    public <methods>;
}
