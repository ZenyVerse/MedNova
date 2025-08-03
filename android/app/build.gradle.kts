plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

// Load keystore properties from the `key.properties` file.  This file
// should contain `storeFile`, `storePassword`, `keyAlias`, and
// `keyPassword` values for signing release builds.  Keeping the
// passwords out of the build script prevents accidental leaks.
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties().apply {
    val propertiesFile = rootProject.file("android/key.properties")
    if (propertiesFile.exists()) {
        load(FileInputStream(propertiesFile))
    }
}

android {
    // Set a unique namespace and applicationId for release builds.  Update this
    // value to match your chosen package name when publishing to Google Play.
    namespace = "com.mednova.app"
    compileSdk = 34
    ndkVersion = "25.2.9519653"

    defaultConfig {
        applicationId = "com.mednova.app"
        minSdk = 21
        targetSdk = 34
        // Bump versionCode and versionName when you publish new releases.
        versionCode = 1
        versionName = "1.0.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    // Configure signing for the release build.  The `key.properties`
    // file must define the location of the keystore and associated
    // passwords.  Without this, the build will fall back to debug
    // signing (not suitable for Play Store submissions).
    signingConfigs {
        create("release") {
            val storeFilePath = keystoreProperties.getProperty("storeFile")
            val storePassword = keystoreProperties.getProperty("storePassword")
            val keyAlias = keystoreProperties.getProperty("keyAlias")
            val keyPassword = keystoreProperties.getProperty("keyPassword")

            if (storeFilePath != null && storePassword != null && keyAlias != null && keyPassword != null) {
                storeFile = file(storeFilePath)
                this.storePassword = storePassword
                this.keyAlias = keyAlias
                this.keyPassword = keyPassword
            }
        }
    }

    buildTypes {
        release {
            // Use the release signing configuration if it exists; otherwise
            // default to debug signing.  This ensures the build does not
            // fail if the keystore is missing during development.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
