plugins {
    kotlin("multiplatform") version "1.9.20" apply false
    id("com.android.library") version "8.2.0" apply false
    id("org.jetbrains.kotlin.native.cocoapods") version "1.9.20" apply false
}

tasks.register("clean", Delete::class) {
    delete(rootProject.layout.buildDirectory)
}
