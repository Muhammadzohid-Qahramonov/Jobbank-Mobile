# Backend — 5-bosqich (2026-11-20): nima qilindi

Hammasi jonli serverda (`/api/mobile/v1`), swagger qayta generatsiya qilingan. Har bir o'zgarish jonli bazada rollback qilinadigan sinovdan o'tgan.

## 1. Firebase (`jobbank-6fd4d`)
- **Android ilova qo'shildi:** `uz.jobbank.mobile` (appId `1:1023511213951:android:fed06b09b9369b90958c4a`). Eski `com.example.jobbank` o'chirilmadi. Yangi `google-services.json` ikkala ilovani ham o'z ichiga oladi (fayl alohida yuborilgan).
- **SHA-1 / SHA-256 qo'shilmadi:** release keystore'ning barmoq izlari menda yo'q. Ularni yuboring (yoki Firebase Console → Project settings → Android ilova → Add fingerprint), men API orqali qo'shaman.
- **iOS APNs kaliti (`.p8`):** faqat Apple Developer akkauntidan; Firebase Console → Cloud Messaging → Apple app configuration'ga egasi yuklaydi. Busiz iPhone'ga push kelmaydi.
- Eski loyiha bilan ikki marta yuborish (fallback) saqlangan; yangi ilova do'konga chiqqach olib tashlanadi.

## 2. Push
- Takroriy push tuzatildi: `ProvOC::updateStatus` o'zining alohida FCM'ini (`order_status_update`) yubormaydi. Mijozga bitta push — `Order::updated` → `UserNotification::forOrderChange` orqali (`data`: `type`, `kind`, `notification_id`, `order_id`, `order_number`).
- Navbat (queue): hali yo'q. `QUEUE_CONNECTION=sync` butun server uchun umumiy.
- Haqiqiy qurilmada sinov: yangi ilova token yuborgach `php artisan push:test {user_id} --kind=...`.

## 3. Buyurtma oqimi
1. **Usta bekor/rad etsa** `canceled_by='provider'`, `cancel_reason` (so'rovda `cancel_reason`, ≤40 belgi; bo'lmasa `other`), ixtiyoriy `cancel_comment`. Mijoz bildirishnomasi `data.canceled_by=provider`.
2. **Tezkor rad etish:** boshqa mos ustalar bo'lsa ariza ularga qayta tarqatiladi, status `pending` qoladi va mijozga "rad etildi" ketmaydi. Rad etgan ustaga qayta ketmaydi. Hech kim topilmasa — `rejected` (`canceled_by=provider`, `cancel_reason=no_providers`).
3. **Tezkor accept poygasi:** buyurtma qatori tranzaksiya ichida `lockForUpdate` bilan qulflanadi; ikkinchi usta `400` oladi.
4. **Status qoidalari** (`POST /provider/orders/{id}/status`): `pending → accepted|rejected|canceled`; `accepted → in_conversation|on_the_way|canceled`; `in_conversation → on_the_way|done|canceled`; `on_the_way → done|canceled`. Boshqasi `409` (`current_status`, `allowed_statuses`). `done/canceled/rejected` dan chiqib bo'lmaydi (`400`). Tekshiruv xato maydon `422`, topilmasa `404`.
5. **Timeout:** `orders:expire-pending` (har 10 daqiqada). Usta `120` daqiqa (`ORDER_PENDING_TIMEOUT_MIN`) javob bermagan `service` buyurtma `canceled` bo'ladi: `canceled_by=admin`, `cancel_reason=no_response` (ilova enum'i buzilmasin deb `admin`), mijozga bildirishnoma va push ketadi. Faqat oxirgi 72 soatdagi buyurtmalarga tegiladi (216 ta eski "osilib qolgan"ga tegilmagan). Boshqa ustaga taklif qilish yo'q.
6. **`final_price`, `call_fee`:** `POST /provider/orders/{id}/status` `status=done` bilan `final_price` va `call_fee` (≥ 0) qabul qiladi, javobda ham qaytadi, mijoz buyurtmasida ko'rinadi.
7. **`preferred_date` / `time_slot`:** yangi mantiq hali aytilmagan, hech narsa o'zgarmadi.

