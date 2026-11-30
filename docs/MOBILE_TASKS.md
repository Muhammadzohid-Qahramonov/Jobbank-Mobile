# Mobil ilova: qilinadigan ishlar (2026-11-20, yangilangan 17:10)

Faqat ilova (Flutter) tomoni. Backendga kerak bo'ladiganlar —
`api/BACKEND_TASKS_5.md`.

Belgi: ✅ qilindi · ⏳ backend / tashqi ishni kutyapti · ☐ qolgan.

---

## 1. Push-bildirishnomalar (Firebase) ✅

- ✅ `firebase_messaging` (`firebase_core` allaqachon bor), `PushService`,
  `PushListener`.
- ✅ Android: `POST_NOTIFICATIONS`, `jobbank_default` kanali
  (`MainApplication.kt`), standart kanal meta-data.
- ✅ iOS: `Runner.entitlements` (`aps-environment`), Background Modes →
  remote-notification.
- ✅ Ruxsat — kirgandan keyin; token `POST /auth/device-token {token, platform,
  lang}`, `onTokenRefresh`; chiqishda `DELETE /auth/device-token`.
- ✅ Ilova ochiq bo'lsa — ilova ichidagi xabar; ochiq suhbatning
  `chat_message` i ko'rsatilmaydi; bildirishnomalar, buyurtmalar, suhbatlar
  yangilanadi.
- ✅ Bosilganda: buyurtma / baholash / chat / xizmat sahifasi,
  `notification_id` o'qilgan.
- ⏳ iOS'da sinash — APNs kaliti Firebase'ga yuklangach.

## 2. Do'konga tayyorlash

- ✅ Android `applicationId` / `namespace` → `uz.jobbank.mobile` (Kotlin
  fayllari ko'chirildi, yangi `google-services.json`, `firebase_options.dart`).
- ⏳ Firebase'ga release keystore SHA-1 / SHA-256 — `cd android && ./gradlew
  signingReport` natijasini backendga berish.
- ✅ iOS `RunnerTests` bundle ID → `uz.jobbank.mobile.RunnerTests`.
- ✅ Release imzosi — `.env` dagi `ANDROID_KEYSTORE_*` orqali (allaqachon bor).
- ✅ Ilova nomi `Jobbank` (Android `label`, iOS `CFBundleName`).
- ✅ iOS: mikrofon ruxsati matni (chatga video yozish).
- ✅ Ishlatilmaydigan statik ma'lumotlar o'chirildi (zaxira bannerlar
  `fallback_banners.dart` ga ko'chirildi).
- ☐ Versiya raqami (`pubspec.yaml` → `version`) har yuklashda.
- ☐ Play Console "Data safety" va App Store "Privacy" anketalari.

## 3. Sinov ☐

- ☐ `flutter pub get`, `flutter analyze`, `flutter build apk` / `ipa`.
- ☐ Mehmon buyurtmasi (SMS kod), real vaqt chat (2 akkaunt), tezkor ariza,
  push (Android), portfolio, xarita, barcha tillar.

## 4. Chat ✅

- ✅ "✓ yuborildi / ✓✓ o'qildi" (`is_read` + `messages.read`).
- ✅ Xabar darhol ko'rinadi (🕓), xato bo'lsa "Yuborilmadi — qayta urinish".
- ✅ Server xatosi matni toast'da (409 / 422 / 429).
- ✅ Fayl ≤ 20 MB tekshiruvi; matn ≤ 2000 belgi.
- ✅ 💬 badge `chat.updated` da yangilanadi.
- ☐ "Yozmoqda..." (Pusher client events yoqilgach).

## 5. Mutaxassis profili ✅

- ✅ Portfolio ishlari: muqova + sarlavha; bosilsa rasmlar, sarlavha, tavsif.
- ✅ "Barchasi" → to'liq portfolio sahifasi (sahifalab).

## 6. Buyurtmalar ✅

- ✅ `in_conversation` → "Usta bog'landi", `rejected` → "Rad etildi".
- ✅ Tezkor ariza kartasi: kategoriya + narx oralig'i.
- ✅ Push kelganda ro'yxat yangilanadi.

## 7. Tezkor ariza ✅

- ✅ Tumanlar serverdan (`/public/regions/by-parent?parent_id=2`), xato
  bo'lsa ilovadagi ro'yxat.

## 8. Akkauntni almashtirish ✅

- ✅ Kirilgan akkauntlar Hive'da (`saved_accounts`), tokenlari xavfsiz xotirada;
  kirish va profil tahririda yangilanadi.
- ✅ Profil → "Akkauntni almashtirish": boshqa akkauntga bir bosishda o'tish,
  chapga surib ro'yxatdan olib tashlash; chiqishda akkaunt ro'yxatdan o'chadi.

## 9. Backend o'zgarganda ⏳

- ⏳ Kun / vaqt tanlash (`booking_schedule_picker.dart` tayyor).
- ⏳ Tezkor arizaga SMS tasdiq qo'shilsa — kod bosqichi.
- ✅ Chat `client_id`: vaqtinchalik xabar server xabari bilan aniq
  almashtiriladi, qayta yuborishda takrorlanmaydi.
- ✅ Tizim bekor qilgan buyurtma: "Usta javob bermadi" (`no_response`),
  "Bo'sh usta topilmadi" (`no_providers`), bekor qiluvchi — Jobbank.

## 10. Backend o'zgarishlari (2026-11-27) ✅

Yangi swagger: `https://jobbank.uz/docs` (kod izohlaridan yaratiladi). Eski
`/swagger/api-docs.json` 2026-11-19 dan beri yangilanmagan.

- ✅ Chat: `GET /user/orders/{id}/messages` — yangidan eskiga, `before_id`
  kursori, `has_more`. Ilova birinchi so'rovda `page` yubormaydi, "yana bor"
  serverning `has_more` idan (`ChatMessagesPage`).
- ✅ `GET /public/pages/{slug}`: "Maxfiylik siyosati" ilova ichida (matn
  bo'lmasa — saytdagi sahifa), "Biz haqimizda"da missiya o'rniga server matni
  (bo'lmasa — ilovadagi matn).
- — `POST /auth/verify-code`, `myid`, `GET /public/cancel-reasons`,
  `/provider/*` (dashboard, earnings, schedule, work-area, location) — usta
  ilovasi uchun; mijoz ilovasiga kerak emas.
- ⏳ SMS kod uzunligi: `/docs` da 6 xonali, eski swagger va ilovada 4 xonali —
  backenddan aniqlash kerak (`AppConstants.authOtpLength`).
- ⏳ `/docs` da manzillar, sozlamalar, ustalar qidiruvi, `stats`,
  `search/popular`, `contact`, `logout` yozilmagan (serverda ishlaydi) —
  hujjatga qo'shilsin.
