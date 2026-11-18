# Jobbank.uz Mobile API (v2.0.0) — qisqa ma'lumotnoma

Manba: https://jobbank.uz/swagger/api-docs.json (OpenAPI 3.0.3, 97 endpoint).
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

Logout endpointi yo'q — chiqishda token lokal o'chiriladi (FCM ulansa
`DELETE /auth/device-token {token}` ham chaqiriladi).

`register` parolsiz (swagger 2026-11-18 da yangilangan). Parolni tiklash
(forgot password) mobil ilovada yo'q — kirish faqat SMS kod bilan.

## Profil va hisob (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Profilni saqlash (6.8) | `PUT /user/profile {full_name}` 🔒 | Email, tug'ilgan sana, jins — hozircha lokal (API'da yo'q) |
| Rasm yuklash (6.9) | `POST /user/profile/avatar` (multipart `avatar`) 🔒 | ≤ 2 MB; ilova 1080 px / 85% ga kichraytiradi |
| Rasmni o'chirish (6.9) | `DELETE /user/profile/avatar` 🔒 | |
| Hisobni o'chirish (6.11) | `DELETE /user/security/account` 🔒 | Server bloklaydi, tokenlar bekor qilinadi |

> ⚠️ Swagger bo'yicha `DELETE /user/security/account` hali `password` ni
> majburiy so'raydi (yo'q bo'lsa 500 "Parol kiritish majburiy."). Mijozlarda
> parol yo'q, shuning uchun ilova so'rovni tanasiz yuboradi — backend
> parolsiz o'chirishga o'tkazilishi kerak.

## Buyurtmalar va sevimlilar (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Buyurtmalar (5.1, 5.2, 5.10) | `GET /user/orders?status=all&per_page=50&page=` 🔒 | Barcha sahifalar yuklanadi (≤ 10). Mehmonda — bo'sh |
| Buyurtma tafsiloti (5.3) | `GET /user/orders/{id}` 🔒 | Sahifa ochilganda; baho va to'liq manzil |
| Baholash (5.5) | `POST /user/reviews {order_id, rating, comment}` 🔒 | Rasmlar API'da yo'q — yuborilmaydi |
| Sevimlilar (6.6) | `GET /user/favorites` 🔒 | Lokal nusxa — to'liq xizmat ma'lumoti uchun kesh |
| ♡ qo'shish / olib tashlash | `POST /user/favorites/toggle {service_id}` 🔒 | Mehmonda — "Hisobingizga kiring" oynasi |

Holatlar: `pending` → Qabul qilindi · `accepted`, `in_conversation` → Mutaxassis
biriktirildi · `on_the_way` → Ish boshlandi · `done` → Bajarildi · `rejected`
(usta rad etdi), `canceled` → Bekor qilingan. Buyurtma raqami: `JB-{id}`.

> ⚠️ Mijoz uchun buyurtmani bekor qilish endpointi yo'q — "Bekor qilish"
> tugmasi yashirilgan (`AppConstants.clientCanCancelOrders = false`).

Barcha mobil API so'rovlariga `Accept-Language: uz|ru|en` qo'shiladi.

♡ optimistik: bosilganda holat darhol o'zgaradi, server xato bersa qaytadi va
xato ko'rsatiladi. Server faqat "toggle" qiladi — holat mos kelmasa ilova
ikkinchi marta chaqiradi.

