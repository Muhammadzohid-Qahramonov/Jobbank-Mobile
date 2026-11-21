import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------- .env (loyiha ildizida) ----------
// Maxfiy qiymatlar kodda saqlanmaydi: .env dan (yoki CI muhit
// o'zgaruvchilaridan) o'qiladi. Namuna: .env.example
val dotenv = Properties().apply {
    val file = rootProject.file("../.env")
    if (file.exists()) file.inputStream().use { load(it) }
}

fun env(key: String): String =
    (dotenv.getProperty(key) ?: System.getenv(key) ?: "").trim().removeSurrounding("\"")

val releaseKeystore = env("ANDROID_KEYSTORE_PATH")

android {
    namespace = "uz.jobbank.mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        buildConfig = true
    }

    signingConfigs {
        if (releaseKeystore.isNotEmpty()) {
            create("release") {
                storeFile = file(releaseKeystore)
                storePassword = env("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = env("ANDROID_KEY_ALIAS")
                keyPassword = env("ANDROID_KEY_PASSWORD")
            }
        }
    }

    defaultConfig {
        // Firebase (`google-services.json`) va do'konlardagi ilova ID si.
        applicationId = "uz.jobbank.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Yandex MapKit kamida Android 8.0 (API 26) talab qiladi.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Yandex MapKit kaliti → BuildConfig.YANDEX_MAPKIT_API_KEY (MainApplication.kt)
        buildConfigField("String", "YANDEX_MAPKIT_API_KEY", "\"${env("YANDEX_MAPKIT_API_KEY")}\"")
    }

    buildTypes {
        release {
            // .env da ANDROID_KEYSTORE_* bo'lsa — release kalit, aks holda debug
            // (`flutter run --release` ishlashi uchun).
            signingConfig = if (releaseKeystore.isNotEmpty()) {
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

dependencies {
    // Yandex MapKit (full: xarita + qidiruv/geokodlash)
    implementation("com.yandex.android:maps.mobile:4.39.1-full")
}
