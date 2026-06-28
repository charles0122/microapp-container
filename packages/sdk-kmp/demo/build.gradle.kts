plugins {
    kotlin("multiplatform")
    id("com.android.application")
}

kotlin {
    android {
        binaries {
            application()
        }
    }
    
    ios {
        binaries {
            application()
        }
    }
    
    jvm {
        withJava()
    }
    
    js(IR) {
        browser()
        nodejs()
    }
    
    sourceSets {
        val commonMain by getting
        val androidMain by getting
        val iosMain by getting
        val desktopMain by getting
        val jsMain by getting
    }
}

android {
    namespace = "com.microapp.demo"
    compileSdk = 34
    defaultConfig {
        minSdk = 24
        applicationId = "com.microapp.demo"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
