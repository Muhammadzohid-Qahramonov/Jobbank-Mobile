package com.example.jobbank

import android.app.Application
import com.yandex.mapkit.MapKitFactory

/**
 * Yandex MapKit kalitini ilova ishga tushganda o'rnatadi.
 * Kalit .env → YANDEX_MAPKIT_API_KEY dan olinadi (android/app/build.gradle.kts).
 */
class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MapKitFactory.setLocale("uz_UZ")
        MapKitFactory.setApiKey(BuildConfig.YANDEX_MAPKIT_API_KEY)
    }
}
