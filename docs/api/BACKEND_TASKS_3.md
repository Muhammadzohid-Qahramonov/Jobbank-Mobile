# Backend uchun vazifalar — 3-bosqich (2026-11-20)

Oldingi ro'yxatdan (`BACKEND_TASKS.md`) qolgan ikki vazifa. Qolganlari
bajarilgan va ilovaga ulangan.

Barcha endpointlar `/api/mobile/v1` ostida, 🔒 — Sanctum Bearer token.

> **Tekshiruv (2026-11-20, 13:59):**
> - 🟡 **1** — swagger'da `data` tavsifi va misoli qo'shildi: `order_number` (buyurtma
>   bildirishnomalarida), `master {id, full_name, phone, rating, specialty}` (faqat
>   `master_assigned`), `service_id`, `service_title` (`service_available`). **Hali yozilmagan:**
>   `order_completed` dagi `rating`, `order_cancelled` dagi `canceled_by` / `cancel_reason`,
>   `chat_message`, `promo` / `system` uchun `data`. Agar ular yuborilmasa — shuni yozib qo'ying.
> - 🟡 **2** — barcha 1701 ta usta tekshirildi: `district` 1617 tasida (95%) ✅;
>   `profession` atigi 430 tasida (25%) — avtomatik to'ldirish qilinmagan;
>   `experience_years` va `bio` tekshirilgan 30 tasining hech birida yo'q.

| # | Vazifa | Turi | Muhimlik |
|---|---|---|---|
| 1 | `GET /user/notifications` — `data` obyektini swagger'da yozish | Hujjat (swagger) | O'rta |
| 2 | Ustalar profilidagi bo'sh maydonlarni to'ldirish | Ma'lumotlar bazasi | O'rta |

---

## 1. Bildirishnomalardagi `data` obyekti (swagger) 🔒

`GET /user/notifications` javobida har bir bildirishnomaning `data` maydoni
swagger'da hozir faqat `data: object` deb turibdi — ichida nima kelishi
yozilmagan. Ilova bu maydonlarni taxmin qilib o'qiyapti (usta kartasi,
baho yulduzlari, bildirishnoma bosilganda ochiladigan sahifa).

**Kerak:** swagger'da `data` ning sxemasi va har bir `kind` uchun misol.
Ilova quyidagilarni kutadi — server boshqacha yuborsa, shu jadvalni
to'g'rilab yozing:

| `kind` | `data` ichida | Ilovada nima uchun |
|---|---|---|
| `request_accepted` | `order_number` (`JB-123`) | Bosilganda buyurtma tafsiloti |
| `master_assigned` | `order_number`, `master {id, full_name, phone, rating, specialty}` | Usta kartasi va "Qo'ng'iroq" tugmasi |
| `master_on_the_way` | `order_number`, `master {full_name}` | Buyurtma tafsiloti |
| `order_completed` | `order_number`, `rating` (mijoz qo'ygan baho, 1–5, bo'lsa) | Yulduzlar ko'rsatiladi |
| `rate_request` | `order_number` | "Baholash" tugmasi → baholash sahifasi |
| `order_cancelled` | `order_number`, `canceled_by` (`client \| provider \| admin`), `cancel_reason` | "Boshqa mutaxassis topish" |
| `service_available` | `service_id`, `service_title` | Bosilganda xizmat sahifasi |
| `chat_message` | `order_number` | Bosilganda chat |
| `promo`, `system` | ixtiyoriy: `url` yoki `service_id` / `category_id` | Bosilganda tegishli sahifa |

Talablar:
- `order_number` har doim `JB-{order_id}` ko'rinishida (ilova buyurtmani shu
  orqali topadi). Yuqori darajadagi `order_id` ham qolsin.
- `master.phone` — buyurtma qabul qilingandan keyin to'liq raqam
  (`pending` da yashirin bo'lsa, kalitni umuman yubormang).
- Push (FCM) `data` qismi ham xuddi shu kalitlar bilan bo'lsin (`kind`,
  `order_number`, `service_id`) — push bosilganda ilova shu orqali sahifa
  ochadi.

---

## 2. Ustalar profilidagi bo'sh maydonlar (ma'lumotlar bazasi)

Ilovadagi **mutaxassis profili**, **xizmat sahifasidagi usta kartasi** va
**qidiruvdagi "Xodimlar"** tabida ustaning kasbi, tajribasi, hududi va o'zi
haqida matn ko'rsatiladi. Ko'p ustalarda bu maydonlar bo'sh, shuning uchun
ilovada ko'rinmaydi.

**Holat (2026-11-20, `GET /public/providers` — 200 ta usta tekshirildi):**

| Maydon | To'ldirilgan | Ilovada qayerda |
|---|---|---|
| `profession` (kasbi) | 52 / 200 | "Elektrik", "Santexnik" — ism ostida, qidiruvda |
| `district` (tuman) | 157 / 200 | "Manzil: Chilonzor" — profil, usta kartasi |
| `experience_years` (tajriba) | 0 / 20 (tekshirilgan) | "5 yil tajriba" — profil, usta kartasi |
| `bio` (o'zi haqida) | 0 / 20 (tekshirilgan) | Profildagi "Usta haqida" matni |

**Kerak:**
1. **Mavjud ustalar uchun to'ldirish:**
   - `profession` — bo'sh bo'lsa, ustaning asosiy xizmat kategoriyasidan
     avtomatik qo'yish mumkin (masalan, eng ko'p xizmati "Elektrika" da bo'lsa —
     "Elektrik");
   - `district` — qolgan 43 ta usta uchun;
   - `experience_years`, `bio` — ustalardan so'rab yoki admin panel orqali.
2. **Yangi ustalar uchun:** ustalar ilovasida / ro'yxatdan o'tishda
   `profession`, `district`, `experience_years` majburiy bo'lsin, `bio` —
   tavsiya etiladi.
3. **Admin panel:** shu maydonlarni tahrirlash imkoni bo'lsin.
4. Ma'lumot `GET /public/providers`, `GET /public/providers/{id}` va
   `GET /public/services/{id}` (`provider` ichida) javoblarida qaytsin —
   endpointlar tayyor, faqat ma'lumot yo'q.
