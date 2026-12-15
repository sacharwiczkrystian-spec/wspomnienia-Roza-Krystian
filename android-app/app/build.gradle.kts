plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "pl.lovestory.corporate"
    compileSdk = 35

    defaultConfig {
        applicationId = "pl.lovestory.corporate"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
    }
}
