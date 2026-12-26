import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// NOTE: do NOT write java.util.Properties() / java.io.FileInputStream()
// here — in a module build script the name `java` is shadowed by the
// Java plugin extension, so `java.util` / `java.io` fail to resolve
// ("Unresolved reference: util/io", proven by CI run 48785806022).
// Imported names resolve unambiguously.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// T-02: a release build must NEVER silently fall back to debug
// signing. Without key.properties the build fails loudly here,
// unless the developer explicitly opts in with
// -PallowDebugSignedRelease=true or
// LIFE_OS_ALLOW_DEBUG_SIGNED_RELEASE=true (local test builds only).
val allowDebugSignedRelease =
    project.findProperty("allowDebugSignedRelease") == "true" ||
        System.getenv("LIFE_OS_ALLOW_DEBUG_SIGNED_RELEASE") == "true"

android {
    namespace = "ir.misan.lifeos.personal_life_os"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // flutter_local_notifications requires core library desugaring
        // (CI 48787324050: checkReleaseAarMetadata fails without it).
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    // Phase 2: BillingChannel reads BuildConfig.FLAVOR and
    // BILLING_RSA_PUBLIC_KEY; AGP 8+ needs this opt-in.
    buildFeatures {
        buildConfig = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "ir.misan.lifeos.personal_life_os"
        // Phase 1.5: minSdk 31 -> 24 (Android 7.0) for Bazaar/Myket
        // device coverage. Evidence it is safe to lower:
        // - every plugin's own minSdk is <= 23 (flutter_secure_storage
        //   23 is the highest; file_picker/sqlcipher 21,
        //   flutter_local_notifications/share_plus 19 — checked in the
        //   resolved pub-cache copies);
        // - native Kotlin guards every newer API it touches
        //   (O/26, Q/29, S/31, UPSIDE_DOWN_CAKE/34, M/23 checks in
        //   MainActivity, AlarmRingingService, ReliabilityChannel);
        // - exact-alarm (31+) and full-screen-intent (34+) access are
        //   rechecked at runtime with inexact/guided fallbacks (1.6).
        // Real-device proof on Android 7-11 is still owed (Phase 7
        // device matrix); CI proves the manifest merger accepts 24.
        minSdk = 24
        targetSdk = 36
        // Phase 1.5: release ships ARM only (x86_64 is emulator-only
        // weight), enforced by --target-platform android-arm,android-arm64
        // on the CI build commands — NOT by ndk abiFilters here:
        // abiFilters conflicts with the splits config Flutter injects
        // for --split-per-abi ("Conflicting configuration ... in ndk
        // abiFilters cannot be present when splits abi filters are
        // set", CI run 48923811781). Local fat-APK builds still
        // include x86_64; store outputs from CI do not.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Phase 2 monetization: one flavor per store so no other
    // store's billing SDK ever ships inside an artifact (Myket
    // rule: payment only through its own channel). `dev` is the
    // default for local/CI compilation checks and has no store.
    // All flavors keep the SAME applicationId (store listings and
    // grandfathering continuity depend on it) and version.
    // Build with BOTH flags, always paired:
    //   flutter build apk --flavor bazaar --dart-define=LIFEOS_STORE=bazaar
    //   flutter build apk --flavor myket  --dart-define=LIFEOS_STORE=myket
    //   flutter build apk --flavor dev    --dart-define=LIFEOS_STORE=dev
    //   flutter build appbundle --flavor play --dart-define=LIFEOS_STORE=play
    // The native billing channel refuses a flavor/dart-define
    // mismatch. RSA public key (verification material, not a
    // secret) is injected once the owner creates the store
    // accounts: -PbillingRsaPublicKey=<key> plus the matching
    // --dart-define=LIFEOS_BILLING_RSA_PUBLIC_KEY=<key>.
    // See STORE-SETUP.md at the repo root.
    flavorDimensions += "store"
    productFlavors {
        create("dev") {
            dimension = "store"
            buildConfigField("String", "BILLING_RSA_PUBLIC_KEY", "\"\"")
        }
        create("bazaar") {
            dimension = "store"
            buildConfigField(
                "String",
                "BILLING_RSA_PUBLIC_KEY",
                "\"${project.findProperty("billingRsaPublicKey") ?: ""}\"",
            )
        }
        create("play") {
            dimension = "store"
            // Google Play build: AAB, Play Billing only in this
            // flavor (playImplementation), no Bazaar/Myket SDK.
            // Purchases stay honestly not_configured until Play
            // Billing is integrated and products exist in Play
            // Console. See GOOGLE-PLAY-READINESS-fa.md.
            buildConfigField("String", "BILLING_RSA_PUBLIC_KEY", "\"\"")
        }
        create("myket") {
            dimension = "store"
            buildConfigField(
                "String",
                "BILLING_RSA_PUBLIC_KEY",
                "\"${project.findProperty("billingRsaPublicKey") ?: ""}\"",
            )
            // Placeholders the Myket IAB SDK expects (official
            // docs, multi-store flavor configuration).
            manifestPlaceholders["marketApplicationId"] = "ir.mservices.market"
            manifestPlaceholders["marketBindAddress"] =
                "ir.mservices.market.InAppBillingService.BIND"
            manifestPlaceholders["marketPermission"] =
                "ir.mservices.market.BILLING"
            // R8 keep rules for the Myket SDK (official docs).
            proguardFiles("proguard-myket.pro")
        }
    }

    // Myket billing SDK pulls okhttp logging-interceptor + jspecify,
    // both shipping META-INF/versions/9/OSGI-INF/MANIFEST.MF —
    // duplicate Java resource fails mergeMyketReleaseJavaResource
    // (CI 2026-12-26). Exclude that metadata file globally.
    packaging {
        resources {
            excludes += "META-INF/versions/9/OSGI-INF/MANIFEST.MF"
        }
    }

    // NOTE: signingConfigs MUST come before buildTypes — the release
    // build type reads signingConfigs.getByName("release") while it is
    // configured, and a block below it does not exist yet at that point
    // ("SigningConfig with name 'release' not found", CI 48786572948).
    signingConfigs {
        create("release") {
            // Phase 1.5: sign with all three schemes. v1 (JAR) keeps
            // the oldest supported devices (minSdk 24) installable,
            // v2/v3 give the fast, tamper-evident verification newer
            // Android uses. See KEYSTORE.md for keystore handling.
            enableV1Signing = true
            enableV2Signing = true
            enableV3Signing = true
            enableV4Signing = true
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Release signing with the dedicated keystore (key.properties) so the
            // APK is not debug-signed — sideloaded debug APKs are the ones Play
            // Protect flags most. T-02: no silent fallback — without the
            // keystore the build FAILS unless the opt-in above is given.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else if (allowDebugSignedRelease) {
                signingConfigs.getByName("debug")
            } else {
                throw GradleException(
                    "Release build requires android/key.properties with the " +
                    "release keystore (keyAlias, keyPassword, storeFile, " +
                    "storePassword). It is absent, so this build refuses to " +
                    "fall back to debug signing. Create key.properties, or " +
                    "pass -PallowDebugSignedRelease=true (or set " +
                    "LIFE_OS_ALLOW_DEBUG_SIGNED_RELEASE=true) to explicitly " +
                    "allow a debug-signed release build."
                )
            }
            // T-04: shrink the release APK. NEEDS A REAL RELEASE-BUILD
            // CHECK (not verifiable in this VM): R8 minification can
            // strip code reached only by reflection. Drift/Riverpod
            // are codegen-based and should survive, but do NOT ship a
            // minified release until a release build + smoke test on a
            // real device has passed with these flags on.
            // NOTE: Kotlin DSL names are isMinifyEnabled / isShrinkResources;
            // the Groovy names minifyEnabled / shrinkResources do not resolve
            // in a .kts build script ("Unresolved reference", CI 48785806022).
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // Phase 2: store billing SDKs live HERE, per flavor — never as
    // pub dependencies (those compile into every flavor), so no
    // store SDK ships inside another store's artifact.
    // Cafe Bazaar: official Poolakey 2.3.0 via JitPack (repository
    // content-scoped in ../build.gradle.kts). Implementation:
    // src/bazaar/.../StoreBillingImpl.kt. Without the panel RSA
    // key (-PbillingRsaPublicKey) the bazaar build still answers
    // not_configured honestly (BillingChannel guard).
    // Kotlin DSL: flavor configurations created via productFlavors
    // have no type-safe accessor in this script (CI 2026-12-26:
    // "Unresolved reference: bazaarImplementation"), so add by name.
    add("bazaarImplementation", "com.github.cafebazaar.Poolakey:poolakey:2.3.0")
    // Myket: official Billing Client SDK 2.3 via Myket's Maven
    // (repository content-scoped in ../build.gradle.kts).
    // Implementation: src/myket/.../StoreBillingImpl.kt — timed
    // consumable passes only (Myket has no auto-renewing
    // subscriptions), payment only through Myket's own channel.
    // Without the panel RSA key (-PbillingRsaPublicKey, secret
    // MYKET_RSA_PUBLIC_KEY) the myket build still answers
    // not_configured honestly (BillingChannel guard).
    add("myketImplementation", "ir.myket:billing:2.3")
}

flutter {
    source = "../.."
}
