import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.carrementweb.robus"
    compileSdk = 36  // Version stable recommandée
    
    // Laissez Flutter gérer la version NDK automatiquement
    ndkVersion = "28.2.13676358" 

    defaultConfig {
        applicationId = "com.carrementweb.robus"
        minSdk = flutter.minSdkVersion  // Android 6.0 minimum (couverture ~95% des appareils)
        targetSdk = 36
        versionCode = 17  // À incrémenter à chaque mise à jour
        versionName = "1.0.0"  // Version sémantique
        multiDexEnabled = true
        
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        getByName("debug") {
            isMinifyEnabled = false
            isShrinkResources = false
            applicationIdSuffix = ".debug"
            signingConfig = signingConfigs.getByName("debug")
        }

        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            
            // ✅ OPTIMISATION COMPLÈTE POUR PRODUCTION
            isMinifyEnabled = true
            isShrinkResources = true
            
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )

            // Configuration NDK pour éviter les erreurs de stripping
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"  // Équilibre entre taille et débogage
            }
        }
    }

    // Configuration pour éviter les problèmes de packaging
    packagingOptions {
        jniLibs {
            //useLegacyPackaging = false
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

flutter {
    source = "../.."
}

dependencies {
   implementation("org.slf4j:slf4j-simple:2.0.9")
}
