plugins {
    kotlin("multiplatform")
    id("com.android.library")
    id("org.jetbrains.kotlin.native.cocoapods")
}

kotlin {
    android {
        publishLibraryVariants("release")
    }

    ios {
        binaries {
            framework()
        }
    }

    jvm {
        withJava()
    }

    js(IR) {
        browser()
        nodejs()
        generatePackageJson = true
    }

    sourceSets {
        val commonMain by getting
        val androidMain by getting
        val iosMain by getting
        val jvmMain by getting
        val jsMain by getting
    }
}

android {
    namespace = "com.microapp.sdk"
    compileSdk = 34
    defaultConfig {
        minSdk = 24
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

cocoapods {
    summary = "Kotlin Multiplatform MicroApp SDK"
    homepage = "https://github.com/microapp-sdk"
    ios.deploymentTarget = "13.0"
}

js {
    browser {
        binaries.executable()
    }
    nodejs {
        binaries.executable()
    }
}
