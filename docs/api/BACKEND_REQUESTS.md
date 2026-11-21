# Backend uchun kerakli ishlar (mobil ilova — mijoz)

Swagger (`/swagger/api-docs.json`, 97 endpoint) 2026-11-18 holatiga ko'ra
tekshirildi. Quyida ilovaning **har bir bo'limi** bo'yicha: ekranda nima bor va
uni serverga ulash uchun backenddan nima kerak.

- Barcha yangi endpointlar `/api/mobile/v1` ostida.
- Javob formati odatdagidek: `{success, message, data}`, ro'yxatlarda `pagination`.
- Matnlar `Accept-Language` (uz / ru / en) bo'yicha qaytsin.
- 🔒 — Sanctum Bearer token kerak.
- **Hozir:** — ilovadagi vaqtinchalik yechim.

> **Holat (2026-11-19):** ro'yxatdagi 24 ta ishdan 22 tasi backendda bajarildi
> va ilovaga ulandi. Qolganlar:
> - **17 — "Xabar bering":** obuna saqlanadi, lekin usta bo'shaganda push
>   yuborish triggeri hali ulanmagan.
> - **13 — `app-config`:** faqat `support_phone` to'ldirilgan; `store_url`,
>   `support_email`, `telegram` — `null`.
> - Mehmon buyurtmasi va mehmon uchun AI yordamchi — mahsulot qarori kutilmoqda.
>
> Ilova tomonida: push uchun Firebase (FCM) va chat uchun Pusher hali ulanmagan.

## Qisqa ro'yxat (muhimlik bo'yicha)

