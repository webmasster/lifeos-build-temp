plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "ir.safarvazheha.safar_vazheha"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "ir.safarvazheha.safar_vazheha"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Store flavors. Provisional package ids — they can only be changed
    // BEFORE the first publish in each store; after that they are permanent.
    // Build examples:
    //   flutter build apk --flavor bazaar --dart-define=STORE=bazaar
    //   flutter build apk --flavor myket  --dart-define=STORE=myket
    flavorDimensions += "store"
    productFlavors {
        create("bazaar") {
            dimension = "store"
            applicationId = "ir.safarvazheha.game.bazaar"
        }
        create("myket") {
            dimension = "store"
            applicationId = "ir.safarvazheha.game.myket"
        }
    }

    buildTypes {
        release {
            // TODO(owner): add the real release signing config before
            // publishing. Debug signing is only for local testing and must
            // never be uploaded to a store.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
