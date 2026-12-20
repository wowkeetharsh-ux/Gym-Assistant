plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.gymassistant.gym_assistant"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.gymassistant.gym_assistant"
        minSdk = 24
        targetSdk = 35
        versionCode = 15351
        versionName = "15.35-native.1"
    }

    buildTypes {
        release {
            // CI/test signing so the generated APK can be installed on Android devices.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

// Copy the unchanged v15.35 Web/HTML project into Android assets before each build.
// This deliberately keeps the original UI, rules, local JSON, photos and MP4s as the source of truth.
val copyGymAssistantWebAssets by tasks.registering(Copy::class) {
    val webRoot = rootProject.projectDir.parentFile
    from(webRoot) {
        include("index.html")
        include("assets/**")
        include("data/**")
    }
    into(layout.projectDirectory.dir("src/main/assets/www"))
}

tasks.named("preBuild") {
    dependsOn(copyGymAssistantWebAssets)
}

dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
}
