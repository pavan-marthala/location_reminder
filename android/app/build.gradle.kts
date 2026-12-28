plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (CI/keystore): when ANDROID_KEYSTORE_FILE is set (GitHub
// Actions secrets), release builds are signed with the upload key. Local
// builds without it fall back to the debug key with a warning — never ship
// debug-signed APKs publicly; use a tagged GitHub Release instead.
val releaseKeystoreFile = System.getenv("ANDROID_KEYSTORE_FILE")
val hasReleaseKeystore = !releaseKeystoreFile.isNullOrBlank() && file(releaseKeystoreFile).exists()

if (!hasReleaseKeystore) {
    println("WARNING: ANDROID_KEYSTORE_FILE not set/found — release builds will be signed with the DEBUG key. Do not distribute.")
}

android {
    namespace = "com.example.reminders"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }


    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.reminders"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseKeystore) {
                storeFile = file(releaseKeystoreFile!!)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
flutter {
    source = "../.."
}

// Single canonical tone source: assets/audio/Daybreak.mp3 (also played by
// Flutter). The native notification channel needs it as a raw resource, so
// copy it into res/raw at build time instead of keeping a duplicate in VCS.
val canonicalTone = layout.projectDirectory.file("../../assets/audio/Daybreak.mp3")
val generatedTone = layout.projectDirectory.file("src/main/res/raw/daybreak.mp3")
val syncAlarmTone = tasks.register<Copy>("syncAlarmToneResources") {
    description = "Copies the canonical default alarm tone into res/raw for the notification channel."
    from(canonicalTone) {
        rename("Daybreak.mp3", "daybreak.mp3")
    }
    into(layout.projectDirectory.dir("src/main/res/raw"))
    inputs.file(canonicalTone)
    outputs.file(generatedTone)
    doFirst {
        check(canonicalTone.asFile.exists()) {
            "Canonical alarm tone missing: ${canonicalTone.asFile.absolutePath}"
        }
    }
}
tasks.named("preBuild") { dependsOn(syncAlarmTone) }


dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.google.android.gms:play-services-location:21.3.0")
}