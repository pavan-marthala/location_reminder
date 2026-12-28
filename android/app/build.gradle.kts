plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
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

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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