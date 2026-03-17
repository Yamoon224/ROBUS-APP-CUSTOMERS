// Configuration des repositories pour tous les projets
allprojects {
    repositories {
        google()
        mavenCentral()
        // Ajoutez ceci pour Play Core
        maven {
            url = uri("https://maven.google.com")
        }
    }
}

// Configuration spécifique pour le build
buildscript {
    // Définir la variable Kotlin directement
    val kotlin_version = "1.9.0"
    
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        // Versions stables des plugins Gradle
        classpath("com.android.tools.build:gradle:8.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version")
    }
}

// Configuration des dossiers de build
val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}