## Katalog (ilovada ulangan, token shart emas)
| Ekran | Endpoint | Izoh |
|---|---|---|
| Kategoriyalar, filtr | `GET /public/categories` | `children` — yo'nalishlar |
| Xizmatlar, qidiruv, kategoriya | `GET /public/services` | `keywords, category_id (3,4), sub_category_id, min_price, max_price, page, per_page=20`. Reyting filtri API'da yo'q — sahifa ichida |
| Ommabop / TOP xizmatlar | `GET /public/services?per_page=N` | Server TOP xizmatlarni birinchi beradi (tartiblash parametri yo'q) |
| Bannerlar | `GET /public/stories` | Bo'sh bo'lsa — ilovaning o'z bannerlari |
| Mutaxassis profili (2.4, 2.5) | `GET /public/services/{id}` | Alohida endpoint yo'q: mutaxassisning ilovada ko'rilgan xizmati orqali (`ProviderServicesIndex`) — statistika, reyting taqsimoti, sharhlar |
| Qidiruv — Xodimlar (1.4b) | `GET /public/services?keywords=` | Natijadagi mutaxassislar |

## Buyurtma berish (ilovada ulangan)
| Amal | Endpoint | Izoh |
|---|---|---|
| Xizmatga buyurtma (3.1) | `POST /user/services/{id}/order {name, phone, address, notes}` 🔒 | Kun va vaqt `notes` ga yoziladi. Mehmonga — "Buyurtma berish uchun hisobingizga kiring" |
| Tezkor ariza (4.1) | `POST /tezkor/orders {phone, category_id, sub_category_id, region_id, district_id, address, notes, price_range}` | Ochiq, SMS bosqichi yo'q — ilova darhol 4.3 ni ochadi |
| Hududlar | `GET /public/regions/regions`, `/districts?region_id=` | Tuman slug'i → ID (`RegionResolver`) |

> ⚠️ Swagger bo'yicha serverdagi `regions` jadvali hozircha bo'sh — tezkor
> ariza `region_id` majburiy bo'lgani uchun 422 qaytarishi mumkin. Backend
> hududlarni to'ldirishi kerak.

## Manzillar (ilovada qisman)
Manzillar ro'yxati API'da yo'q — qurilmada saqlanadi. **Asosiy manzil**
profil bilan sinxronlanadi: `GET /user/profile` → `my_address` ro'yxatga
qo'shiladi; asosiy manzil o'zgarsa avval `PUT /user/profile {address, lat, lng,
place_address}`, so'ng lokal saqlanadi.

## AI yordamchi (ilovada ulangan)
`POST /user/assistant` 🔒: `stage=phone` (bir marta), so'ng `stage=issue` —
`analysis.category_id` bo'yicha mos xizmatlar taklif qilinadi. `confirm`
(buyurtma yaratish) chaqirilmaydi. Mehmon / xato / 10 belgidan qisqa matn —
lokal javob.

## Mobil API'da yo'q (ilovada statik qoldi)
- Usta bilan chat (5.8, 5.9) — `/api/chats` foydalanuvchi ↔ admin chati va
  "mobil uchun emas".
- Mijoz bildirishnomalari (1.5) — faqat usta uchun bor (`/provider/notifications`, mijoz 403). Ilova bildirishnomalarni mijozning buyurtmalari (`GET /user/orders`) holatidan tuzadi; o'qilganlik qurilmada saqlanadi. Push uchun `POST /auth/device-token` bor, lekin ilovada Firebase hali ulanmagan.
- "Bog'lanish" formasi — mobil endpoint yo'q.
- Buyurtmani bekor qilish (mijoz), baho rasmlari, manzillar ro'yxati.

## Mijoz (keyingi ulanadiganlar) 🔒
`GET /user/dashboard` · `GET /user/reviews` (mening baholarim) ·
`GET /user/assistant/state`.

## Tezkor buyurtma (usta)
`GET /tezkor/orders/available`, `accept`, `reject`, `status`, `my-stats` — usta uchun.

## Real-vaqt
`POST|DELETE /auth/device-token` (auth ixtiyoriy) · `GET|POST|DELETE /user/fcm-token` ·
`GET /websocket/config`, `/websocket/auth` (Pusher).

## Usta (mijoz ilovasida kerak emas)
`/provider/*` — profil, xizmatlar, buyurtmalar, sharhlar, obunalar, liniya, xabarnomalar.
