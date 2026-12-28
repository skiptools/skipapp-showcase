plugins { id("com.android.application") version "9.2.0" }
android {
    namespace = "showcase.existing.driver"
    compileSdk = 36
    defaultConfig { minSdk = 34; targetSdk = 36 }
}
dependencies {
    implementation("androidx.test.ext:junit:1.3.0")
    implementation("androidx.test:runner:1.7.0")
}