| # | Ish | Bo'lim | Navbat |
|---|---|---|---|
| 1 | Mijoz bildirishnomalari + push | Bildirishnomalar | 1 |
| 2 | Buyurtmani bekor qilish | Buyurtmalarim | 1 |
| 3 | Usta telefonini to'liq berish (buyurtma qabul qilingach) | Buyurtmalarim | 1 |
| 4 | Hisobni parolsiz o'chirish | Profil | 1 |
| 5 | Hududlar jadvalini to'ldirish | Tezkor ariza | 1 |
| 6 | Mutaxassis profili endpointi | Mutaxassis profili | 1 |
| 7 | Mijoz ↔ usta chati | Chat | 2 |
| 8 | Manzillar ro'yxati (CRUD) | Manzillar | 2 |
| 9 | Buyurtmada sana va vaqt maydonlari | Buyurtma berish | 2 |
| 10 | Buyurtma holatlari tarixi, narx, chaqiruv haqi | Buyurtmalarim | 2 |
| 11 | Baholashda rasm va "Nima yoqdi" teglari | Baholash | 2 |
| 12 | Profil maydonlari: email, tug'ilgan sana, jins | Profil | 2 |
| 13 | Ilova sozlamalari: minimal versiya, kontaktlar | Splash, Bog'lanish | 2 |
| 14 | "Bog'lanish" formasi | Bog'lanish | 2 |
| 15 | Xizmatlar: saralash, reyting filtri, soni | Xizmatlar, Filtr | 3 |
| 16 | Xizmat: rasmlar galereyasi, buyurtmalar soni, mavjudlik | Xizmat tafsiloti | 3 |
| 17 | "Usta bo'shasa xabar bering" obunasi | Xizmat tafsiloti | 3 |
| 18 | Sharhlar sahifalab | Xizmat, Mutaxassis | 3 |
| 19 | Mutaxassislar qidiruvi | Qidiruv | 3 |
| 20 | Ommabop qidiruvlar | Qidiruv | 3 |
| 21 | Platforma statistikasi | Biz haqimizda | 3 |
| 22 | Push sozlamasi (yoqish / o'chirish) | Sozlamalar | 3 |
| 23 | Chiqishda tokenni serverda bekor qilish (`/auth/logout`) | Profil | 2 |
| 24 | Buyurtmada manzil koordinatasi va xonadon ma'lumotlari | Buyurtma berish | 2 |

---

## 1. Splash (ilova ochilishi)
**Ekranda:** "Yangilanish kerak" oynasi bor, lekin versiya tekshirilmaydi.

**Kerak:** `GET /public/app-config` →
`{android: {min_version, latest_version, store_url}, ios: {...}, force_update,
support_phone, support_email, telegram, address, terms_url, privacy_url}`.

**Hozir:** yangilanish hech qachon talab qilinmaydi; kontaktlar va havolalar
ilovaga yozib qo'yilgan.

## 2. Bosh sahifa
- **Shahar tanlash.** Hozir faqat Toshkent ("Hozircha faqat Toshkentda ishlaymiz").
  Boshqa shaharlar qo'shilsa — `GET /public/regions/regions` to'ldirilgan bo'lishi kerak (5-band).
- **Ommabop xizmatlar.** `GET /public/services` da tartiblash parametri yo'q —
  `sort=popular` (buyurtmalar soni bo'yicha) kerak (15-band).
- **🔔 soni.** Bildirishnomalardagi `unread_count` dan (1-band).

## 3. Qidiruv
- **Ommabop so'rovlar** (chiplar): `GET /public/search/popular` → `["Santexnik", ...]`.
  **Hozir:** ilovaga yozib qo'yilgan ro'yxat.
- **"Xodimlar" tabi:** `GET /public/providers?keywords=&category_id=&page=` →
  `[{id, full_name, avatar, profession, is_verified, average_rating,
  reviews_count, services_count, district}]`.
  **Hozir:** xizmatlar qidiruvi natijasidagi ustalar yig'iladi (50 ta xizmat ichidan).

## 4. Xizmatlar ro'yxati va filtr (`GET /public/services`)
- `sort=popular|price_asc|price_desc|rating|newest`. **Hozir:** faqat yuklangan sahifa saralanadi.
- `min_rating=4.5`. **Hozir:** sahifa ichida filtrlanadi, `total` noto'g'ri chiqadi.
- Har bir yo'nalishga (`children`) `services_count` — filtrdagi "14 ta" sonlari
  uchun (`GET /public/categories` da). **Hozir:** sonlar ko'rsatilmaydi.
- Xizmatda `is_available` (hozir bo'sh usta bormi) — "2 tasida hozircha usta yo'q"
  belgisi uchun. **Hozir:** usta biriktirilgan bo'lsa "bor" deb hisoblanadi.

## 5. Xizmat tafsiloti (`GET /public/services/{id}`)
- **Rasmlar galereyasi:** `images[]`. Hozir faqat bitta `image`.
- **Buyurtmalar soni:** `orders_count` ("120 marta buyurtma qilingan").
- **Usta tajribasi:** provider'da `experience_years` va `registered_at`.
- **"Xabar bering"** (usta yo'q bo'lsa): `POST /user/services/{id}/notify` 🔒,
  usta bo'shaganda push. **Hozir:** faqat "So'rovingiz qabul qilindi" xabari chiqadi.
- **Sharhlar sahifalab:** `GET /public/services/{id}/reviews?page=&rating=`.
  **Hozir:** tafsilotdagi bir nechta sharh.

## 6. Mutaxassis profili
**Kerak:** `GET /public/providers/{id}` →
`{provider {id, full_name, avatar, profession, is_verified, district,
experience_years, registered_at, bio}, statistics {orders_count,
average_rating, reviews_count, rating_breakdown {5,4,3,2,1}}, specialties[],
portfolio[] (rasmlar)}`. Qo'shimcha:
`GET /public/providers/{id}/services?page=` va `GET /public/providers/{id}/reviews?page=`.

**Hozir:** mutaxassisning ilovada oldin ko'rilgan biror xizmati orqali
`GET /public/services/{id}` dan olinadi. Ilova shu ustaning xizmatini oldin
ko'rmagan bo'lsa, profil ochilmaydi. Xizmatlari ro'yxati to'liq emas, portfolio yo'q.

## 7. Buyurtma berish (`POST /user/services/{id}/order`) 🔒
- `preferred_date` (YYYY-MM-DD) va `time_slot` ("09:00-12:00") alohida maydon.
  **Hozir:** `notes` matniga yoziladi.
- Manzil koordinatasi: `lat`, `lng`, `apartment`, `entrance`, `floor`.
  **Hozir:** faqat `address` matni.
- Mehmon (ro'yxatdan o'tmagan) buyurtma bera olishi kerakmi? Kerak bo'lsa —
  telefon + SMS kod bilan. **Hozir:** "Hisobingizga kiring" deyiladi.

## 8. Tezkor ariza (`POST /tezkor/orders`)
- **Hududlar jadvali bo'sh** (`GET /public/regions/regions` → `[]`), `region_id`
  esa majburiy — ariza 422 bilan qaytadi. Toshkent shahri va 12 tumanini
  (`name_uz`, `name_ru`, `name_en`) qo'shish kerak.
- Kirgan foydalanuvchining tezkor arizasi uning "Buyurtmalarim" ro'yxatida
  (`GET /user/orders`) ham chiqishi kerak — swagger'da bu aniq yozilmagan,
  tekshirib qo'yish kerak.

## 9. Buyurtmalarim (`GET /user/orders`, `GET /user/orders/{id}`) 🔒
- **Bekor qilish:** `POST /user/orders/{id}/cancel {reason, comment}`.
  `reason`: `master_late | found_another | wrong_order | plans_changed | other`.
  Faqat `pending`, `accepted`, `in_conversation` holatlarida.
  **Hozir:** "Bekor qilish" tugmasi yashirilgan.
- **Usta telefoni:** hozir `provider.phone` yashirilgan holda keladi
  (`90 *** ** 12`), shuning uchun "Qo'ng'iroq qilish" ishlamaydi. Buyurtma
  qabul qilingach (`accepted` va keyingi holatlar) to'liq raqam berilsin.
- **Usta ma'lumoti:** `provider.average_rating`, `provider.profession`, `provider.is_verified`.
- **Holatlar tarixi:** `status_history [{status, at}]` (yoki `accepted_at`,
  `on_the_way_at`, `done_at`, `canceled_at`) — tafsilotdagi bosqichlar vaqti uchun.
- **Narx:** `final_price`, `call_fee` (chaqiruv haqi). **Hozir:** xizmat narxi
  "taxminiy" deb ko'rsatiladi, chaqiruv haqi 0.
- **Kim bekor qildi va sababi:** `canceled_by (client|provider|admin)`,
  `cancel_reason`, `cancel_comment`.

## 10. Baholash (`POST /user/reviews`) 🔒
- **Rasmlar:** multipart `images[]` (≤ 5 ta, har biri ≤ 5 MB). **Hozir:** yuborilmaydi.
- **"Nima yoqdi" teglari:** `tags[]` — `fast | quality | polite | cheap |
  recommend | master`. **Hozir:** yuborilmaydi.

## 11. Chat (mijoz ↔ usta, buyurtma bo'yicha) 🔒
- `GET /user/chats` — buyurtmalar bo'yicha suhbatlar (oxirgi xabar, o'qilmaganlar soni).
- `GET /user/orders/{id}/messages?page=`
- `POST /user/orders/{id}/messages` — `text`, yoki multipart `files[]` (rasm / video).
- `POST /user/orders/{id}/messages/read`
- Real vaqt: Pusher kanali (`/websocket/config`, `/websocket/auth` bor) —
  `private-order.{id}` da `message.sent`.

**Hozir:** chat to'liq statik. Mavjud `/api/chats` — foydalanuvchi ↔ admin
chati va "mobil uchun emas" deb belgilangan.

## 12. Bildirishnomalar 🔒
Hozir faqat usta uchun bor (`/provider/notifications`), mijoz 403 oladi.

| Endpoint | Izoh |
|---|---|
| `GET /user/notifications?page=&per_page=&read=all\|true\|false` | Yangidan eskiga; `unread_count` — barcha o'qilmaganlar soni |
| `POST /user/notifications/{id}/read` | Bittasini o'qilgan qilish (idempotent) |
| `POST /user/notifications/mark-all-read` | Hammasini; `marked_count` |

Element: `{id, kind, order_id, title, body, is_read, created_at, data}`.
`kind`: `request_accepted`, `master_assigned`, `master_on_the_way`,
`order_completed`, `rate_request`, `order_cancelled`, `promo`, `system`.
`master_assigned` da `data.master {id, full_name, phone, rating, specialty}`.

**Push (FCM):** buyurtma holati o'zgarganda yuborilsin; `POST /auth/device-token`
bor. Push `data`: `{"kind": "...", "order_number": "JB-123"}` — bosilganda
ilova kerakli sahifani ochadi.

**Hozir:** bildirishnomalar `GET /user/orders` dagi holatlardan tuziladi,
o'qilganlik telefonda saqlanadi; push yo'q (ilovada Firebase ham ulanmagan).

## 13. Manzillar 🔒
| Endpoint | Izoh |
|---|---|
| `GET /user/addresses` | `[{id, title, address, lat, lng, apartment, entrance, floor, comment, is_default}]` |
| `POST /user/addresses` | Yangi |
| `PUT /user/addresses/{id}` | Tahrir |
| `DELETE /user/addresses/{id}` | O'chirish |
| `POST /user/addresses/{id}/default` | Asosiy qilish |

**Hozir:** ro'yxat telefonda. Faqat asosiy manzil `PUT /user/profile {address,
lat, lng, place_address}` orqali serverga yoziladi, boshqa telefonda boshqa
manzillar ko'rinmaydi.

## 14. Profil 🔒
- **Tahrirlash:** `PUT /user/profile` — `email`, `birth_date` (YYYY-MM-DD),
  `gender` (`male|female`) ham qabul qilinsin va `GET /user/profile` da qaytsin.
  **Hozir:** bu maydonlar telefonda saqlanadi.
- **Hisobni o'chirish:** `DELETE /user/security/account` hozir `password` ni
  majburiy so'raydi (bo'lmasa 500). Mijozlar SMS orqali **parolsiz** ro'yxatdan
  o'tadi — `password` ixtiyoriy bo'lsin (yoki SMS kod bilan tasdiqlash:
  `POST /user/security/account/send-code` + `DELETE ... {code}`). Xatoda 500
  emas, 422 qaytsin. **Hozir:** so'rov tanasiz yuboriladi.
- **Chiqish:** `POST /auth/logout` — joriy tokenni bekor qilish. **Hozir:**
  token faqat telefondan o'chiriladi, serverda amal qilishda davom etadi.

## 15. Sozlamalar 🔒
- **Push bildirishnomalar** tugmasi: `PUT /user/settings {push_enabled}`
  (yoki `GET /user/settings`). **Hozir:** faqat telefonda saqlanadi.

## 16. Biz haqimizda
- **Statistika** ("1 200+ mutaxassis", "15 000+ buyurtma", "4.8 reyting"):
  `GET /public/stats` → `{providers_count, orders_count, average_rating}`.
  **Hozir:** raqamlar ilovaga yozib qo'yilgan.

## 17. Bog'lanish
- **Forma:** `POST /public/contact {name, phone, message}` (token ixtiyoriy;
  kirgan bo'lsa `user_id` bilan). **Hozir:** yuborilmaydi, faqat "Yuborildi" chiqadi.
- **Kontaktlar** (telefon, email, manzil, Telegram): `GET /public/app-config` dan (1-bo'lim).

## 18. AI yordamchi (`POST /user/assistant`) 🔒
- Mehmon uchun ochiq variant kerakmi? Kerak bo'lsa — tokensiz `stage=issue`.
  **Hozir:** mehmonga ilovaning oddiy kalit-so'z javobi chiqadi.

---

## Ilovada ulangan (backend ishi shart emas)
Kirish / ro'yxatdan o'tish (SMS), profil (ism, rasm), kategoriyalar, xizmatlar
va qidiruv, sevimlilar, buyurtma berish, tezkor ariza, buyurtmalar ro'yxati
va tafsiloti, baholash (yulduz + izoh), AI yordamchi (kirgan foydalanuvchi).
