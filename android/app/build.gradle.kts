plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // com.google.gms.google-services is applied conditionally at the bottom of
    // this file — see useFirebase().
}

import java.util.Base64
import java.util.Properties
import java.io.FileInputStream
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

// Mirrors EnvConfig.useFirebase (lib/shared/utils/env_config.dart):
// --dart-define -> .env -> default true.
// The google-services plugin requires android/app/google-services.json at build
// time, so a build with Firebase turned off must not apply it at all.
fun parseFlag(raw: String?): Boolean? =
    when (raw?.trim()?.lowercase()) {
        "true", "1" -> true
        "false", "0" -> false
        else -> null
    }

fun flagFromDartDefines(key: String): String? =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.mapNotNull { entry ->
            runCatching { String(Base64.getDecoder().decode(entry.trim())) }
                .getOrNull()
        }
        ?.firstOrNull { it.startsWith("$key=") }
        ?.substringAfter("=")

fun flagFromEnvFile(key: String): String? {
    val envFile = rootProject.file("../.env")
    if (!envFile.exists()) return null
    return envFile.readLines()
        .map { it.trim() }
        .firstOrNull { it.startsWith("$key=") && !it.startsWith("#") }
        ?.substringAfter("=")
}

fun useFirebase(): Boolean =
    parseFlag(flagFromDartDefines("USE_FIREBASE"))
        ?: parseFlag(flagFromEnvFile("USE_FIREBASE"))
        ?: true

// Load keystore properties from key.properties file
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.uxma.claep"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlin {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_11)
        }
    }

    defaultConfig {
        applicationId = "com.uxma.claep"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                // Fallback to debug signing for local development
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

if (useFirebase()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.lifecycle("USE_FIREBASE=false — skipping com.google.gms.google-services")
}
