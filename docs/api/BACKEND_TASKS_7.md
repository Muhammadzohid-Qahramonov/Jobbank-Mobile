# Backend vazifalari — 7

## 1. "Ishni boshlash" — bildirishnoma matni "Usta ishni boshladi" bo'lsin

**Muammo.** Usta (employer ilovasi) "Ishni boshlash" tugmasini bosganda
buyurtma statusi `on_the_way` ga o'tadi (`POST .../status {status: on_the_way}`).
Shunda mijozga `master_on_the_way` turidagi bildirishnoma va push keladi,
lekin matni **"Usta yo'lda"**. Oqimda alohida "yo'lga chiqdi" qadami yo'q —
`on_the_way` mijoz ilovasida ham **"Ish boshlandi"** deb ko'rsatiladi.
Shuning uchun matn noto'g'ri.

**Kerak.** `on_the_way` ga o'tganda yuboriladigan `UserNotification` va FCM
push `title` / `body` matnlari:

| Til | `title` | `body` (usta ismi bor) | `body` (ism yo'q) |
|---|---|---|---|
| uz | Usta ishni boshladi | {master_name} buyurtmangiz bo'yicha ishni boshladi | Buyurtmangiz bo'yicha ish boshlandi |
| uz-Cyrl | Уста ишни бошлади | {master_name} буюртмангиз бўйича ишни бошлади | Буюртмангиз бўйича иш бошланди |
| ru | Мастер приступил к работе | {master_name} приступил к работе по вашему заказу | Работа по вашему заказу началась |
| en | The specialist has started work | {master_name} has started work on your order | Work on your order has started |

* `type` / `kind` — **o'zgarmaydi**: `master_on_the_way` (ilova shu kalitga
  bog'langan). Agar yangi kalit (masalan `order_started`) kiritilsa — oldindan
  ayting, ilovada qo'shamiz.
* `data` maydonlari avvalgidek: `notification_id`, `order_id`,
  `order_number`, `master_name`, `master_avatar`.
* Bazada allaqachon yozilgan eski "Usta yo'lda" bildirishnomalarini
  o'zgartirish shart emas (ilova ro'yxatda bu turni o'zi "Usta ishni
  boshladi" deb ko'rsatadi).

**Tekshirish.** Employer ilovasida buyurtmada "Ishni boshlash" → mijoz
telefonida (ilova yopiq) tizim push'i "Usta ishni boshladi"; ilova ochiq
bo'lsa — tepadagi banner ham shunday; 🔔 ro'yxatida ham shunday.
