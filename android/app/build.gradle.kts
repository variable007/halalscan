import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.halalscan.id"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Release credentials never live in the repository: read them from
    // android/key.properties (gitignored, local machines) or from env vars
    // (CI secrets). Without either, fall back to debug signing so a plain
    // `flutter build apk` still works for contributors.
    val keyProps = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) f.inputStream().use { load(it) }
    }
    val storePw = keyProps.getProperty("storePassword")
        ?: System.getenv("KEYSTORE_STORE_PASSWORD")
    val keyAliasValue = keyProps.getProperty("keyAlias")
        ?: System.getenv("KEYSTORE_KEY_ALIAS")
    val keyPw = keyProps.getProperty("keyPassword")
        ?: System.getenv("KEYSTORE_KEY_PASSWORD")
    val hasReleaseKey =
        storePw != null && keyAliasValue != null && keyPw != null

    signingConfigs {
        create("release") {
            if (hasReleaseKey) {
                storeFile = file("${project.rootDir}/app/halalscan-release.jks")
                storePassword = storePw
                keyAlias = keyAliasValue
                keyPassword = keyPw
            }
        }
    }

    defaultConfig {
        applicationId = "com.halalscan.id"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        signingConfig = if (hasReleaseKey) {
            signingConfigs.getByName("release")
        } else {
            signingConfigs.getByName("debug")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Firebase AI Logic hybrid inference (Gemini Nano on-device + cloud fallback)
    implementation("com.google.firebase:firebase-ai:18.2.0")
    implementation("com.google.firebase:firebase-ai-ondevice:16.0.0-beta08")
}

flutter {
    source = "../.."
}

