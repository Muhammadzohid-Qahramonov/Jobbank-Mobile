# Backend uchun vazifalar — 5-bosqich (2026-11-20)

Mobil ilovada bajarilgan ishlar (push, chat, portfolio, tezkor ariza) to'liq
ishlashi va ilova do'konlarga chiqishi uchun backend tomonidan kerak
bo'ladiganlar. Barcha endpointlar `/api/mobile/v1` ostida.

| # | Vazifa | Muhimlik |
|---|---|---|
| 1 | Firebase: Android ilovani `uz.jobbank.mobile` bilan qo'shish, APNs kaliti | 🔴 Yuqori |
| 2 | Push'ni haqiqiy qurilmada sinash va takroriy push'ni tuzatish | 🔴 Yuqori |
| 3 | Buyurtma oqimidagi xatolar (`ORDER_FLOW.md` topilmalari) | 🔴 Yuqori |
| 4 | Tezkor ariza himoyasi (spam) | 🔴 Yuqori |
| 5 | Chat: fayl turlari va takrorlanishni oldini olish | 🟡 O'rta |
| 6 | Swagger: portfolio endpointi | 🟡 O'rta |
| 7 | Ma'lumotlar va sozlamalar | 🟡 O'rta |
| 8 | Xavfsizlik: Pusher sirini almashtirish | 🟡 O'rta |

---

## 1. Firebase (`jobbank-6fd4d`) 🔴

Google Play `com.example.*` paket nomli ilovalarni qabul qilmaydi, shuning
uchun Android ilova `uz.jobbank.mobile` nomiga o'tadi (iOS'da allaqachon
`uz.jobbank.mobile`).

1. Firebase Console → Project settings → **Add app → Android**, paket nomi
   `uz.jobbank.mobile`. Yangi `google-services.json` ni mobil jamoaga bering
   (eski `com.example.jobbank` ilovasini o'chirmang — test qurilmalar uchun).
2. Android ilovaga **SHA-1 / SHA-256** (release keystore) qo'shing.
3. **iOS:** Apple Developer → Keys → APNs kaliti (`.p8`) yarating va Firebase
   Console → Cloud Messaging → Apple app configuration ga yuklang
   (Key ID, Team ID bilan). Busiz iPhone'ga push kelmaydi.
4. Eski loyiha (`jobbankmobile-2452a`) bilan ikki marta yuborish mantiqi —
   yangi ilova do'konga chiqqach olib tashlansin.

## 2. Push — sinov va tuzatish 🔴

Ilova tomoni tayyor: kirgach `POST /auth/device-token {token, platform, lang}`,
chiqishda `DELETE /auth/device-token {token}`; push bosilganda `data.type`
bo'yicha sahifa ochiladi va `notification_id` o'qilgan qilinadi.

1. Ilovaning test build'i o'rnatilgach, `php artisan push:test {user_id}` bilan
   har bir tur sinalsin: `master_assigned`, `request_accepted`,
   `master_on_the_way`, `order_completed`, `rate_request`, `order_cancelled`,
   `chat_message`, `service_available`, `system`.
2. Har bir push `data` sida bo'lsin (hammasi string): `type`, `notification_id`,
   `order_number` (buyurtma va chat turlarida), `service_id`
   (`service_available`).
3. **Takroriy push:** `ProvOC::updateStatus` o'z FCM'ini (`order_status_update`)
   ham yuboradi — bitta holat o'zgarishiga mijozga ikki push. Bittasini qoldiring.
4. Push'larni navbat (queue) orqali yuborish — `QUEUE_CONNECTION` ni almashtirish
   mumkin bo'lganda (hozir so'rov ichida, 10 s taym-aut).

## 3. Buyurtma oqimidagi xatolar (`ORDER_FLOW.md`) 🔴

1. Usta bekor qilsa / rad etsa `canceled_by = 'provider'` va `cancel_reason`
   yozilsin — hozir mijoz "admin bekor qildi" deb ko'radi.
