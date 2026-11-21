# Backend uchun vazifalar (mobil ilova — mijoz), 2-bosqich

Swagger (`/swagger/api-docs.json`, 120 endpoint) 2026-11-19 holatiga ko'ra
tekshirildi. Kechagi ro'yxatdagi ishlarning deyarli hammasi bajarilgan va
ilovaga ulangan — rahmat! Quyida **qolgan** va ulash paytida aniqlangan ishlar.

Barcha endpointlar `/api/mobile/v1` ostida, 🔒 — Sanctum Bearer token.

> **Tekshiruv (2026-11-20, 10:08) — swagger 124 endpoint:**
> - ✅ **1** — "Xabar bering": usta bo'shaganda `service_available` bildirishnomasi va push, so'ng obuna o'chadi.
> - ✅ **2** — faqat `POST /auth/device-token` kerak (`/user/fcm-token` shart emas); push tili `Accept-Language` dan saqlanadi.
> - ✅ **3** — `GET /user/orders` ro'yxatida `final_price`, `call_fee`, `provider.average_rating/profession/is_verified`, `preferred_date`, `time_slot`, `canceled_by`, `cancel_reason`, `canceled_at`.
> - ✅ **5, 6** — mutaxassis xizmatlari to'liq obyekt; sharhlarda `service`, `tags`, `images`.
> - 🟡 **7** — `/user/chats`, `/public/providers/*`, `/user/orders/{id}` sxemalari yozildi; `/user/notifications` dagi `data` obyekti ichi hali yozilmagan.
> - ✅ **9** — mehmon buyurtmasi: `POST /public/services/{id}/order/send-code`, `POST /public/services/{id}/order` (token qaytaradi).
> - ✅ **10** — `POST /public/assistant` (tokensiz).
> - ❌ **4** — `app-config` da `support_email`, `telegram` hali `null` (`store_url` — ilova do'konlarga chiqqandan keyin).
> - ❌ **8** — 200 ta ustadan `profession` 52 tasida, `district` 157 tasida; `experience_years`, `bio` tekshirilgan 20 tasining hech birida yo'q (o'zgarmagan).

## Qisqa ro'yxat

| # | Vazifa | Muhimlik |
|---|---|---|
| 1 | "Usta bo'shasa xabar bering" — push yuborish | Yuqori |
| 2 | Push-bildirishnomalar: payload formati va qachon yuborilishi | Yuqori |
| 3 | `GET /user/orders` ro'yxatiga tafsilotdagi yangi maydonlar | Yuqori |
| 4 | `app-config` qiymatlarini to'ldirish | O'rta |
| 5 | `GET /public/providers/{id}/services` — to'liq xizmat obyekti | O'rta |
| 6 | `GET /public/providers/{id}/reviews` — sharhda xizmat ma'lumoti | O'rta |
| 7 | Swagger: javob sxemalari va misollarni to'ldirish | O'rta |
| 8 | Mutaxassis ma'lumotlari: `profession`, `experience_years` bo'sh | Past |
| 9 | Mehmon buyurtmasi (agar qaror qilinsa) | Qaror kutilmoqda |
| 10 | Mehmon uchun AI yordamchi (agar qaror qilinsa) | Qaror kutilmoqda |

---

## 1. "Usta bo'shasa xabar bering" — push yuborish
`POST /user/services/{id}/notify` obunani saqlaydi, lekin swagger'da
yozilganidek **push yuborish triggeri hali ulanmagan**.

**Kerak:** xizmat `is_available=false` → `true` bo'lganda (usta bo'shaganda)
obuna bo'lgan har bir foydalanuvchiga:
- `/user/notifications` ga yozuv: `kind=system` (yoki yangi
  `service_available`), `data: {service_id, service_title}`;
- FCM push (agar `push_enabled=true`): `data: {"kind": "service_available", "service_id": "123"}`;
- yuborilgach obuna o'chirilsin (bir martalik).

## 2. Push-bildirishnomalar (FCM)
Ilovaga Firebase ulanadi. Push bosilganda ilova kerakli sahifani ochishi
uchun **har bir push'da `data` qismi** bir xil formatda bo'lsin:

| Hodisa | `data.kind` | Qo'shimcha |
|---|---|---|
| Buyurtma qabul qilindi | `request_accepted` | `order_number` (`JB-123`) |
| Usta biriktirildi | `master_assigned` | `order_number` |
| Usta yo'lda | `master_on_the_way` | `order_number` |
| Bajarildi | `order_completed` yoki `rate_request` | `order_number` |
| Bekor qilindi | `order_cancelled` | `order_number` |
| Yangi chat xabari | `chat_message` | `order_number` |
| Usta bo'shadi | `service_available` | `service_id` |

