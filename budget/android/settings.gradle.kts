pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        // Google's mirror of Maven Central, tried first: CI runners share IPs and
        // repo.maven.apache.org answers them with HTTP 429. The originals stay as
        // fallbacks. (Project dependencies: allprojects in build.gradle.)
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
        mavenCentral()
        gradlePluginPortal()
    }
}

// Many Flutter plugins resolve their own Gradle classpath in a
// `buildscript { repositories { google(); mavenCentral() } }` block, which
// pluginManagement and allprojects don't reach. beforeProject runs before each
// project's build script, so the mirror goes ahead of those repositories too.
gradle.beforeProject {
    buildscript.repositories.maven {
        url = uri("https://maven-central.storage-download.googleapis.com/maven2/")
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")
