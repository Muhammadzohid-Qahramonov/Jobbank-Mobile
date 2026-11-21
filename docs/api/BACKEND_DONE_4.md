# Backend — 4-bosqich (2026-11-20): nima qilindi

Hammasi jonli serverda (`/api/mobile/v1`). Swagger qayta generatsiya qilingan. Hujjatlar: `ORDER_FLOW.md`, `QUICK_ORDER_FLOW.md`.

## 1. Chat (real vaqt)

**Ulanish.** `GET /public/app-config` → `data.realtime`:
```json
{"driver":"pusher","key":"29be388312f105a1bb8b","cluster":"ap2","force_tls":true,"auth_endpoint":"https://jobbank.uz/api/mobile/v1/broadcasting/auth"}
```
Pusher client `authEndpoint = auth_endpoint`, header `Authorization: Bearer <token>`. So'rov `POST`, body `socket_id`, `channel_name` → `{"auth":"<key>:<signature>"}`. Ishtirokchi bo'lmasa `403 {"error":"Forbidden"}`.
(Eski `GET/POST /websocket/auth` ham shu tekshiruvni qiladi.)

**Kanallar** (faqat shular uchun avtorizatsiya ruxsat beriladi):
- `private-order.{id}` — faqat shu buyurtmaning mijozi va biriktirilgan ustasi.
- `private-user.{id}` — faqat o'sha foydalanuvchining o'zi.

