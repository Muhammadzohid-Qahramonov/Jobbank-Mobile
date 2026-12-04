# Jobbank.uz Mobile API (v2.0.0) — qisqa ma'lumotnoma

Manba: https://jobbank.uz/swagger/api-docs.json (OpenAPI 3.0.3, 120 endpoint; 2026-11-19 holati).
Base URL: `https://jobbank.uz` · Prefiks: `/api/mobile/v1` (`ApiConst.mobileApi`).

## Umumiy qoidalar
- Auth: Laravel Sanctum **Bearer token** — `Authorization: Bearer <token>`,
  `Accept: application/json`. Token muddatsiz; 401 → token yaroqsiz.
- Javob: `{success, message, data}`; xato: `{success:false, message, errors}`;
  ro'yxatlarda `pagination {current_page,last_page,per_page,total,from,to}`.
- Rollar: `0` mijoz, `1` usta (provider), `2` admin. Mobil ilova — mijoz (`0`).
- Telefon istalgan ko'rinishda qabul qilinadi; ilova `998XXXXXXXXX` yuboradi.
  Javoblarda telefon 9 xonali (`901234567`).
- SMS kod: **4 xona**, 10 daqiqa amal qiladi, 24 soatda bitta raqamga ≤ 10 SMS (429).

## Kirish (ilovada ulangan)
| Qadam | Endpoint | Tana | Javob |
|---|---|---|---|
| Kirish kodi | `POST /auth/send-otp` | `{phone}` | 404 — raqam ro'yxatdan o'tmagan, 403 — bloklangan |
| Kirish | `POST /auth/login-otp` | `{phone, code}` | `data {user, token}` |
| Ro'yxat kodi | `POST /auth/send-code` | `{phone}` | 422 — raqam band (`existing_role`) |
| Ro'yxatdan o'tish | `POST /auth/register` | `{phone, code, full_name, role:"0"}` | `data {user, token}` |
| Joriy foydalanuvchi | `GET /user/profile` 🔒 | — | `data.user` (avatar, status, my_address, statistics) |
| Token yangilash | `POST /auth/refresh-token` 🔒 | — | barcha eski tokenlar o'chadi |
| Parol bilan kirish | `POST /auth/login` | `{phone, password}` | ilovada ishlatilmaydi |

Chiqish: `POST /auth/logout` (token serverda bekor qilinadi), so'ng lokal
(FCM ulansa `DELETE /auth/device-token {token}` ham chaqiriladi).

`register` parolsiz (swagger 2026-11-18 da yangilangan). Parolni tiklash
(forgot password) mobil ilovada yo'q — kirish faqat SMS kod bilan.

## Profil va hisob (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Profilni saqlash (6.8) | `PUT /user/profile {full_name, email, birth_date, gender}` 🔒 | Faqat to'ldirilgan maydonlar yuboriladi (server bo'shini qabul qilmaydi) |
| Rasm yuklash (6.9) | `POST /user/profile/avatar` (multipart `avatar`) 🔒 | ≤ 2 MB; ilova 1080 px / 85% ga kichraytiradi |
| Rasmni o'chirish (6.9) | `DELETE /user/profile/avatar` 🔒 | |
| Hisobni o'chirish (6.11) | `POST /user/security/account/send-code` → `DELETE /user/security/account {code}` 🔒 | SMS kod bilan; server bloklaydi, tokenlar bekor qilinadi |

## Buyurtmalar va sevimlilar (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Buyurtmalar (5.1, 5.2, 5.10) | `GET /user/orders?status=all&per_page=50&page=` 🔒 | Barcha sahifalar yuklanadi (≤ 10). Mehmonda — bo'sh |
| Buyurtma tafsiloti (5.3) | `GET /user/orders/{id}` 🔒 | Sahifa ochilganda; baho va to'liq manzil |
| Baholash (5.5) | `POST /user/reviews {order_id, rating, comment}` 🔒 | Rasm yoki teg bo'lsa multipart: `images[]` (≤ 5), `tags[]` |
| Bekor qilish (5.12) | `POST /user/orders/{id}/cancel {reason, comment}` 🔒 | `pending` / `accepted` / `in_conversation` da; boshqa holatda 409 |
| Sevimlilar (6.6) | `GET /user/favorites` 🔒 | Lokal nusxa — to'liq xizmat ma'lumoti uchun kesh |
| ♡ qo'shish / olib tashlash | `POST /user/favorites/toggle {service_id}` 🔒 | Mehmonda — "Hisobingizga kiring" oynasi |

