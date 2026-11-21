# Backend uchun vazifalar — 4-bosqich (2026-11-20)

Barcha endpointlar `/api/mobile/v1` ostida, 🔒 — Sanctum Bearer token.
Javob formati: `{success, message, data}`.

> **Holat (2026-11-20, 15:30):** backend javobi — `BACKEND_DONE_4.md`.
> - ✅ **1. Chat** — real vaqt, `sender_type`, `messages.read`, `chat.updated`, video
>   muqovasi / davomiyligi, `before_id` sahifalash. Ilovaga ulandi (o'qildi belgisidan tashqari).
>   `/websocket/auth` ham kanal egasini tekshiradi (avvalgi xavotir o'rinsiz).
> - 🟡 **2. Mutaxassis profili** — hammasi qaytadi, portfolio obyektlar ko'rinishida; ilovaga ulandi.
>   `experience_years`, `bio` ma'lumoti bazada yo'q.
> - 🟡 **3, 4.** `ORDER_FLOW.md`, `QUICK_ORDER_FLOW.md` yozilgan — ilova jamoasiga hali yetib kelmagan.
>   Kun / vaqt logikasi egasining qarorini kutyapti.
> - 🟡 **5.** Bildirishnoma `data` sxemasi yozildi; `support_email`, `telegram` — qiymat egasidan kerak.
> - 🟡 **6. FCM** — server tayyor (loyiha `jobbank-6fd4d`); navbat (queue) qilinmagan;
>   haqiqiy qurilmada sinalmagan.

| # | Vazifa | Turi | Muhimlik |
|---|---|---|---|
| 1 | Chat: real vaqt (Pusher) va xabar ma'lumotlari | API + hujjat | Yuqori |
| 2 | Mutaxassis profili uchun to'liq ma'lumot | API + ma'lumotlar bazasi | Yuqori |
| 3 | **Buyurtma logikasi** — to'liq tavsif (MD fayl) | Hujjat | Yuqori |
| 4 | **Tezkor xizmat chaqirish logikasi** — to'liq tavsif (MD fayl) | Hujjat | Yuqori |
| 5 | Oldingi ro'yxatdan qolganlar | API + hujjat | O'rta |
| 6 | **Push-bildirishnomalar (Firebase Cloud Messaging)** | Backend + sozlash | Yuqori |

---

## 1. Chat

Hozir ilova ishlatayotganlar (ishlaydi):
`GET /user/chats`, `GET /user/orders/{id}/messages`,
`POST /user/orders/{id}/messages` (`text` yoki multipart `text` + `files[]`),
`POST /user/orders/{id}/messages/read`.

Muammo: yangi xabar faqat suhbat qayta ochilganda ko'rinadi — real vaqt yo'q.

**Kerak:**

1. **Real vaqt ulanishi (Pusher yoki Laravel Reverb):**
   - ulanish sozlamalari: `key`, `cluster` (yoki `host`, `port`, `scheme`) —
     `GET /public/app-config` ichida `realtime {...}` bo'lib qaytsin;
   - mobil ilova uchun kanal avtorizatsiyasi: `POST /broadcasting/auth`
     **Bearer token bilan** ishlashi kerak (`socket_id`, `channel_name` →
     `{auth}`); aniq manzil va misol javobni yozing.
2. **Kanallar va hodisalar** (nomi va `payload` to'liq yozilsin):
   - `private-order.{id}` → `message.sent` — xabar obyekti `GET .../messages`
     dagi bilan **bir xil** shaklda (`id, text, files[], sender_id, is_mine,
     type, created_at`). Eslatma: `is_mine` hodisada har tinglovchi uchun
     to'g'ri bo'lmaydi — `sender_type` (`client` / `provider` / `system`)
     ham qo'shing;
   - `private-order.{id}` → `messages.read` — qarshi tomon o'qidi
     (`read_at`, oxirgi o'qilgan xabar `id`si);
   - `private-user.{id}` → `chat.updated` — suhbatlar ro'yxati uchun:
     `order_id`, `last_message`, `unread_count` (ro'yxat sahifasi va
     pastki menyudagi belgi uchun);
   - (ixtiyoriy) `typing` — "yozmoqda..." ko'rsatish uchun client event.
3. **Xabar obyektida qo'shimcha maydonlar:**
   - `is_read` / `read_at` — "✓✓ o'qildi" belgisi uchun;
   - fayllar: `files[] {url, type (image|video), mime, size, width, height}`;
   - video uchun `thumbnail_url` (muqova) va `duration` (soniya) — ilovada
     video muqovasi va davomiyligi ko'rsatiladi.
4. **Sahifalash:** `GET .../messages` — `before_id` (yoki `cursor`) bilan
   eskiroq xabarlarni yuklash; tartib (yangidan eskiga yoki aksincha) aniq
   yozilsin.
5. **Qoidalar (hujjatda yozilsin):**
   - chat qaysi buyurtma holatlarida ochiq (masalan, usta tayinlangandan
     yakunlanganigacha), yopiq holatda `POST` qanday xato qaytaradi;
   - fayllar chegarasi: soni (≤ 5?), bitta fayl hajmi, ruxsat etilgan turlar;
   - tizim xabarlari (`type: system`) qachon yoziladi va matni qaysi tilda.
6. **Push (FCM):** yangi xabar kelganda `chat_message` push —
   `data {order_id, order_number, message_id, sender_name}`; ilova ochiq va
   shu suhbatda bo'lsa push kelmasa ham bo'ladi (ilova o'zi yashiradi).
7. **Suhbatlar ro'yxati** (`GET /user/chats`) javob sxemasi swagger'da to'liq
   yozilsin: `order_id, order_number, status, service {id, title},
   peer {id, full_name, avatar, profession}, last_message, unread_count,
   updated_at`.

---

## 2. Mutaxassis profili

Ilovada **mutaxassis profili**, **xizmat sahifasidagi usta kartasi** va
**qidiruvdagi "Xodimlar"** ro'yxati shu ma'lumotlardan chiziladi.
Endpointlar: `GET /public/providers`, `GET /public/providers/{id}`,
`GET /public/services/{id}` (`provider` ichida).

**`GET /public/providers/{id}` quyidagilarni qaytarsin:**

| Maydon | Ilovada qayerda | Holat |
|---|---|---|
| `id`, `full_name`, `avatar` | Sarlavha | ✅ bor |
| `profession` (kasbi, 3 tilda: `profession_uz/ru/en` yoki obyekt) | Ism ostida, qidiruv | 🟡 atigi 25% ustada |
| `is_verified` | "Tasdiqlangan" belgisi | ✅ bor |
| `rating`, `reviews_count`, `rating_breakdown {5,4,3,2,1}` | Reyting bloki | ✅ bor |
| `orders_count` (bajarilgan buyurtmalar) | Statistika | ✅ bor |
| `experience_years` | "5 yil tajriba" | ❌ bo'sh |
| `bio` (o'zi haqida, 3 tilda) | "Usta haqida" | ❌ bo'sh |
| `region`, `district` (`{id, name_uz, name_ru, name_en}`) | "Manzil: Chilonzor" | ✅ 95% |
| `registered_at` | "Jobbank'da 2 yildan beri" | ✅ bor |
| `categories[]` (`{id, title_uz/ru/en, icon}`) | Yo'nalishlar | ✅ bor |
| `portfolio[]` — `{id, title, description, images[] (to'liq URL), created_at}` | **Portfolio bo'limi** (yangi) | ❌ yo'q |
| `is_available` / `status` (bo'sh / band) | "Hozir band" belgisi | ❓ yozilsin |
| `phone` | Faqat buyurtmasi bor mijozga | ❓ qoida yozilsin |

**Kerak:**
1. Mavjud ustalar uchun bo'sh maydonlarni to'ldirish: `profession` —
   bo'sh bo'lsa asosiy xizmat kategoriyasidan avtomatik; `experience_years`,
   `bio` — admin panel yoki ustalar ilovasi orqali.
2. Ustalar ro'yxatdan o'tishida `profession`, `district`, `experience_years`
   majburiy, `bio` va portfolio — tavsiya etiladi.
3. `portfolio[]` — `GET /public/providers/{id}` ichida yoki alohida
   `GET /public/providers/{id}/portfolio` (sahifalab).
4. Swagger'da javob sxemasi to'liq va misol bilan yozilsin.

---

## 3. Buyurtma logikasi — MD fayl so'raymiz

Ilovada buyurtma oqimini to'g'ri qurish uchun backend tomonidan **to'liq
tavsif MD faylda** yozib berilsin (`ORDER_FLOW.md`). Unda bo'lishi kerak:

1. **Holatlar ro'yxati** (`status` qiymatlari) va har birining ma'nosi;
   holatlar o'rtasidagi o'tishlar (diagramma yoki jadval): kim (mijoz /
   usta / admin / tizim) va qachon o'zgartiradi.
2. **Buyurtma yaratish:** kirgan foydalanuvchi (`POST /user/services/{id}/order`)
   va mehmon (`send-code` → `POST /public/services/{id}/order`) — majburiy
   va ixtiyoriy maydonlar, xato javoblari (422, 429 va hokazo).
3. **Usta tayinlanishi:** avtomatik yoki qo'lda; qancha vaqt ichida; usta
   rad etsa nima bo'ladi; mijozga qanday xabar boradi.
4. **Narx:** `price`, `final_price`, `call_fee` — qachon va kim belgilaydi,
   mijoz qachon to'laydi, chaqiruv narxi qaysi holatda olinadi.
5. **Bekor qilish:** mijoz qaysi holatlarda bekor qila oladi, sabablar
   ro'yxati (`cancel_reason` kalitlari), usta bekor qilsa nima bo'ladi.
6. **Yakunlash va baholash:** kim yakunlaydi, mijoz qachongacha baho qo'ya
   oladi, baho o'zgartirilsa bo'ladimi.
7. **Har bir holatda yuboriladigan bildirishnomalar** (`type` va `data`).
8. **Kun va vaqt:** hozir ilova `preferred_date` va `time_slot`
   **yubormaydi** — siz bu qismni o'zgartirmoqchisiz. Yangi logika
   tayyor bo'lganda shu faylda yozib bering (maydonlar, bo'sh vaqtlar
   ro'yxati endpointi, qoidalar).

---

## 4. Tezkor xizmat chaqirish logikasi — MD fayl so'raymiz

"Tezkor ariza" (ilovada markaziy ⚡ tugma) uchun ham **alohida MD fayl**
yozib berilsin (`QUICK_ORDER_FLOW.md`):

1. Oqim bosqichlari: telefon → SMS kod → ariza (`send-code`, `verify` va
   ariza endpointlari, majburiy maydonlar, `order_id` qaytishi).
2. Kirgan foydalanuvchi uchun SMS kod kerakmi yoki to'g'ridan-to'g'ri
   yuboriladimi.
3. Ariza oddiy buyurtmadan nimasi bilan farq qiladi: xizmat tanlanmaydi —
   kim (operator / tizim) usta va xizmatni tanlaydi, qancha vaqtda.
4. Ariza holatlari va "Buyurtmalarim"da qanday ko'rinadi (`type: quick` yoki
   boshqa belgi).
5. Tuman / hudud: qaysi `region_id` lar qabul qilinadi (hozir ilovada 12 ta
   Toshkent tumani yozilgan — server ro'yxatidan olish kerakmi).
6. Operator qo'ng'iroq qiladimi, mijozga qanday bildirishnomalar boradi.
7. Cheklovlar: bir telefondan kuniga nechta ariza, SMS qayta yuborish vaqti.

---

## 5. Oldingi ro'yxatdan qolganlar

- `app-config` da `support_email` va `telegram` bo'sh (`BACKEND_TASKS.md`, 4).
- Bildirishnomalar `data` si: `order_completed` dagi `rating`,
  `order_cancelled` dagi `canceled_by` / `cancel_reason`, `chat_message`,
  `promo` / `system` — swagger'da yozilsin (`BACKEND_TASKS_3.md`, 1).
- Push-bildirishnomalar — 6-bo'limga qarang.

---

## 6. Push-bildirishnomalar (Firebase Cloud Messaging)

Firebase loyihasi ochiladi va sizga **service account JSON** fayli beriladi
(Firebase Console → Project settings → Service accounts → *Generate new
private key*). Shu fayl bilan backend push yuboradi.

> ⚠️ Bu JSON — maxfiy kalit. Git'ga qo'shmang, serverda `.env` / maxfiy
> joyda saqlang (masalan, `FIREBASE_CREDENTIALS=/path/to/firebase.json`).
> `google-services.json` va `GoogleService-Info.plist` — bu boshqa fayllar,
> ular ilovaga qo'yiladi, backendga kerak emas.

**Kerak:**

1. **Yuborish:** FCM **HTTP v1 API** orqali (eski "legacy server key"
   o'chirilgan). Laravel uchun masalan `kreait/laravel-firebase` yoki
   `laravel-notification-channels/fcm` paketi.
2. **Qurilma tokenlari** (endpointlar mavjud — tasdiqlang va swagger'da
   yozing):
   - `POST /auth/device-token {token, platform: android|ios, lang}` — ilova
     kirgach va token yangilanganda chaqiradi; token userga bog'lanadi;
   - `DELETE /auth/device-token {token}` — chiqishda;
   - bitta user'da bir nechta qurilma bo'lishi mumkin — hammasiga yuboring;
   - FCM `UNREGISTERED` / `INVALID_ARGUMENT` qaytarsa — tokenni bazadan
     o'chiring;
   - `/user/fcm-token` ham bor — ikkalasidan bittasini qoldiring va
     qaysi biri ekanini yozing.
3. **Qachon push yuboriladi** — `GET /user/notifications` ga yoziladigan har
   bir bildirishnoma push sifatida ham ketsin:

   | Hodisa | `data.type` | `data` dagi qo'shimchalar |
   |---|---|---|
   | Buyurtma qabul qilindi | `request_accepted` | `order_id`, `order_number` |
   | Usta biriktirildi | `master_assigned` | `order_id`, `order_number` |
   | Usta yo'lda | `master_on_the_way` | `order_id`, `order_number` |
   | Bajarildi / baholash | `order_completed` / `rate_request` | `order_id`, `order_number` |
   | Bekor qilindi | `order_cancelled` | `order_id`, `order_number` |
   | Yangi chat xabari | `chat_message` | `order_id`, `order_number`, `message_id` |
   | Usta bo'shadi | `service_available` | `service_id` |
   | Aksiya / tizim | `promo` / `system` | (ixtiyoriy `url`) |

4. **Xabar formati** (misol):

   ```json
   {
     "message": {
       "token": "<device_token>",
       "notification": { "title": "Usta yo'lda", "body": "Alisher 15 daqiqada yetib keladi" },
       "data": {
         "type": "master_on_the_way",
         "notification_id": "123",
         "order_id": "45",
         "order_number": "JB-45"
       },
       "android": { "priority": "high", "notification": { "channel_id": "jobbank_default", "sound": "default" } },
       "apns": { "payload": { "aps": { "sound": "default", "badge": 1 } } }
     }
   }
   ```

   - `data` ichidagi **barcha qiymatlar string** bo'lishi shart (FCM talabi);
   - `notification_id` — ilova push bosilganda shu bildirishnomani
     "o'qilgan" qiladi;
   - `badge` — o'qilmagan bildirishnomalar soni.
5. **Til:** sarlavha va matn foydalanuvchi tilida (`uz`, `uz-Cyrl`, `ru`,
   `en`). Til `device-token` dagi `lang` dan yoki oxirgi so'rovdagi
   `Accept-Language` dan saqlanadi.
6. **Sozlama:** `GET|PUT /user/settings {push_enabled}` — `false` bo'lsa
   push yubormang (bildirishnoma ro'yxatga yozilaveradi).
7. **Navbat:** push'lar queue orqali yuborilsin (so'rov sekinlashmasin).
8. **Sinov uchun:** test foydalanuvchiga push yuboradigan admin buyruq yoki
   endpoint (masalan, `php artisan push:test {user_id}`).

**Ilova tomonida (biz qilamiz):** Firebase SDK, ruxsat so'rash, tokenni
yuborish, push bosilganda kerakli sahifani ochish. **iOS uchun** Firebase
Console'ga APNs kaliti (`.p8`, Apple Developer akkauntidan) yuklanishi kerak
— buni ilova egasi qiladi.