**Hodisalar:**
| Kanal | Hodisa | Payload |
|---|---|---|
| `private-order.{id}` | `message.sent` | xabar obyekti (pastda), `GET .../messages` dagi bilan bir xil. `is_mine` yuboruvchiga nisbatan, shuning uchun tinglovchi `sender_type` yoki `sender_id` ni ishlatsin |
| `private-order.{id}` | `messages.read` | `{order_id, reader_id, read_at, last_read_message_id}` — qarshi tomon o'qidi |
| `private-user.{id}` | `chat.updated` | `{order_id, order_number, last_message, unread_count, total_unread}` (`is_mine` shu user'ga nisbatan) |

`typing` (client event): Pusher dashboard'da "Enable client events" yoqilgan bo'lishi kerak; hozir yoqilganini tekshirmadim. Server kodi bu hodisaga bog'liq emas.

**Xabar obyekti:**
```json
{"id":88,"order_id":123,"sender_id":5,"sender_type":"client|provider|system","is_mine":true,
 "type":"text|image|video|system","text":"...","is_read":false,"read_at":null,"created_at":"ISO",
 "files":[{"url":"...","type":"image|video","mime":"image/jpeg","size":12345,"width":300,"height":200,
           "thumbnail_url":null,"duration":null}]}
```
Video: `thumbnail_url` (ffmpeg, 480px JPEG) va `duration` (soniya). Eski xabarlardagi fayllarda mime/size/o'lcham yo'q (`null`).

**Sahifalash.** `GET /user/orders/{id}/messages` — tartib YANGIDAN ESKIGA. `?before_id=<eng kichik id>&per_page=30` → eskiroqlari; javobda `has_more`, `next_before_id`. Eski `page` ham ishlaydi.

**Qoidalar.**
- Chat mijoz va biriktirilgan usta uchun. `canceled` yoki `rejected` buyurtmada `POST` → `409`. Boshqa holatlarda ochiq.
- Matn ≤ 2000 belgi; fayllar ≤ 5 ta, har biri ≤ 20 MB; `jpg, jpeg, png, webp, mp4, mov`. Matn yoki fayl kerak (`422`). Tezlik: 60/daqiqa.
- `type: system` xabarlar hozircha hech qayerda yozilmaydi (format tayyor, yozuvchi yo'q).
- Push: qarshi tomonga `chat_message`, `data {type, kind, order_id, order_number, message_id, sender_name, badge}`. Ilova o'zi yashiradi.
- `GET /user/chats` swagger'da to'liq yozilgan (`order_id, order_number, status, service, peer, last_message, unread_count`).

## 2. Mutaxassis profili

`GET /public/providers/{id}` → `provider` ga qo'shildi: `profession_uz/ru/en`, `region_info`, `district_info` (`{id,name_uz,name_ru,name_en}` yoki `null`), `categories[] {id,title_uz,title_ru,title_en,icon}`, `is_available`, `status` (`available|busy`). Eski kalitlar (`profession`, `district` matn) o'zgarmadi.
- `portfolio` endi OBYEKTLAR massivi (oldin URL'lar edi): `[{id,title,description,images[],created_at}]`, oxirgi 12 ta. To'liq: `GET /public/providers/{id}/portfolio?page&per_page`.
- `phone` ommaviy profilda qaytmaydi; faqat buyurtmasi bor mijozga (buyurtma/chat javoblarida).

**Qilinmadi (ma'lumot yo'q):** 626 ustaning birortasida `experience`, `description` (bio) va `district_id/region_id` to'ldirilmagan. `profession` o'zi yozilmagan bo'lsa kategoriyadan chiqadi (ru/en ham shu orqali). `bio` bazada bitta matn, 3 tilga tarjima qilinmagan. Admin panel/ro'yxatdan o'tishda majburiy qilish kodi yozilmagan: egasi tasdig'i kutilmoqda.

## 3, 4. Buyurtma va tezkor ariza

`ORDER_FLOW.md`, `QUICK_ORDER_FLOW.md` (koddagi REAL holat). `preferred_date`/`time_slot` yangi logikasi egasidan kutilmoqda, o'ylab topilmagan.

## 5. Oldingi ro'yxatdan

- Bildirishnoma `data` sxemasi swagger'da yozilgan (`rating`, `canceled_by`, `cancel_reason`, `chat_message`, `promo/system`).
- `app-config`: `support_email` va `telegram` hali bo'sh: qiymatlar egasidan kerak (server `.env`/`config/mobile.php`).

## 6. Push (FCM)

- Firebase service account (`jobbank-6fd4d`) serverda `storage/app/firebase/jobbank-6fd4d.json` (640, git'da emas). Eski loyiha (`jobbankmobile-2452a`) ham ishlayapti: har token avval eskisiga, `SENDER_ID_MISMATCH`/yaroqsiz bo'lsa yangisiga yuboriladi. `.env` o'zgarmadi.
- Yaroqsiz token (`UNREGISTERED`, yaroqsiz registration token) ikkala loyihada ham rad etilsa bazadan avtomatik o'chiriladi.
- `data`: `type` (= `kind`), `notification_id`, `order_id`, `order_number`, `service_id`/`message_id`/`sender_name` (kerak bo'lganda), `badge` (o'qilmagan bildirishnomalar soni; iOS `aps.badge`). Hamma qiymat string. Yangi loyiha uchun sarlavhada `JobBank:` prefiksi yo'q, Android kanali `jobbank_default`.
- Qurilma tokeni: `POST /auth/device-token {token, platform, lang}` (qoldiriladi) va `DELETE /auth/device-token`. `/user/fcm-token` eski mijozlar uchun qolgan, ilova ishlatmasin. `lang`: `uz | uz-Cyrl | ru | en` (uz-Cyrl `uz` sifatida saqlanadi); bo'lmasa `Accept-Language`.
- `push_enabled=false` bo'lsa push ketmaydi, bildirishnoma ro'yxatga yoziladi.
- Sinov: `php artisan push:test {user_id} [--kind=system] [--title=] [--body=]` (serverda `sudo -u jobbank`).
- **Navbat: qilinmadi.** `QUEUE_CONNECTION=sync` (hamma ish uchun umumiy), uni almashtirish boshqa ishlarga ta'sir qiladi. Push hozir so'rov ichida (taym-aut 10 s) yuboriladi.
- **Haqiqiy qurilmada sinalmagan:** yangi ilova hali tokenlar yubormagan; ikkala loyiha uchun autentifikatsiya soxta token bilan tekshirilgan (FCM ikkalasidan ham "token yaroqsiz" deb javob berdi, ya'ni kalitlar qabul qilingan). iOS uchun APNs kaliti (.p8) Firebase Console'ga yuklanishi kerak.

## Topilmalar (diqqat)

1. `POST /tezkor/orders` ochiq: autentifikatsiya yo'q, SMS yo'q, tezlik chegarasi yo'q (`QUICK_ORDER_FLOW.md`). Spam xavfi.
2. Usta buyurtmani bekor qilsa/rad etsa `canceled_by`/`cancel_reason` yozilmaydi; mijozga noto'g'ri bekor qiluvchi ko'rinishi mumkin (`ORDER_FLOW.md`).
3. `config/broadcasting.php` da Pusher kaliti/sirri to'g'ridan-to'g'ri yozilgan (env emas) va git tarixida bor. Sirni almashtirish tavsiya etiladi.