2. Tezkor arizani usta rad etib, ariza boshqa ustalarga qayta tarqatilganda
   mijozga `order_cancelled` ("rad etildi") yuborilmasin — ariza hali faol.
3. Tezkor `accept` da poyga: ikki usta bir vaqtda qabul qilsa ikkalasiga
   tushishi mumkin — tranzaksiya / `lockForUpdate` bilan.
4. `ProvOC::updateStatus` da holat o'tish qoidalari: masalan `pending → done`
   bo'lmasin (faqat ketma-ket: `accepted → in_conversation → on_the_way → done`).
5. Oddiy (service) buyurtmada usta javob bermasa `pending` abadiy qoladi —
   timeout (masalan, N daqiqadan keyin mijozga xabar va bekor qilish /
   boshqa ustaga taklif).
6. `final_price` va `call_fee` — ularni yozadigan joy yo'q. Usta buyurtmani
   yakunlaganda yakuniy narxni kiritishi (`POST /provider/orders/{id}/status`
   ga `final_price`) — ilova bu maydonlarni allaqachon ko'rsatadi.
7. Kun / vaqt (`preferred_date`, `time_slot`) — yangi mantiq tayyor bo'lganda
   `ORDER_FLOW.md` ning 8-bo'limiga yozing; ilova hozir bu maydonlarni
   yubormaydi.

## 4. Tezkor ariza himoyasi 🔴

`POST /tezkor/orders` ochiq: tizimga kirish, SMS va tezlik chegarasi yo'q,
har bir ariza ustalarga SMS yuboradi.

1. Kamida: `throttle` (masalan, IP bo'yicha 5/daqiqa) va telefon bo'yicha
   kunlik limit + 10 daqiqa ichida dublikatni qaytarish.
2. Telefon bloklangan akkauntga yoki usta/admin raqamiga tegishli bo'lsa —
   rad etish (mehmon buyurtmasidagi kabi).
3. Agar SMS tasdiq qo'shilsa — endpointlarni (`send-code`, javob, xatolar)
   oldindan yozib bering, ilovada kod bosqichi qo'shiladi.

## 5. Chat 🟡

1. **iPhone rasmlari:** iOS galereyasidan `heic` / `heif` keladi, server faqat
   `jpg, jpeg, png, webp, mp4, mov` qabul qiladi. `heic/heif` (va `m4v`) ni
   qabul qilib, serverda JPEG / MP4 ga o'giring.
2. **Takrorlanish:** ilova xabarni darhol ko'rsatadi ("yuborilmoqda").
   `POST /user/orders/{id}/messages` da ixtiyoriy `client_id` (string) qabul
   qilib, javobda va `message.sent` hodisasida qaytaring — ilova vaqtinchalik
   xabarni aynan shu bilan almashtiradi.

## 6. Swagger 🟡

- `GET /public/providers/{id}/portfolio?page&per_page` swagger'da yo'q —
  javob sxemasi (`data.portfolio[] {id, title, description, images[],
  created_at}`, `pagination`) va misol bilan qo'shing.

## 7. Ma'lumotlar va sozlamalar 🟡

1. `app-config`: `support_email`, `telegram` (ilova o'zi ko'rsatadi);
   do'konlarga chiqqach `android.store_url`, `ios.store_url`.
2. Ustalarda `experience_years` va `bio` bo'sh (626 ta) — to'ldirish va
   ro'yxatdan o'tishda so'rash.
3. Portfolio — ustalar ilovasidan / admin paneldan ish qo'shish imkoni
   (hozir barcha ustalarda bo'sh).

## 8. Xavfsizlik 🟡

- `config/broadcasting.php` dagi Pusher sirini `.env` ga ko'chirib, Pusher
  dashboard'da yangi sir yarating (git tarixida eski sir qolgan). Ilova
  kalitni `app-config` dan oladi — almashtirish ilovaga ta'sir qilmaydi.
