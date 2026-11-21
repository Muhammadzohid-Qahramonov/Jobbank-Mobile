# QUICK_ORDER_FLOW — tezkor buyurtma (type = `tezkor`), kodda REAL holat

Sana: 2026-11-20. Manba: `routes/api-mobile.php`, `app/Http/Controllers/Api/Mobile/Tezkor/OrderController.php` (`TezkorOC`), `app/Services/OrderDistributionService.php`, `app/Jobs/CheckOrderStatusAndNotify.php`. Prefiks `/api/mobile/v1`. Umumiy oqim: `ORDER_FLOW.md`.

## Muhim topilma

Tezkor buyurtmada **SMS kod bosqichi YO'Q**. "telefon -> SMS kod -> so'rov" oqimi faqat service mehmon buyurtmasida bor (`/public/services/{id}/order/send-code`). Tezkor uchun send-code/verify endpoint'i yo'q; kerak bo'lsa bu yangi ish (kodda aniqlanmadi — egasi qarori).

## 1. Qadamlar va endpoint

1. `POST /tezkor/orders` — **ochiq** (auth ham, throttle ham yo'q) -> `TezkorOC::store`.

| Maydon | Majburiy | Qoida |
|---|---|---|
| `phone` | ha | string, `PhoneHelper::normalize` (noto'g'ri bo'lsa 422) |
| `category_id` | ha | `exists:categories,id` |
| `sub_category_id` | ha | `exists:categories,id` |
| `region_id` | ha | `exists:regions,id` |
| `notes` | ha | string, max 1000 |
| `district_id` | yo'q | `exists:regions,id` |
| `address` | yo'q | max 500 |
| `price_range` | yo'q | string, max 255 |

Javob 200: `{success:true, message:"Tezkor buyurtma muvaffaqiyatli yuborildi!", data:{order_id, group_key}}`. Xatolar: **422** `Validatsiya xatoligi` (+`errors`) yoki telefon xato; **500** `Server xatosi`. Token **qaytmaydi**.

Telefon bo'yicha user: login (Bearer) bo'lsa o'sha user; bo'lmasa shu telefondagi user topiladi; yo'q bo'lsa `full_name="Tezkor mijoz"`, `role=user`, `status=Aktiv` bilan yaratiladi (akkaunt bloklangan/usta raqami ekani **tekshirilmaydi**). `additional_phone` xom (`phone`, normalizatsiyasiz) saqlanadi. Dublikat himoyasi yo'q.

Yaratilgan buyurtma: `status=pending`, `provider_id=null`, `type=tezkor`, `service_id=null`, `group_key=UUID`.

## 2. Login qilgan foydalanuvchiga SMS kerakmi

Yo'q — hech kimga SMS so'ralmaydi. Login bo'lsa Bearer token bilan chaqiriladi (`auth('sanctum')->id()`), `phone` baribir majburiy. Login bo'lmasa ham tasdiqsiz yaratiladi.

## 3. Oddiy (service) buyurtmadan farqi

| | service | tezkor |
|---|---|---|
| Xizmat/usta tanlaydi | mijoz (xizmat orqali, usta oldindan) | **hech kim**: mijoz faqat kategoriya/subkategoriya + hudud + izoh beradi |
| Usta | `provider_id = service.provider_id` darhol | `null`; mos ustalarga ketadi, **birinchi qabul qilgan** oladi (`TezkorOC::accept`) |
| Mijoz maydonlari | name, phone, address majburiy | phone, kategoriya, subkategoriya, region, notes majburiy; name/address yo'q |
| Narx | xizmat narxi | `price_range` (matn, ixtiyoriy) |
| Sana/vaqt | `preferred_date`, `time_slot` | yo'q |
| SMS tasdiq | mehmon uchun bor | yo'q |
| Tezlik | usta javobini kutadi (timeout yo'q) | eligible ustalarga SMS + FCM + Pusher darhol; usta `accept` bilan oladi |
| Qayta tarqatish | yo'q | bor (rad, 5 daq `accepted`da qotib qolsa Job) |

Eligible ustalar: `User::eligibleForOrder` (liniyada, shu kategoriyaga faol obuna, kunlik cheklovlar). "Qanchada topiladi" kafolati kodda yo'q; timeout/`expired` yo'q.

## 4. Statuslar va "mening buyurtmalarim"

Statuslar: `pending`, `accepted`, `in_conversation`, `on_the_way`, `rejected`, `canceled`, `done` (ma'nolari `ORDER_FLOW.md` 1-bo'lim). Tezkor oqimi: `pending -> accepted -> in_conversation -> done/canceled` (+`on_the_way`).

`GET /user/orders?status=&per_page=&page=` (`UserOC::index`) va `GET /user/orders/{id}`: shu `user_id` ning barcha buyurtmalari. Belgi: **`type`** maydoni — `"tezkor"` (service: `"service"`; bo'sh bo'lsa `service`). Tezkorda `service=null`, `provider=null` (qabul qilinguncha), `price_range`, `category` bor. Qo'shimcha: `status_history` (faqat pending/accepted/on_the_way/done/canceled), `can_review`, `has_review`, `accepted_at/on_the_way_at/done_at/canceled_at`, `canceled_by/cancel_reason/cancel_comment`.
Usta telefoni: `pending/rejected/canceled` va `accepted_at` bo'sh bo'lsa maskalangan.
Telefon bo'yicha yaratilgan "Tezkor mijoz" buyurtmalarini ko'rish uchun shu telefon bilan login (ro'yxatdan o'tish) kerak — buyurtma `user_id` ga bog'langan. Mehmon (login'siz) holatda ro'yxat endpoint'i yo'q (`/user/orders` `auth:sanctum`).
Mijoz bekor qilishi: `pending/accepted/in_conversation` (`UExtras::cancelOrder`).

## 5. Region / district

- `region_id`: `exists:regions,id` — **jadvaldagi istalgan qator** qabul qilinadi (viloyat, tuman, hatto davlat qatori); turi (`type`) tekshirilmaydi, "faqat viloyat" cheklovi yo'q. `district_id` ham shunday (ota-bola bog'liqligi tekshirilmaydi).
- Serverdan ro'yxat (hammasi ochiq, `/public/regions/...` — `Public/RegionController`):
  - `GET /public/regions/countries`
  - `GET /public/regions/regions?country_id=` (viloyatlar)
  - `GET /public/regions/districts?region_id=` (`region_id` majburiy, yo'q bo'lsa 422)
  - `GET /public/regions/by-parent?parent_id=&type=`
  Javob: `data[]{id,name_uz,name_ru,name_en,type,parent_id}`; faqat `active`.
- Saqlanishi: `region_id`, `district_id` + eski matnli `region` (nomi `name_uz`).
- Ustalarni hudud bo'yicha filtrlash: `eligibleForOrder`/taqsimotda `region_id` ishlatilishi bu auditda aniq ko'rilmadi — kodda aniqlanmadi.

## 6. Operator qo'ng'iroqlari va mijozga bildirishnomalar

- Operator **qo'ng'irog'i** kodda yo'q. Faqat Telegram: yangi tezkor buyurtmada monitoring xabari, `pending` + `provider_id=null` 5..60 daqiqa bo'lsa Job operator/adminga Telegram ogohlantirish (`notifyOperatorForPendingOrder`). Mijozga qo'ng'iroq/SMS yuborilmaydi.
- Mijozga yaratilganda hech narsa yuborilmaydi (SMS ham, push ham). Keyin status o'zgarganda `UserNotification` + push: `master_assigned` (accepted), `request_accepted` (in_conversation), `master_on_the_way`, `order_completed` + `rate_request` (done), `order_cancelled` (canceled/rejected). `pending` ga qaytish (qayta tarqatish) xabar bermaydi. Batafsil: `ORDER_FLOW.md` 7-bo'lim. Bildirishnoma faqat `user_id` ga bog'liq (push token bo'lsa).
- Job jadvali (qachon ishga tushishi) bu nusxada topilmadi — kodda aniqlanmadi.

