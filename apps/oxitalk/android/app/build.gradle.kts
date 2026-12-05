import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing with the Play upload key. key.properties holds storeFile, storePassword,
// keyAlias and keyPassword; it is never committed. Looked up in ANDROID_KEY_PROPERTIES (a path),
// else android/key.properties. Without it a release build is signed with the debug key, so a
// fresh clone still builds (Play rejects such a bundle).
val keystoreProperties = Properties()
val keystorePropertiesFile = System.getenv("ANDROID_KEY_PROPERTIES")
    ?.let { file(it) }
    ?: rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.reader(Charsets.UTF_8).use { keystoreProperties.load(it) }
}

android {
    namespace = "io.oxisoft.oxitalk"
    // Latest SDK and NDK, newer than Flutter's defaults (36 / NDK 28.2).
    compileSdk = 37
    ndkVersion = "30.0.16248370"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications requires it, even on Android versions with java.time.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "io.oxisoft.oxitalk"
        // Android 13 minimum, Android 17 target. Checked for 13 (TA-46): the Kotlin code uses
        // nothing newer than API 31, the plugins need 21-24, and every native library resolves
        // against API 33 (the Rust core is compiled for API 35 by native_toolchain_rust, so check
        // the finished APK's .so files with llvm-nm before lowering this again).
        minSdk = 33
        targetSdk = 37
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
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
            // Kept from R8: rustls-platform-verifier's classes, called only from the core (JNI).
            proguardFiles("proguard-rules.pro")
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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

/**
 * The version of rustls-platform-verifier's Kotlin half: must be the one of the
 * rustls-platform-verifier-android crate in the core's Cargo.lock.
 */
val rustlsPlatformVerifierVersion: String = run {
    val lines = rootProject.file("../../../rust/Cargo.lock").readLines()
    val at = lines.indexOfFirst { it.trim() == "name = \"rustls-platform-verifier-android\"" }
    require(at >= 0) { "rustls-platform-verifier-android not in rust/Cargo.lock" }
    lines.drop(at + 1).first { it.trimStart().startsWith("version = ") }
        .substringAfter('"').substringBefore('"')
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("org.rustls:rustls-platform-verifier:$rustlsPlatformVerifierVersion")
}
