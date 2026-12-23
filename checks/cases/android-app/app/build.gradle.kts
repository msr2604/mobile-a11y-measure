plugins { id("com.android.application") }

android {
    namespace = "measure.cases"
    compileSdk = 37
    defaultConfig {
        applicationId = "measure.cases"
        minSdk = 26
        targetSdk = 37
    }
}

dependencies {
    // Google's Accessibility Test Framework: the automated check, run inside the app.
    implementation("com.google.android.apps.common.testing.accessibility.framework:accessibility-test-framework:4.1.1")
    implementation("com.google.guava:guava:33.4.8-android")
}