- Matn (`notification.title/body`) foydalanuvchi tilida bo'lsin. Push
  yuborilganda `Accept-Language` yo'q — foydalanuvchining oxirgi ishlatgan
  tilini saqlab qo'yish kerak (masalan, har so'rovdagi `Accept-Language`
  dan yoki `PUT /user/settings {language}`).
- Ilova ishlatadi: `POST /auth/device-token {token, platform}` (kirgach qayta
  chaqiradi — token userga bog'lanadi), chiqishda `DELETE /auth/device-token
  {token}`. Iltimos, tasdiqlang: `/user/fcm-token` ham kerakmi yoki faqat
  `/auth/device-token` yetarli?

## 3. `GET /user/orders` ro'yxatida yangi maydonlar
Kecha qo'shilgan maydonlar faqat `GET /user/orders/{id}` da bor. Ro'yxatdagi
kartalarda ham kerak (narx, usta, qo'ng'iroq tugmasi, "kim bekor qildi"):
- `provider.phone` (qabul qilingach to'liq), `provider.average_rating`,
  `provider.profession`, `provider.is_verified`;
- `final_price`, `call_fee`;
- `preferred_date`, `time_slot`;
- `canceled_by`, `cancel_reason`, `canceled_at`.

Hozir ilova ro'yxatda bu ma'lumotlarni ko'rsata olmaydi — faqat buyurtma
ochilganda chiqadi.

## 4. `app-config` qiymatlari
Hozir faqat `support_phone` to'ldirilgan. Kerak:
- `support_email`;
- `telegram` (`@jobbank` yoki `https://t.me/...`);
- `address` — ofis manzili (hozir "Toshkent");
- `min_version` — ilova chiqqach, eski versiyalarni majburiy yangilash kerak
  bo'lganda oshiriladi.

**Ilova App Store / Google Play'ga chiqqandan keyin:** `android.store_url`
(Google Play havolasi) va `ios.store_url` (App Store havolasi). Ungacha
kerak emas — `min_version` oshirilmaguncha yangilanish oynasi chiqmaydi.

## 5. `GET /public/providers/{id}/services` — to'liq xizmat
Hozir faqat `{id, title, slug, image, price}` qaytadi. Profil sahifasidagi
xizmat kartalari uchun `GET /public/services` dagi kabi to'liq obyekt kerak:
`title_uz/ru/en`, `type_price`, `category`, `sub_category`, `average_rating`,
`reviews_count`, `orders_count`, `is_available`. Shuningdek `per_page`
parametri (hozir 15 tadan, ilova 5 sahifagacha so'raydi).

## 6. `GET /public/providers/{id}/reviews` — xizmat ma'lumoti
Har bir sharhda qaysi xizmatga yozilgani bo'lsin: `service {id, title}`
(`/public/services/{id}/reviews` dagi kabi `tags[]` va `images[]` ham).

## 7. Swagger — javob sxemalari
Quyidagi endpointlarda javob sxemasi yoki misol yo'q (faqat `{success,
message}`), ilova maydonlarni taxmin qilib o'qiyapti:
- `GET /user/chats` — element: `{order_id, status, service {id, title},
  peer {id, full_name, avatar, phone, profession, is_verified},
  last_message {text, files[], is_mine, created_at}, unread_count}` — shu
  formatda ekanini tasdiqlang;
- `GET /user/notifications` — `data` obyekti ichi (`master {full_name,
  phone, rating, specialty}`, `rating`, `order_number`?);
- `GET /public/providers/{id}`, `/services`, `/reviews`,
  `GET /public/services/{id}/reviews` — javob misollari;
- `GET /user/orders/{id}` — misol hali eski (yangi maydonlarsiz).

## 8. Mutaxassis ma'lumotlari (ma'lumotlar bazasi)
Ko'p ustalarda `profession`, `experience_years`, `bio`, `district` bo'sh —
ilovada "Tajriba", "Kasbi", "Hudud" ko'rinmaydi. Ustalar ilovasi / admin
orqali to'ldirilishi kerak.

## 9. Mehmon buyurtmasi (qaror kutilmoqda)
Agar ro'yxatdan o'tmagan foydalanuvchi ham xizmatga buyurtma bera olsin
deyilsa:
- `POST /public/services/{id}/order/send-code {phone}` → SMS;
- `POST /public/services/{id}/order {code, name, phone, address, ...}` —
  javobda buyurtma va (ixtiyoriy) avtomatik ro'yxatdan o'tkazilgan
  foydalanuvchi `token`.

## 10. Mehmon uchun AI yordamchi (qaror kutilmoqda)
Agar kerak bo'lsa: `POST /public/assistant {message}` (tokensiz,
`stage=issue` tahlili, rate-limit bilan).
