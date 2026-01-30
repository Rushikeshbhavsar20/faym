import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

plugins {
    // Only apply the plugin here if you want it to be available to all subprojects.
    // Versions are managed in settings.gradle.kts.
    id("com.google.gms.google-services") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.layout.buildDirectory.set(rootProject.projectDir.parentFile.resolve("build"))

subprojects {
    project.layout.buildDirectory.set(rootProject.layout.buildDirectory.dir(project.name))
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
