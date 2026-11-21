package uz.jobbank.mobile

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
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
        createPushChannel()
    }

    /** Push-bildirishnomalar kanali (backend `channel_id = jobbank_default`). */
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "jobbank_default",
            "Jobbank",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply { description = "Buyurtmalar va xabarlar" }
        getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
    }
}