## 7. Cheklovlar

- Mijoz tomonidan (telefon bo'yicha kunlik limit, throttle, dublikat): **yo'q** — `POST /tezkor/orders` ochiq, throttle middleware'i yo'q (kodda aniqlanmadi, ammo `routes/api-mobile.php:94-97` da yo'q). Spam/SMS xarajati xavfi (har buyurtma ustalarga SMS).
- SMS qayta yuborish vaqti: tezkorda SMS yo'q. Taqqoslash uchun service mehmon oqimida: cooldown 60 soniya, kod 10 daqiqa, 5 SMS/24 soat/telefon, 5 noto'g'ri urinish, send-code 5/min, order 10/min (`GuestOC`).
- Usta tomonida kunlik cheklov: 1 ta `accepted`, 2 ta `rejected` (`TezkorOC::canProviderAcceptOrder`); push-taqsimotda (`User::eligibleForOrder`) bugun `in_conversation/on_the_way/done` bor usta chiqarib tashlanadi.

## Ochiq savollar

1. Tezkorga SMS tasdiq qo'shilsinmi (hozir yo'q — spam xavfi).
2. Mehmon "Tezkor mijoz" o'z buyurtmasini qanday ko'radi (login talab qilinadi; token qaytmaydi).
3. `region_id` faqat viloyat/tuman turlari bilan cheklansinmi; hudud bo'yicha usta filtri.

---

## 5-bosqich o'zgarishlari (2026-11-20)

Quyidagi o'zgarishlar jonli serverda. Batafsil: `BACKEND_DONE_5.md`.
- `POST /tezkor/orders`: IP bo'yicha 5/daqiqa (`429`), telefon bo'yicha sutkada 5 ta (`429`), 10 daqiqa ichida dublikat bo'lsa avvalgi ariza qaytadi (`data.duplicate=true`), login qilmagan mehmon uchun bloklangan akkaunt `403` va usta/admin raqami `422`.
- `reject`: boshqa mos ustalar bo'lsa ariza qayta tarqatiladi va status `pending` qoladi (mijozga "rad etildi" ketmaydi); hech kim topilmasa `rejected` (`canceled_by=provider`, `cancel_reason=no_providers`).
- `accept`: buyurtma tranzaksiya ichida `lockForUpdate` bilan qulflanadi (ikki usta bir vaqtda qabul qila olmaydi).
