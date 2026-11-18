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

> ⚠️ 2026-11-18 holatida server `register` da hali `password` ni majburiy
> tekshiryapti (422). Backend parolsiz ro'yxatdan o'tishga o'tkazilishi kerak.

## Mijoz (keyingi ulanadiganlar) 🔒
`PUT /user/profile` (full_name, phone, address, region_id, district_id, lat, lng, place_address) ·
`POST|DELETE /user/profile/avatar` · `GET /user/dashboard` ·
`GET /user/orders`, `/user/orders/{id}`, `/user/orders/{order_id}/can-review` ·
`POST /user/services/{service_id}/order` · `GET|POST /user/reviews` ·
`GET /user/favorites`, `/user/favorites/count`, `POST /user/favorites/toggle` ·
`PUT /user/security/password` · `DELETE /user/security/account {password}` ·
`POST /user/assistant`, `GET /user/assistant/state`.

## Ochiq ma'lumot
`GET /public/categories`, `/public/categories/{id}`, `/public/categories/{id}/subcategories` ·
`GET /public/services` (filtr, qidiruv, sahifalash), `/public/services/{id}` ·
`GET /public/stories` · `GET /public/regions/{countries|regions|districts|by-parent}`.

## Tezkor buyurtma
`POST /tezkor/orders` (mijoz, ochiq). Qolganlari (available, accept, reject, status, my-stats) — usta uchun.

## Real-vaqt
`POST|DELETE /auth/device-token` (auth ixtiyoriy) · `GET|POST|DELETE /user/fcm-token` ·
`GET /websocket/config`, `/websocket/auth` (Pusher).

## Usta (mijoz ilovasida kerak emas)
`/provider/*` — profil, xizmatlar, buyurtmalar, sharhlar, obunalar, liniya, xabarnomalar.