## 4. Tezkor ariza himoyasi (`POST /tezkor/orders`)
- IP bo'yicha `5/daqiqa` → `429`. Sayt Cloudflare orqasida, shuning uchun IP `CF-Connecting-IP` dan olinadi.
- Telefon (mijoz) bo'yicha sutkada `5` ta → `429`.
- 10 daqiqa ichida shu mijoz va kategoriya uchun ariza bo'lsa yangisi yaratilmaydi: `200`, `data.duplicate=true`, avvalgi `order_id` va `group_key`. Yangi arizada `data.duplicate=false`.
- Login qilmagan mehmon: bloklangan akkaunt `403`, usta/admin raqami `422`.
- SMS tasdiq qo'shilmadi (kerak bo'lsa `send-code` oqimi mehmon buyurtmasidagidek qilinadi, oldindan aytib beraman).

## 5. Chat
- `heic`/`heif` qabul qilinadi va serverda JPEG ga o'giriladi (sinovda 1280×854 JPEG chiqdi). `m4v` → MP4 (avval nusxa, bo'lmasa qayta kodlash). Javobdagi `mime`/`url` — o'girilgan fayl. O'girib bo'lmasa `422`.
- `client_id` (string ≤ 64): javobda, `message.sent` hodisasida va `GET messages` da qaytadi. Shu `client_id` bilan qayta yuborilsa yangi xabar yaratilmaydi: avvalgisi `200` bilan qaytadi, hodisa/push takrorlanmaydi. (`order_messages.client_id` ustuni qo'shildi.)

## 6. Swagger
`GET /public/providers/{id}/portfolio` swagger'da bor (`/api/mobile/v1/public/providers/{id}/portfolio`, `data.portfolio[]`, `pagination`). Sizdagi nusxa eskirgan bo'lsa `/api/documentation` dan qayta oling.

## 7. Ma'lumotlar va sozlamalar
- `app-config` qiymatlari `.env` dan: `APP_SUPPORT_EMAIL`, `APP_SUPPORT_TELEGRAM`, `APP_ANDROID_STORE_URL`, `APP_IOS_STORE_URL`. Qiymatlar hali berilmagan, kerak bo'lganda yuboring.
- Ustalarda `experience_years` / `bio` / tuman, portfolio qo'shish (ustalar ilovasi / admin panel) — ma'lumot yo'q va A/B qarori kutilmoqda; to'qib yozilmadi.

## 8. Pusher siri
`config/broadcasting.php` endi `.env` dan o'qiydi (`PUSHER_APP_KEY`, `PUSHER_APP_SECRET`, `PUSHER_APP_ID`, `PUSHER_APP_CLUSTER`; serverning `.env`'ida qiymatlar allaqachon bor edi va koddagi bilan bir xil). Kodda sir qolmadi. **Eski sir git tarixida qoladi**, shuning uchun Pusher dashboard'da yangi sirni egasi yaratishi kerak, keyin serverdagi `.env` dagi `PUSHER_APP_SECRET` almashtiriladi (men qilaman).

## Boshqa kuzatuvlar
- Cloudflare orqasida `request()->ip()` Cloudflare tugunini beradi (`bootstrap/app.php` da `trustProxies` yo'q). Boshqa `throttle:` chegaralari (login, kod yuborish) ham shu sababli ko'p foydalanuvchini bitta IP deb sanashi mumkin. Tezkor arizada CF sarlavhasi bilan aylanib o'tilgan, qolganlarida o'zgartirmadim.
- Orqada qolgan cache katalogi egalik muammosi (root yaratgan `storage/framework/cache` ichidagi papkalar) tuzatildi, bu `schedule:run` / `withoutOverlapping` ni to'sib qo'yishi mumkin edi.
