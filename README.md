# Jobbank — mobil ilova

**Jobbank.uz** — uy xizmatlari platformasining rasmiy mobil ilovasi (Flutter, iOS va Android).
Mijoz santexnika, elektrika, maishiy texnika ta'miri, tozalash, dezinfeksiya va uy ta'mirlash
bo'yicha tekshirilgan mutaxassisni topadi, xizmatni band qiladi va buyurtmani kuzatib boradi.

> 🌿 **Branchlar:** `main` — faqat shu README. Ilova kodi — **`flutter-build`** branchida.
>
> ```sh
> git clone -b flutter-build https://github.com/Muhammadzohid-Qahramonov/Jobbank-Mobile.git
> ```

---

## Imkoniyatlar

| Bo'lim | Nima qiladi |
|---|---|
| **Bosh sahifa** | Qidiruv, "Tezkor xizmat" banneri, asosiy kategoriyalar, ommabop xizmatlar, bildirishnomalar |
| **Xizmatlar** | Katalog (grid), filtr (kategoriya → yo'nalish, narx), xizmat sahifasi, rasmlar galereyasi, sharhlar, mutaxassis profili |
| **Buyurtma qilish** | Manzil (saqlangan yoki xaritadan), kun va vaqt tanlash, SMS kod bilan tasdiqlash |
| **⚡ Tezkor ariza** | Xizmat turi → yo'nalish → tuman → telefon; eng yaqin mutaxassis 5 daqiqada topiladi |
| **Buyurtmalar** | Faol / yakunlangan / bekor qilingan, buyurtma tafsiloti, bekor qilish, baholash (rasm bilan), usta bilan chat |
| **Profil** | Kirish / ro'yxatdan o'tish (SMS kod), profilni tahrirlash, manzillar, sevimlilar, ko'rinish (yorug' / qorong'i), til (uz / ru / en), AI yordamchi |
| **Manzillar** | Yandex xaritasidan tanlash, manzil qidirish, asosiy manzil |
| **Holatlar** | Shimmer yuklanishlar, bo'sh / xato / internet yo'q holatlari, toast xabarlar, splash va tanishtiruv |

## Texnologiyalar

- **Flutter** 3.35+ (Dart 3.9+), Material 3, yorug' va qorong'i mavzu
- **Arxitektura:** Clean Architecture — `data` / `domain` / `presentation` har bir feature ichida
- **State:** `flutter_bloc` (BLoC, kichik UI holatlari uchun Cubit), `equatable`. `setState` ishlatilmaydi
- **DI:** `get_it` + `injectable` (`sl<T>()`)
- **Tarmoq:** `dio` + Laravel Sanctum Bearer token (`flutter_secure_storage`)
- **Xatolar:** `fpdart` (`Either<Failure, T>`)
- **Navigatsiya:** `go_router`
- **Lokalizatsiya:** `easy_localization` (uz / ru / en)
- **Xarita:** `yandex_mapkit`
- **UI:** `flutter_svg`, `cached_network_image`, `skeletonizer`, `toastification`, `lottie`

## Loyiha tuzilishi

```
lib/
├── core/                 # umumiy qatlam
│   ├── constants/        # ApiConst, AppConstants, Env (.env)
│   ├── di/               # get_it + injectable
│   ├── network/          # Dio, Bearer token, xatolarni Failure'ga aylantirish
│   ├── router/           # go_router marshrutlari
│   ├── theme/ extensions/# ranglar, tipografiya, radiuslar, ikonkalar (tokenlar)
│   └── l10n/             # AppStrings (assets/translations/*.json)
└── features/
    ├── app/              # ilova darajasidagi komponentlar: splash, tanishtiruv,
    │                     # 404 sahifa va umumiy widgetlar (presentation/widgets:
    │                     # tugmalar, maydonlar, toast, OTP, skeleton, refresh ...)
    ├── shell/            # pastki menyu, AppBar, skeletonlar
    ├── catalog/          # bosh sahifa, xizmatlar, qidiruv
    ├── order/            # xizmatni band qilish
    ├── quick_order/      # tezkor ariza
    ├── my_orders/        # buyurtmalar, baholash
    ├── chat/             # usta bilan chat
    ├── auth/             # kirish, ro'yxatdan o'tish, profil
    ├── address/          # manzillar, Yandex xaritasi
    ├── favorites/ notifications/ providers/ settings/ info/ assistant/
```

Har bir feature: `data/` (API, model, repository) → `domain/` (entity, usecase) → `presentation/` (bloc, sahifa, widget).

Holat faqat `presentation/bloc/` da: ma'lumot va biznes oqimi — Bloc (event → state),
sahifa ichidagi kichik holatlar (tanlangan tab, forma maydonlari, bosilish effekti,
taymer) — Cubit. Widget'lar faqat controller'larni (`TextEditingController`,
`AnimationController`, `ScrollController`) saqlaydi va holatni `BlocBuilder` /
`BlocConsumer` orqali chizadi. Umumiy cubit'lar `features/app/presentation/bloc/`
da: `IndexCubit`, `QueryCubit`, `PressCubit`, `BusyCubit`, `OtpCubit`, `WheelDateCubit`.

## Ishga tushirish

### 1. Talablar
- Flutter 3.35+ (`flutter --version`), Xcode 15+ (iOS), Android Studio / SDK 26+ (Android)
- CocoaPods (`sudo gem install cocoapods`)

### 2. Muhit sozlamalari (`.env`)

```sh
cp .env.example .env      # qiymatlarni to'ldiring
make env                  # .env ni tekshiradi, ios/Flutter/Env.xcconfig yaratadi
```

| O'zgaruvchi | Majburiy | Tavsif |
|---|---|---|
| `APP_ENV` | yo'q | `production` / `staging` / `development` |
| `API_BASE_URL` | ha | Backend manzili, masalan `https://jobbank.uz` |
| `YANDEX_MAPKIT_API_KEY` | ha | Yandex MapKit Mobile SDK kaliti (🔒 maxfiy) |
| `ANDROID_KEYSTORE_PATH` | release uchun | Keystore fayl yo'li (`android/app/` ga nisbatan yoki to'liq) |
| `ANDROID_KEYSTORE_PASSWORD` | release uchun | Keystore paroli (🔒) |
| `ANDROID_KEY_ALIAS` | release uchun | Kalit nomi |
| `ANDROID_KEY_PASSWORD` | release uchun | Kalit paroli (🔒) |

