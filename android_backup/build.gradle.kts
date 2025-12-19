plugins {
    // Flutter Gradle plugin
    // id("dev.flutter.flutter-gradle-plugin") version "1.0.0" apply false
    // Android and Kotlin plugins for submodules
    id("com.android.application") version "7.3.0" apply false
    id("com.android.library") version "7.3.0" apply false
    id("org.jetbrains.kotlin.android") version "1.9.20" apply false
    // Google services (Firebase) plugin
    id("com.google.gms.google-services") version "4.3.15" apply false
}

tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}
