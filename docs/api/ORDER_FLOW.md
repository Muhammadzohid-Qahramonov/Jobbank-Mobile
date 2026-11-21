# ORDER_FLOW — buyurtma oqimi (kodda REAL holat)

Sana: 2026-11-20. Manba: shu papkadagi kod (faqat o'qildi). Mobil API prefiksi `/api/mobile/v1`. Marshrutlar: `routes/api-mobile.php`.
Qisqartmalar (`app/Http/Controllers/Api/Mobile/...`): `SvcOC` = `User/ServiceOrderController`, `GuestOC` = `Public/GuestOrderController`, `TezkorOC` = `Tezkor/OrderController`, `ProvOC` = `Provider/OrderController`, `UserOC` = `User/OrderController`, `UExtras` = `User/UserExtrasController`, `RevC` = `User/ReviewController`. Model: `app/Models/Order.php`, `app/Models/UserNotification.php`.
Batafsil nomuvofiqliklar auditi: `ORDER_LIFECYCLE.md` (bu hujjatdagi asosiy faktlar koddan qayta tekshirildi).

Buyurtma ikki turda: `type = service` (aniq xizmatga, usta oldindan biriktirilgan) va `type = tezkor` (usta yo'q, hamma mos ustalarga ketadi — batafsil `QUICK_ORDER_FLOW.md`).

---

## 1. Statuslar va o'tishlar

`orders.status` — oddiy string (enum emas), default `pending`. Konstantalar `Order.php:23-29`.

| Status | Ma'nosi |
|---|---|
| `pending` | yaratilgan, usta hali "olmagan". service: usta oldindan biriktirilgan; tezkor: `provider_id = null` |
| `accepted` | usta qabul qildi / biriktirildi |
| `in_conversation` | usta mijoz bilan gaplashmoqda ("gaplashyapman") |
| `on_the_way` | usta yo'lda (kodda "tezkor uchun" deyilgan, lekin `ProvOC` service uchun ham ruxsat beradi) |
| `rejected` | usta rad etdi (yoki moderatsiya) |
| `canceled` | mijoz / usta / admin bekor qildi |
| `done` | bajarildi |

Vaqt ustunlari (`Order::saving`, `Order.php:250-258`): status `accepted/on_the_way/done/canceled` ga o'tganda `accepted_at/on_the_way_at/done_at/canceled_at` **faqat bo'sh bo'lsa** `now()` yoziladi (qayta tarqatishda eski `accepted_at` qoladi).

### O'tish jadvali

| Kim | Endpoint / joy | Dan -> Ga | Shart |
|---|---|---|---|
| Mijoz/mehmon | `SvcOC::store`, `GuestOC::store`, `TezkorOC::store` | -> `pending` | validatsiya (2-bo'lim) |
| Mijoz | `POST /user/orders/{id}/cancel` -> `UExtras::cancelOrder` | `pending/accepted/in_conversation` -> `canceled` | boshqa statusda 409 |
| Usta (tezkor) | `POST /tezkor/orders/{id}/accept` -> `TezkorOC::accept` | `pending` -> `accepted` (`provider_id`=usta) | `type=tezkor`, status `pending`, `canProviderAcceptOrder` (liniyada + obuna + kunlik limit) |
| Usta (tezkor) | `POST /tezkor/orders/{id}/reject` -> `TezkorOC::reject` | `pending` -> `rejected` -> darhol qayta `pending` (`provider_id=null`) | faqat `pending` va `provider_id=null`; ustalar topilmasa `rejected` da qoladi |
| Usta (tezkor) | `POST /tezkor/orders/{id}/status` -> `TezkorOC::updateStatus` | `accepted` -> `in_conversation`; `in_conversation` -> `done` yoki `canceled`; `on_the_way` ga **istalgan** statusdan (oldingi status tekshirilmaydi) | faqat `provider_id=usta`; `on_the_way` dan keyin shu endpoint orqali `done/canceled` mumkin emas |
| Usta (umumiy, service uchun asosiy) | `POST /provider/orders/{id}/status` -> `ProvOC::updateStatus` | `pending/accepted/in_conversation/on_the_way` -> `accepted/rejected/done/canceled/on_the_way/in_conversation` (istalgan) | faqat `provider_id=usta`; `done/canceled/rejected` dan chiqmaydi (400); o'tish qoidalari yo'q (`pending -> done` mumkin) |
| Tizim (Job) | `Jobs/CheckOrderStatusAndNotify` (faqat tezkor) | `accepted` (5+ daq) -> `pending`, `provider_id=null` (qayta tarqatish) | jadvali bu nusxada topilmadi — kodda aniqlanmadi |
| Admin | `WebOC::redistributeTezkorOrder` (veb) | tezkor `pending` -> `canceled` + yangi order | mobil API'da admin status endpoint'i yo'q |
| Admin (service) | — | — | kodda aniqlanmadi (service uchun admin status yo'li topilmadi) |

Service uchun `accept/reject` alohida endpoint yo'q — hammasi `ProvOC::updateStatus`. Service uchun avtomatik timeout/qayta tarqatish **yo'q**: usta javob bermasa `pending` abadiy qoladi. Tezkor uchun ham avtomatik `canceled/expired` yo'q.

---

## 2. Buyurtma yaratish

### 2.1 Login qilgan: `POST /user/services/{service_id}/order` (`auth:sanctum`) — `SvcOC::store`

| Maydon | Majburiy | Qoida |
|---|---|---|
| `name` | ha | string, max 255 |
| `phone` | ha | string; `PhoneHelper::normalize` (998 bilan yoki 9 xonali) |
| `address` | ha | string, max 255 |
| `notes` | yo'q | max 1000 |
| `region_id`, `district_id` | yo'q | `exists:regions,id`; berilmasa xizmat egasi (usta) region/tumani olinadi |
| `preferred_date` | yo'q | `Y-m-d`, `after_or_equal:today` |
| `time_slot` | yo'q | regex `^\d{2}:\d{2}-\d{2}:\d{2}$` (masalan `09:00-12:00`) |
| `lat`, `lng` | yo'q | numeric, -90..90 / -180..180 |
| `apartment`, `entrance`, `floor` | yo'q | string max 20 |

Xatolar: **404** `Xizmat topilmadi.`; **422** `Validatsiya xatoligi` (+`errors`) yoki noto'g'ri telefon; **500** umumiy xato. 429 faqat route throttle'dan (bu route uchun `throttle` ko'rsatilmagan — kodda aniqlanmadi, guruhdagi middleware'lar `StoreUserLanguage`). `SvcOC` xizmat `is_active` va usta `Bloklangan` ekanini **tekshirmaydi**.
Dublikat: shu foydalanuvchi + shu xizmat + `pending` + oxirgi 1 soat -> yangi yaratilmaydi, eski `id` bilan 200 `Avvalgi buyurtma topildi.`
Yaratilganda: `status=pending`, `provider_id=service.provider_id`, `type=service`, `order_date=now`. Ustaga: SMS (Eskiz), Pusher `provider.{id}` `new_order`, FCM `new_service_order`, Pusher `order_status_updated`. Mijozga bildirishnoma yaratilganda **yo'q**.
Javob 200: `data.order{id,status,type,service_id,provider_id,created_at}`.

### 2.2 Mehmon (SMS): `GuestOC`

1. `POST /public/services/{id}/order/send-code` (route throttle 5/min) — `GuestOC::sendCode`. Body: `phone` (majburiy). Javob: `data{expires_in:600, resend_in:60}`.
   - 404 xizmat yo'q/`is_active=false`/usta `Bloklangan`; 422 telefon xato; **403** akkaunt `status != Aktiv`; **422** raqam usta/admin akkauntiga tegishli; **429** `Kodni qayta yuborish uchun biroz kuting.` (60 soniya cooldown); **429** `Kunlik SMS limiti tugadi` (5 ta/24 soat, telefon bo'yicha); **502** SMS yuborilmadi.
2. `POST /public/services/{id}/order` (route throttle 10/min) — `GuestOC::store`. Maydonlar 2.1 dagi bilan bir xil + `code` (majburiy, max 10).
   - Kod 10 daqiqa amal qiladi. Noto'g'ri/muddati tugagan: **400**. 5 ta noto'g'ri urinish: **429** `Juda ko'p noto'g'ri urinish` (kod o'chadi). 422 validatsiya; 403/422 `blockedAccount`; 404; 500.
   - Telefon bo'yicha user topiladi, yo'q bo'lsa yaratiladi (`is_verified=true`). Dublikat (1 soat) -> eski buyurtma, `message: Avvalgi buyurtma topildi.`
   - Javob **201**: `data{order{id,order_number:"JB-{id}",status,type,service_id,provider_id,created_at}, user{...}, is_new_user, token}` — Sanctum `token` qaytadi.

---

## 3. Ustani tayinlash

- **service**: avtomatik, yaratilish paytida `provider_id = service.provider_id`. Taqsimlash yo'q. Usta rad etsa (`rejected`) — terminal, qayta taqsimlanmaydi (kodda boshqa ustaga o'tkazish yo'q). Mijozga `order_cancelled` (matn "Buyurtma rad etildi", `data.canceled_by='provider'`) xabari ketadi.
- **tezkor**: `OrderDistributionService::distributeWithGroupKey` bitta `pending` buyurtma yaratadi (`provider_id=null`), mos ustalarga SMS+FCM+Pusher yuboradi; **birinchi `accept` qilgan** usta oladi (lock/tranzaksiya yo'q — poyga ehtimoli). Usta tanlash: `User::eligibleForOrder` (liniyada, faol obuna shu kategoriyaga, kunlik cheklovlar).
- **Rad etilganda (tezkor)**: `reject` -> `rejected` -> `redistributeTezkorOrder` -> `pending`, `provider_id=null`, Pusher orqali qolgan ustalarga. Ustalar bo'lmasa `rejected` da qoladi. **Mijozga**: `rejected` bo'lgan lahzada `Order::updated` -> `order_cancelled` ("Buyurtma rad etildi") bildirishnoma ketadi, garchi buyurtma qayta faol bo'lsa ham.
- **Qabul qilinganda**: mijozga `master_assigned` (+usta ma'lumoti).
- Qabul qilgan usta 5 daqiqa ichida `in_conversation` ga o'tmasa Job qayta tarqatadi (job jadvali nusxada aniqlanmadi); mijozga "usta o'zgardi" xabari yuborilmaydi.

---

## 4. Narx: price_range, final_price, call_fee

- `price_range` (string): faqat tezkorda mijoz yuboradi (`TezkorOC::store`, ixtiyoriy, max 255). service buyurtmada yozilmaydi; ustaga ko'rsatishda `service.price` ishlatiladi (`UserOC`, `ProvOC`).
- `final_price` (decimal, nullable), `call_fee` (decimal, nullable): ustunlar mavjud (`database/migrations/2026_11_18_000001_mobile_backend_requests.php`), `Order::$fillable` da bor, `UserOC::index/show` javobida qaytadi (`final_price` null yoki float; `call_fee` null bo'lsa `0`).
- **Kodda ularni YOZADIGAN joy topilmadi** (na usta, na mijoz, na admin endpoint'i, na hisoblash). Ya'ni kim qachon belgilaydi va qachon to'lanadi — **kodda aniqlanmadi**. To'lov (call_fee yechish/to'lash) logikasi ham topilmadi.

---

## 5. Bekor qilish

- Mijoz: `POST /user/orders/{id}/cancel` (`throttle:20,1`) -> `UExtras::cancelOrder`. `CANCELABLE = pending, accepted, in_conversation`. `on_the_way/done/rejected/canceled` da **409** `{message, status}`. Boshqa birovning/yo'q buyurtma **404**.
- Body: `reason` (ixtiyoriy; kodda `nullable`, bo'sh bo'lsa `other`), `comment` (ixtiyoriy, max 500). `reason` kalitlari: `master_late`, `found_another`, `wrong_order`, `plans_changed`, `other`. Noto'g'ri kalit — 422. (OpenAPI docblock "majburiy" deydi, kod ixtiyoriy.)
- Yoziladi: `status=canceled`, `canceled_by='client'`, `cancel_reason`, `cancel_comment`, `canceled_at`. Boshqa ustalarga taklif (`OrderNotification pending/sent`) `failed` (`client_canceled`); biriktirilgan ustaga push `order_cancelled`. Tezkor `pending` bekor qilinganda Pusher `order_removed` yuborilmaydi.
- Usta bekor qilishi: tezkorda `in_conversation` dan `canceled` (`TezkorOC::updateStatus`); `ProvOC::updateStatus` orqali istalgan (terminalmasdan) holatdan `canceled/rejected`. Usta bekor qilganda `canceled_by`/`cancel_reason` **yozilmaydi** (null). Qayta taqsimlanmaydi. Mijozga `order_cancelled` ketadi; `data.canceled_by` = `canceled_by` yoki (rejected bo'lsa `provider`, aks holda `admin`) — ya'ni usta bekorini mijoz "admin" deb ko'rishi mumkin.
- Admin: mobil API'da yo'q; veb `redistributeTezkorOrder` eski buyurtmani `canceled` qiladi (yangisini yaratadi).
- Tezkorda `on_the_way` da mijoz ham, usta (`TezkorOC`) ham bekor qila olmaydi.

---

## 6. Yakunlash va baholash

- Yakunlaydi **usta**: `ProvOC::updateStatus` (`done`, `needs_media=true`) yoki `TezkorOC::updateStatus` (`in_conversation` -> `done`). Mijoz yakunlay olmaydi. Avtomatik yakunlash yo'q.
- Baholash: `POST /user/reviews` (`RevC::store`). Majburiy: `order_id` (mavjud), `rating` 1..5; ixtiyoriy: `comment` (max 500), `images[]` (<=5, jpg/jpeg/png/webp, <=5MB), `tags[]` (<=6; `fast, quality, polite, cheap, recommend, master`).
- Shartlar: buyurtma shu mijozniki (aks holda 400), status `done` (aks holda 400), bitta buyurtmaga bitta baho (takror: 422). Yaratilgach `orders.reviewed_at=now`, ustaga Pusher `new_review`.
- **Baholash oynasi (muddat)**: kodda cheklov **yo'q** — `done` bo'lsa istalgan vaqt.
- **Tahrirlash/o'chirish**: mijoz uchun endpoint yo'q (faqat `GET /user/reviews`, `POST /user/reviews`) — baho o'zgartirilmaydi.
- `GET /user/orders/{order_id}/can-review` -> `{can_review, has_reviewed, order_status}`. `UserOC` ro'yxatida `can_review` (`done` + baho yo'q + service/provider bor) va `has_review`.
- Usta baholarga javob: `POST /provider/reviews/{id}/reply` (`Provider/ReviewController`).

---

## 7. Bildirishnomalar (`UserNotification::forOrderChange`, mijozga)

`Order::updated` -> status o'zgarganda `user_notifications` qatori + push (`UserPushService`). `data` ichida doim `order_id`, `order_number="JB-{id}"`. `pending` uchun bildirishnoma **yaratilmaydi**.

| Yangi status | `kind` | Qo'shimcha `data` |
|---|---|---|
| `accepted` | `master_assigned` | `master{id, full_name, phone, rating (avg yoki null), specialty}` |
| `in_conversation` | `request_accepted` | — |
| `on_the_way` | `master_on_the_way` | `master{full_name}` |
| `done` | `order_completed` **va alohida** `rate_request` | `rating` (agar baho allaqachon bor) |
| `canceled` | `order_cancelled` | `canceled_by` (`client`/`provider`/`admin`), `cancel_reason` |
| `rejected` | `order_cancelled` (matn kaliti `order_rejected`) | `canceled_by` (`client` yoki `provider`), `cancel_reason` |

Push: `{kind, order_number}`. Ustaga (alohida): yangi buyurtma (SMS, FCM `new_service_order`, Pusher `new_order`), mijoz bekor qilsa `order_cancelled`, yangi baho (`new_review` Pusher).
Eslatma: `ProvOC::updateStatus` o'zining FCM'ini ham yuboradi (`order_status_update`) — bitta o'zgarishga ikki push bo'lishi mumkin. Mijoz o'zi bekor qilsa ham unga `order_cancelled` yoziladi.

---

## 8. Sana/vaqt: preferred_date va time_slot (hozirgi kod)

- Ustunlar: `orders.preferred_date`, `orders.time_slot` (`$fillable` da).
- Faqat **service buyurtmasida** (`SvcOC::store`, `GuestOC::store`) qabul qilinadi, ikkalasi ixtiyoriy: `preferred_date` = `Y-m-d`, bugundan oldin bo'lmasin; `time_slot` = `HH:MM-HH:MM` shaklidagi matn (faqat format regex'i; boshlanish < tugash, ish soatlari, usta bandligi **tekshirilmaydi**). Tezkor buyurtmada bu maydonlar yo'q.
- Saqlanadi va mijoz `GET /user/orders[/{id}]` javobida qaytadi (`preferred_date` string, `time_slot`). Ustalarga `ProvOC` javobida bu maydonlar qaytishi kodda ko'rinmadi (`grep` topmadi) — kodda aniqlanmadi.
- Slot bandligi, vaqt oynasi bo'yicha usta filtri, eslatmalar, kelishuvni o'zgartirish — **yo'q**.

### Hali belgilanmagan (egasidan kutilmoqda)

Egasi sana/vaqt uchun YANGI mantiq rejalashtirgan; u hali aniqlanmagan. Bu bo'limga hech narsa o'ylab topilmadi. Kutilayotgan qarorlar: sana/vaqt majburiymi, slotlar qanday beriladi, usta tasdiqlashi kerakmi, o'zgartirish/ko'chirish, tezkorga ham taalluqlimi.

---

## Ochiq savollar (koddan chiqqan)

1. `final_price` / `call_fee` ni kim va qachon yozadi, to'lov qanday — kodda yo'q.
2. Usta bekor/rad qilganda `canceled_by`/`cancel_reason` yozilmaydi; mijozga `canceled_by` noto'g'ri ("admin") ko'rinishi mumkin.
3. `CheckOrderStatusAndNotify` job'i qayerdan ishga tushishi bu nusxada ko'rinmaydi.
4. Tezkor `reject` mijozga "rad etildi" xabarini yuboradi, garchi buyurtma qayta tarqatilsa ham.

---

## 5-bosqich o'zgarishlari (2026-11-20)

Quyidagi o'zgarishlar jonli serverda. Batafsil: `BACKEND_DONE_5.md`.
- `POST /provider/orders/{id}/status`: faqat ketma-ket o'tishlar (`pending → accepted|rejected|canceled`, `accepted → in_conversation|on_the_way|canceled`, `in_conversation → on_the_way|done|canceled`, `on_the_way → done|canceled`), aks holda `409`; `status=done` bilan `final_price` va `call_fee`; bekor/rad etishda `canceled_by=provider` va `cancel_reason`; ikkinchi (takroriy) FCM olib tashlandi.
- Usta javob bermagan `service` buyurtma 120 daqiqadan keyin avtomatik `canceled` (`canceled_by=admin`, `cancel_reason=no_response`), mijozga bildirishnoma ketadi (`orders:expire-pending`, har 10 daqiqada, faqat oxirgi 72 soat).
- 8-bo'lim (`preferred_date`, `time_slot`): yangi mantiq hali berilmagan, o'zgarmagan.
