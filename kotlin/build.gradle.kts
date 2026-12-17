import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    kotlin("jvm") version "2.2.20"
    application
}

repositories {
    mavenCentral()
}

dependencies {
    implementation("com.github.ajalt.clikt:clikt:4.4.0")
}

// The image installs JDK 25 (java-25-openjdk-devel); the bytecode target is 21
// (which Kotlin supports and which runs on JDK 25) for both Kotlin and Java.
// Compiler warnings, including K2's extra checks, are errors.
kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_21)
        allWarningsAsErrors.set(true)
        extraWarnings.set(true)
    }
}

java {
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
}

application {
    mainClass.set("TexExpToPngKt")
    applicationName = "texexptopng"
}