Holatlar: `pending` → Qabul qilindi · `accepted`, `in_conversation` → Mutaxassis
biriktirildi · `on_the_way` → Ish boshlandi · `done` → Bajarildi · `rejected`
(usta rad etdi), `canceled` → Bekor qilingan. Buyurtma raqami: `JB-{id}`.

Tafsilotda: usta telefoni `pending` da yashirin (`90 *** ** 12` — ilova
qo'ng'iroq tugmasini ko'rsatmaydi), qabul qilingach to'liq; `final_price`,
`call_fee`, `status_history`, `canceled_by`, `cancel_reason`, `cancel_comment`.

Barcha mobil API so'rovlariga `Accept-Language: uz|ru|en` qo'shiladi.

♡ optimistik: bosilganda holat darhol o'zgaradi, server xato bersa qaytadi va
xato ko'rsatiladi. Server faqat "toggle" qiladi — holat mos kelmasa ilova
ikkinchi marta chaqiradi.

## Katalog (ilovada ulangan, token shart emas)
| Ekran | Endpoint | Izoh |
|---|---|---|
| Kategoriyalar, filtr | `GET /public/categories` | `children` — yo'nalishlar |
| Xizmatlar, qidiruv, kategoriya | `GET /public/services` | `keywords, category_id (3,4), sub_category_id, min_price, max_price, min_rating, sort, page, per_page=20` |
| Ommabop / TOP xizmatlar | `GET /public/services?sort=popular&per_page=6` | Bajarilgan buyurtmalar bo'yicha |
| Xizmat tafsiloti | `GET /public/services/{id}`, `/reviews` | Galereya, mavjudlik, usta statistikasi, sharhlar |
| Bannerlar | `GET /public/stories` | Bo'sh bo'lsa — ilovaning o'z bannerlari |
| Mutaxassis profili (2.4, 2.5) | `GET /public/providers/{id}`, `/services`, `/reviews` | 2 daqiqa keshlanadi |
| Qidiruv — Xodimlar (1.4b) | `GET /public/providers?keywords=` | |
| Ommabop so'rovlar | `GET /public/search/popular` | Sessiyada bir marta |

## Buyurtma berish (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Xizmatga buyurtma (3.1) | `POST /user/services/{id}/order {name, phone, address, notes, preferred_date, time_slot, lat, lng, apartment, entrance, floor}` 🔒 | Raqam — `data.order.id`. Mehmonga — "Buyurtma berish uchun hisobingizga kiring" |
| Tezkor ariza (4.1) | `POST /tezkor/orders {phone, category_id, sub_category_id, region_id, district_id, address, notes, price_range}` | Ochiq, SMS bosqichi yo'q — ilova darhol 4.3 ni ochadi |
| Hududlar | `GET /public/regions/regions` (Toshkent = 2), `/by-parent?parent_id=2` | Tuman slug'i → ID (`RegionResolver`) |

## Manzillar (ilovada ulangan)
Kirgan foydalanuvchida `/user/addresses` (CRUD + `/default`); ro'yxat
qurilmada ham saqlanadi. Mehmonda — faqat qurilmada; kirgach server ro'yxati
bo'sh bo'lsa qurilmadagilar bir marta yuklanadi.

## AI yordamchi (ilovada ulangan)
`POST /user/assistant` 🔒: `stage=phone` (bir marta), so'ng `stage=issue` —
`analysis.category_id` bo'yicha mos xizmatlar taklif qilinadi. `confirm`
(buyurtma yaratish) chaqirilmaydi. Mehmon / xato / 10 belgidan qisqa matn —
lokal javob.

## 2026-11-19 da qo'shilgan va ilovaga ulangan
| Bo'lim | Endpoint | Ilovada |
|---|---|---|
| Splash | `GET /public/app-config` | Minimal versiya → majburiy yangilanish; kontaktlar, shartlar/maxfiylik havolalari, do'kon havolasi (`AppConfig`) |
| Biz haqimizda | `GET /public/stats` | Mutaxassislar, buyurtmalar soni, o'rtacha reyting (`PublicStats`) |
| Qidiruv | `GET /public/search/popular`, `GET /public/providers?keywords=` | Ommabop so'rovlar chiplari; "Xodimlar" tabi |
| Xizmatlar, filtr | `GET /public/services` (`sort`, `min_rating`, `is_available`, `orders_count`), `GET /public/categories` (`services_count`) | Saralash va reyting serverda; filtrda yo'nalishlar soni; "usta yo'q" belgisi |
| Xizmat tafsiloti | `GET /public/services/{id}` (`images[]`, `orders_count`, `is_available`, `provider.experience_years/registered_at`), `GET /public/services/{id}/reviews` | Sahifa ochilganda to'liq xizmat va sharhlar |
| "Xabar bering" | `POST /user/services/{id}/notify` 🔒 | Usta yo'q xizmatda; mehmonga — kirish taklifi |
| Mutaxassis profili | `GET /public/providers/{id}`, `/services`, `/reviews` | Profil, statistika, reyting taqsimoti, barcha xizmatlar, sharhlar |
| Buyurtma berish | `POST /user/services/{id}/order` (`preferred_date`, `time_slot`, `lat`, `lng`, `apartment`, `entrance`, `floor`) | Manzil nuqtasi va xonadon yuboriladi; raqam — server `order.id` |
| Tezkor ariza | Viloyat/shahar — `GET /public/regions/regions` (standart: Toshkent shahri), tuman — `GET /public/regions/districts?region_id=`; `address` = "Viloyat, Tuman"; `price_range` = subkategoriya narxi "P-P" | Ariza raqami — server `order_id` (bo'lmasa raqam ko'rsatilmaydi); `data.duplicate=true` — "Arizangiz allaqachon yuborilgan" ekrani; kirganda "Buyurtmalarim" yangilanadi |
| Buyurtmalarim | `GET /user/orders/{id}` (yangi maydonlar), `POST /user/orders/{id}/cancel` | Bekor qilish tugmasi yoqildi; usta to'liq telefoni (qabul qilingach), reytingi, kasbi; yakuniy narx, chaqiruv haqi; kim / nega bekor qildi |
| Baholash | `POST /user/reviews` (multipart `images[]`, `tags[]`) | Rasmlar va "Nima yoqdi" teglari |
| Chat | `GET /user/chats`, `GET|POST /user/orders/{id}/messages`, `POST .../messages/read` | Suhbatlar, xabarlar, matn + rasm/video yuborish |
| Bildirishnomalar | `GET /user/notifications`, `POST /user/notifications/{id}/read`, `POST .../mark-all-read` | Server ro'yxati va `unread_count` (🔔) |
| Manzillar | `GET|POST /user/addresses`, `PUT|DELETE /user/addresses/{id}`, `POST /user/addresses/{id}/default` | To'liq serverda; mehmon paytidagi manzillar kirgach bir marta yuklanadi |
| Profil | `PUT /user/profile` (`email`, `birth_date`, `gender`) | Tahrirlashda serverga |
| Hisobni o'chirish | `POST /user/security/account/send-code` → `DELETE /user/security/account {code}` | SMS kod bilan |
| Sozlamalar | `GET|PUT /user/settings {push_enabled}` | Push tugmasi serverga |
| Bog'lanish | `POST /public/contact` | Forma yuboriladi |
| Chiqish | `POST /auth/logout` | Token serverda ham bekor qilinadi |

## Hali qolganlar
- **Push (FCM, loyiha `jobbankmobile-2452a`):** ilovada ulangan. Kirgach `POST /auth/device-token {token, platform, lang}`, til o'zgarsa qayta, chiqishda `DELETE /auth/device-token {token}`. Android kanali `jobbank_default`. Backend push'ni shu loyihaning service account kaliti bilan yuborishi kerak; iOS uchun shu loyihaga APNs kaliti yuklanishi kerak.
- **Chat real vaqtda emas:** Pusher ulanmagan, xabarlar suhbat ochilganda yuklanadi.
- **`app-config`:** serverda faqat `support_phone` to'ldirilgan; `store_url`, email, Telegram — `null` (ilova standart qiymatlarni ishlatadi).
- **Mutaxassis portfoliosi** (`portfolio[]`) ilovada hali ko'rsatilmaydi.
- **Mahsulot qarori kerak:** mehmon buyurtmasi va mehmon uchun AI yordamchi.

## Tezkor buyurtma (usta)
`GET /tezkor/orders/available`, `accept`, `reject`, `status`, `my-stats` — usta uchun.

## Real-vaqt
`POST|DELETE /auth/device-token` (auth ixtiyoriy) · `GET|POST|DELETE /user/fcm-token` ·
`GET /websocket/config`, `/websocket/auth` (Pusher).

## Usta (mijoz ilovasida kerak emas)
`/provider/*` — profil, xizmatlar, buyurtmalar, sharhlar, obunalar, liniya, xabarnomalar.
