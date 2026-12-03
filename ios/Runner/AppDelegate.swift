import Flutter
import UIKit
import YandexMapsMobile
import firebase_messaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Yandex MapKit kaliti — xarita ishlatilishidan oldin o'rnatiladi.
    // Manba: .env → scripts/setup_env.sh → ios/Flutter/Env.xcconfig →
    // Info.plist (YandexMapKitApiKey).
    let mapKitKey = Bundle.main.object(forInfoDictionaryKey: "YandexMapKitApiKey") as? String ?? ""
    if mapKitKey.isEmpty || mapKitKey.hasPrefix("$(") {
      NSLog("⚠️ YANDEX_MAPKIT_API_KEY topilmadi: .env ni to'ldirib, scripts/setup_env.sh ni ishga tushiring.")
    }
    YMKMapKit.setLocale("uz_UZ")
    YMKMapKit.setApiKey(mapKitKey)
    // Push: UIScene ilovada plaginlar didFinishLaunching'dan KEYIN ulanadi,
    // Apple esa bildirishnoma delegatini shu metod tugashidan OLDIN talab
    // qiladi. Busiz yopiq ilovani push bosib ochganda (getInitialMessage)
    // va ochiq ilovada push kelganda hodisa yo'qolishi mumkin.
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