`.env` git'ga tushmaydi. Qiymatlar quyidagicha o'qiladi:
- **Dart:** `--dart-define-from-file=.env` → `lib/core/constants/env.dart`
- **Android:** `android/app/build.gradle.kts` `.env` ni o'qiydi → `BuildConfig`
- **iOS:** `scripts/setup_env.sh` → `ios/Flutter/Env.xcconfig` → `Info.plist`

CI'da `.env` o'rniga xuddi shu nomdagi muhit o'zgaruvchilarini berish mumkin (Android ularni ham o'qiydi).

### 3. Paketlar, kod generatsiya va ishga tushirish

```sh
make get          # flutter pub get
make gen          # build_runner (injectable, freezed, json, flutter_gen)
make pod-install  # iOS
make run          # = flutter run --dart-define-from-file=.env
```

IDE'dan ishga tushirsangiz, "additional run args" ga `--dart-define-from-file=.env` qo'shing.

### 4. Build

```sh
make apk          # Android APK
make appbundle    # Play Market uchun AAB
make ipa          # App Store uchun IPA
```

Barcha buyruqlar: `make help`.

## Backend API

- Swagger: <https://jobbank.uz/swagger/api-docs.json> (OpenAPI 3.0.3)
- Mobil API prefiksi: `/api/mobile/v1`, autentifikatsiya: `Authorization: Bearer <token>`
- Qisqa ma'lumotnoma: [`docs/api/MOBILE_API.md`](https://github.com/Muhammadzohid-Qahramonov/Jobbank-Mobile/blob/flutter-build/docs/api/MOBILE_API.md)

**Holati:** kirish va ro'yxatdan o'tish mobil API'ga ulangan. Qolgan bo'limlar hozircha statik
ma'lumot bilan ishlaydi — serverga ulanadigan joylar kodda `// API:` izohi bilan belgilangan.

## Dizayn

- Figma: [Jobbank — Mobile App UI](https://www.figma.com/design/n32k98FnvmXpfzKFnvVg6w/Jobbank-%E2%80%94-Mobile-App-UI)
- UI o'zgarishlari tarixi: [`docs/UI_CHANGES.md`](https://github.com/Muhammadzohid-Qahramonov/Jobbank-Mobile/blob/flutter-build/docs/UI_CHANGES.md)
- Qoidalar: ranglar faqat `context.color.*`, matn uslublari `context.appTextTheme.*`,
  radiuslar `context.radius.*`, ikonkalar `context.appSvgs.*`, matnlar `context.s.*`.

## GitHub'ga yuborish

```sh
./scripts/publish_github.sh "o'zgarishlar tavsifi"     # yoki: make publish MSG="..."
```

Skript `main` ga faqat `README.md` ni, `flutter-build` ga esa butun kodni yuboradi.
Yuborishdan oldin `.env` va maxfiy kalitlar commit'ga tushmaganini tekshiradi.

## Aloqa

- Sayt: [jobbank.uz](https://jobbank.uz)
- Telefon: +998 88 445 55 44
- Email: info@jobbank.uz

---

© Jobbank.uz. Barcha huquqlar himoyalangan.
