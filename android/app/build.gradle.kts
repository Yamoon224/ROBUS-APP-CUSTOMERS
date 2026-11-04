import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val releaseSigningKeys = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
val hasReleaseSigning = releaseSigningKeys.all {
    !keystoreProperties.getProperty(it).isNullOrBlank()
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
        // ROBUS_APP_ID_SUFFIX=.test : build de test installable à côté de la version Play Store.
        applicationId = "com.carrementweb.robus" + (System.getenv("ROBUS_APP_ID_SUFFIX") ?: "")
        minSdk = flutter.minSdkVersion 
        targetSdk = 36
        versionCode = 25  
        versionName = "1.0.0" 
        multiDexEnabled = true
        
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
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
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                logger.warn(
                    "android/key.properties absent ou incomplet : " +
                        "l'APK release sera signé avec la clé debug pour le build local."
                )
                signingConfigs.getByName("debug")
            }
            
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
