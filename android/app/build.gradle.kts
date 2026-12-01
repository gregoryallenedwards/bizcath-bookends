// Copyright the BizCath contributors.
plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.bizcath.bookends"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Placeholder until the company is registered.
        applicationId = "com.bizcath.bookends"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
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

// The checks of Schedule.kt are an ordinary program: ./gradlew app:scheduleTest
tasks.register<JavaExec>("scheduleTest") {
    group = "verification"
    dependsOn("compileDebugUnitTestKotlin")
    mainClass.set("com.bizcath.bookends.ScheduleTestKt")
    val compiled = tasks.named("compileDebugUnitTestKotlin").get().outputs.files
    classpath(
        compiled,
        tasks.named("compileDebugKotlin").get().outputs.files,
        // For the Kotlin standard library.
        configurations.named("kotlinCompilerClasspath"),
    )
}
