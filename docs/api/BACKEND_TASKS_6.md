# Backend uchun vazifalar — 6-bosqich (2026-12-02)

Bildirishnomalar: ro'yxatdagi bildirishnoma u bilan bog'liq amal holatiga mos
bo'lishi (masalan, baho berilgach "Baholang" bildirishnomasi qolib ketmasligi)
va ilova ochiq paytda kelgan push'ni chiroyli banner qilib ko'rsatish uchun
kerakli ma'lumotlar. Barcha endpointlar `/api/mobile/v1` ostida.

| # | Vazifa | Muhimlik |
|---|---|---|
| 1 | Bildirishnomani bog'liq amal holati bilan sinxronlash | 🔴 Yuqori |
| 2 | Push: har bir tur (chat, buyurtma, baholash, aksiya, tizim) uchun kerakli maydonlar | 🔴 Yuqori |
| 3 | Bildirishnoma o'zgarganda real vaqt hodisasi | 🟡 O'rta |
| 4 | Suhbatlar ro'yxatida usta avatari | 🟡 O'rta |

Ilova tarafida qilingan (backend kutilmasdan):

- "Baholang" bildirishnomasi: buyurtma ilovada baholangan bo'lsa (`GET
  /user/orders` dagi `has_review` / `my_rating` bo'yicha) yulduzlar va
  "Baholash" tugmasi o'rniga "✓ Baholandi" chiqadi, bosilganda buyurtma
  tafsiloti ochiladi. Lekin bu faqat buyurtma ilovada yuklangan bo'lsa
  ishlaydi — to'g'ri holatni server berishi kerak (1-vazifa).
- Ilova ochiq paytdagi **har qanday** push endi banner: chat xabarida
  yuborgan odamning avatari (bo'lmasa bosh harflari) va ismi; buyurtma
  bildirishnomalarida usta avatari va tur belgisi; qolganlarida tur belgisi.
  Bosilsa tegishli sahifa (chat, buyurtma, baholash, xizmat,
  bildirishnomalar) ochiladi. Avatar/rasm push'da kelmasa belgi yoki bosh
  harflar ko'rsatiladi (2-vazifa).

---

## 1. Bildirishnomani bog'liq amal holati bilan sinxronlash 🔴

**Muammo.** Bildirishnoma yozilgan paytdagi holatda qolib ketadi. Masalan:
usta ishni tugatdi → mijozga `rate_request` ("Xizmatni baholang") keldi →
mijoz baho berdi (`POST /user/reviews`) → ro'yxatda bildirishnoma hali ham
"Baholang" deb turadi va yana baholashga undaydi.

**Kerak.** Amal bajarilganda shu buyurtmaga tegishli, amal talab qiladigan
bildirishnomalar yangilansin. `GET /user/notifications` dagi har bir element
amal holatini qaytarsin:

```json
{
  "id": 512,
  "kind": "rate_request",
  "order_id": 20482,
  "order_number": "JB-20482",
  "title": "...", "body": "...",
  "is_read": true,
  "created_at": "2026-12-01T14:20:00Z",

  "rating": 5,                    // baho berilgan bo'lsa — qo'yilgan yulduzlar
  "action_done": true,            // amal bajarilgan (endi tugma ko'rsatilmaydi)
  "action_done_at": "2026-12-01T15:02:00Z",
  "order_status": "completed",    // buyurtmaning HOZIRGI holati
  "data": { ... }
}
```

Qoidalar (qaysi amal qaysi bildirishnomani yopadi):

| Amal | Yangilanadigan bildirishnomalar (shu buyurtma) | Nima bo'ladi |
|---|---|---|
| `POST /user/reviews` (baho berildi) | `rate_request`, `rate_service`, `order_completed` | `rating = N`, `action_done = true`, `is_read = true` |
| Buyurtma bekor qilindi | `master_assigned`, `master_on_the_way`, `order_confirmed`, `request_accepted` | `order_status = canceled`, `action_done = true` |
| Shu xizmatga yangi buyurtma berildi | `order_cancelled` ("Boshqa mutaxassis topish") | `action_done = true` |
| `service_available` bo'yicha buyurtma berildi | `service_available` | `action_done = true` |

- Bildirishnomani **o'chirmang** — tarix qolsin, faqat holati yangilansin
  (ilova "✓ Baholandi" ko'rsatadi).
- `unread_count` shunga mos qayta hisoblansin (yopilgan bildirishnoma
  o'qilgan bo'ladi).
- Eski bildirishnomalar uchun bir martalik migratsiya: baholangan
  buyurtmalarning `rate_request` / `rate_service` / `order_completed`
  bildirishnomalariga `rating` va `action_done = true` yozilsin.
- `order_status` qiymatlari `GET /user/orders` dagi `status` bilan bir xil.
- Swagger'da `NotificationItem` sxemasiga `rating`, `action_done`,
  `action_done_at`, `order_status` qo'shilsin.

## 2. Push: har bir tur uchun kerakli ma'lumotlar 🔴

Ilova ochiq paytda **har qanday** push ekran tepasida banner bo'lib chiqadi
(faqat chat emas). Banner tuzilishi hamma tur uchun bir xil:

```
[ chap belgi ]  Sarlavha (notification.title)                 Hozirgina
                Matn (notification.body, 2 qatorgacha)
```

- **Chap belgi:** push'da rasm (`*_avatar` / `image`) bo'lsa — dumaloq rasm
  va burchagida tur belgisi; rasm bo'lmasa — tur belgisi rangli kvadratda
  (yoki chatda ismning bosh harflari).
- **Bosilganda:** quyidagi jadvaldagi sahifa ochiladi va `notification_id`
  o'qilgan qilinadi.

Umumiy qoidalar (barcha turlar):

- Har push'da `notification` (`title`, `body`) **va** `data` bo'lsin.
  `title` / `body` foydalanuvchi tilida (`users.language`), bo'sh bo'lmasin.
- `data` dagi barcha qiymatlar **string**. Rasm havolalari — **to'liq URL**
  (`https://...`); rasm bo'lmasa maydon umuman yuborilmasin yoki bo'sh qator.
- Har push'da: `type` va `kind` (bir xil qiymat), `notification_id` (chatdan
  tashqari — ro'yxatdagi bildirishnoma ID si), `badge`.
- Android: `channel_id = jobbank_default`. iOS: `aps.sound = default`,
  `aps.badge`.

Belgilar: ✅ — hozir bor, ➕ — qo'shilsin.

### 2.1. `chat_message` — yangi xabar

Qachon: usta mijozga chatda yozganda. Banner chapida — **usta avatari**,
sarlavhada **usta ismi**. Bosilganda — **shu buyurtma chati**.

| Maydon | | Izoh |
|---|---|---|
| `order_id`, `order_number` | ✅ | qaysi chat ochilishi |
| `message_id` | ✅ | |
| `sender_name` | ✅ | banner sarlavhasi |
| `sender_id` | ➕ | |
| `sender_avatar` | ➕ | yozgan ustaning avatari |
| `has_media` | ➕ | `"1"` — xabarda rasm/video bor |

`title` — usta ismi; `body` — xabar matni (faqat rasm/video bo'lsa
`"📷 Rasm"` / `"🎬 Video"`). `notification_id` shart emas (chat
bildirishnomalar ro'yxatiga yozilmaydi). Ilova shu chat ochiq bo'lsa
banner ko'rsatmaydi.

### 2.2. `request_accepted` — ariza qabul qilindi

Qachon: buyurtma / tezkor ariza qabul qilinganda (operator yoki tizim).
Chap belgi — ✓ yashil. Bosilganda — **buyurtma tafsiloti**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `service_title` | ➕ | xizmat nomi (foydalanuvchi tilida) |
| `image` | ➕ | xizmat rasmi |

### 2.3. `master_assigned` — mutaxassis biriktirildi

Qachon: buyurtmaga usta biriktirilganda. Banner chapida — **usta avatari**
(burchakda 👤+ belgisi). Bosilganda — **buyurtma tafsiloti**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `master_id` | ➕ | |
| `master_name` | ➕ | |
| `master_avatar` | ➕ | |
| `service_title` | ➕ | |

`body` misol: `"Akmal Karimov buyurtmangizni qabul qildi"`.

### 2.4. `master_on_the_way` — usta yo'lda / ishni boshladi

Qachon: usta yo'lga chiqqanda (va ishni boshlaganda, agar alohida tur
bo'lmasa). Banner chapida — **usta avatari** (burchakda 🛡 yashil).
Bosilganda — **buyurtma tafsiloti**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `master_name`, `master_avatar` | ➕ | |
| `eta_minutes` | ➕ (ixtiyoriy) | ma'lum bo'lsa, `body` ga ham: `"~20 daqiqada yetib boradi"` |

### 2.5. `order_confirmed` — buyurtma tasdiqlandi (kun / vaqt)

Qachon: buyurtma kuni va vaqti tasdiqlanganda. Chap belgi — 📅 ko'k.
Bosilganda — **buyurtma tafsiloti**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `master_name`, `master_avatar` | ➕ | usta biriktirilgan bo'lsa |
| `scheduled_at` | ➕ | ISO sana-vaqt; `body` da odamga tushunarli: `"Ertaga, 10:00"` |

> Backend bu turni hozir yuboradimi — tekshiring. Yubormasa, ilovada bu tur
> ishlatilmaydi va qo'shish shart emas.

### 2.6. `order_completed` — buyurtma bajarildi

Qachon: usta ishni yakunlaganda. Banner chapida — **usta avatari**
(burchakda ✓ yashil). Bosilganda — **baholash** (baholangan bo'lsa —
buyurtma tafsiloti).

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `master_name`, `master_avatar`, `service_title` | ➕ | |
| `final_price` | ➕ (ixtiyoriy) | yakuniy narx, `body` ga ham |

### 2.7. `rate_request` / `rate_service` — xizmatni baholang

Qachon: buyurtma bajarilgach baholashga undash. Banner chapida — **usta
avatari** (burchakda ⭐ sariq). Bosilganda — **baholash sahifasi**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `master_name`, `master_avatar`, `service_title` | ➕ | |

Buyurtma allaqachon baholangan bo'lsa **push yuborilmasin** (1-vazifa bilan
bog'liq). Ikki tur bir xil ma'noda bo'lsa, bittasini qoldiring.

### 2.8. `order_cancelled` — buyurtma bekor qilindi

Qachon: buyurtma bekor qilinganda (usta, admin yoki timeout). Chap belgi —
✕ qizil (usta bekor qilgan bo'lsa — uning avatari). Bosilganda — **buyurtma
tafsiloti** (u yerda "Boshqa mutaxassis topish").

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `order_id`, `order_number` | ✅ | |
| `canceled_by` | ✅ | `client` / `provider` / `admin` |
| `cancel_reason` | ✅ | |
| `master_name`, `master_avatar` | ➕ | usta bekor qilgan bo'lsa |
| `service_title` | ➕ | |

Mijoz o'zi bekor qilgan bo'lsa push yuborilmasin (u buni o'zi qildi).

### 2.9. `service_available` — usta bo'shadi ("Xabar bering")

Qachon: mijoz obuna bo'lgan xizmatda usta bo'shaganda. Banner chapida —
**xizmat rasmi** (burchakda 🔔 yashil). Bosilganda — **xizmat sahifasi**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id`, `service_id` | ✅ | |
| `service_title` | ➕ | |
| `image` | ➕ | xizmat rasmi |

### 2.10. `promo` — aksiya / chegirma

Chap belgi — ⚡ (rasm bo'lsa — aksiya rasmi). Bosilganda: `service_id`
bo'lsa — **xizmat sahifasi**, aks holda — **bildirishnomalar sahifasi**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id` | ✅ | |
| `image` | ➕ | aksiya rasmi |
| `service_id` | ➕ (ixtiyoriy) | aksiya bitta xizmatga bo'lsa |

### 2.11. `system` — tizim xabari

Chap belgi — ℹ️ ko'k. Bosilganda — **bildirishnomalar sahifasi**.

| Maydon | | Izoh |
|---|---|---|
| `notification_id` | ✅ | |

### 2.12. Yangi tur qo'shilsa

Ilova noma'lum `type` ni `system` sifatida ko'rsatadi (banner chiqadi,
bosilsa bildirishnomalar sahifasi). Yangi tur qo'shishdan oldin mobil jamoaga
`type` nomi, qachon yuborilishi va qaysi sahifa ochilishi kerakligini
yozing — ilovada belgi va o'tish qo'shiladi.

### Misollar

`chat_message`:

```json
{
  "notification": { "title": "Akmal Karimov", "body": "Ertaga soat 10 da boraman" },
  "data": {
    "type": "chat_message", "kind": "chat_message",
    "order_id": "20482", "order_number": "JB-20482",
    "message_id": "881", "sender_id": "57",
    "sender_name": "Akmal Karimov",
    "sender_avatar": "https://jobbank.uz/storage/avatars/57.jpg",
    "has_media": "0", "badge": "3"
  }
}
```

`master_assigned`:

```json
{
  "notification": {
    "title": "Mutaxassis biriktirildi",
    "body": "Akmal Karimov buyurtmangizni qabul qildi"
  },
  "data": {
    "type": "master_assigned", "kind": "master_assigned",
    "notification_id": "512", "order_id": "20482", "order_number": "JB-20482",
    "master_id": "57", "master_name": "Akmal Karimov",
    "master_avatar": "https://jobbank.uz/storage/avatars/57.jpg",
    "service_title": "Santexnika xizmati", "badge": "3"
  }
}
```

Qo'shimcha (ixtiyoriy): `notification.image` (Android) va APNs
`mutable-content: 1` + `fcm_options.image` — ilova **yopiq** paytdagi tizim
bildirishnomasida ham avatar / rasm ko'rinishi uchun. Buning uchun iOS'da
ilovaga Notification Service Extension qo'shiladi (mobil jamoa).

## 3. Bildirishnoma o'zgarganda real vaqt hodisasi 🟡

1-vazifadagi yangilanish ilovaga darhol yetishi uchun (bildirishnomalar
sahifasi ochiq bo'lsa) — `private-user.{id}` kanalida:

| Hodisa | Payload |
|---|---|
| `notification.created` | bildirishnoma obyekti (`GET /user/notifications` elementi) + `unread_count` |
| `notification.updated` | yangilangan bildirishnoma obyekti + `unread_count` |

Ilova bu hodisalarda ro'yxat va 🔔 sonini so'rovsiz yangilaydi.
Hodisa bo'lmasa ham ishlaydi (sahifa ochilganda server ro'yxati olinadi).

## 4. Suhbatlar ro'yxatida usta avatari 🟡

`GET /user/chats` → `peer.avatar` (to'liq URL, bo'lmasa `null`). Ilova uni
ro'yxatda, chat sarlavhasida va chat push bannerida ko'rsatadi (hozir faqat
bosh harflar). Swagger'da `peer` sxemasiga `avatar` qo'shilsin.

---

**Tekshirish.** Har tur uchun `php artisan push:test {user_id} --kind=<tur>`
(`chat_message`, `request_accepted`, `master_assigned`, `master_on_the_way`,
`order_confirmed`, `order_completed`, `rate_request`, `order_cancelled`,
`service_available`, `promo`, `system`) bilan push yuborib, ilova ochiq
paytda banner (chap belgi / avatar, sarlavha, matn) va bosilganda ochilgan
sahifa tekshiriladi; ro'yxatda "✓ Baholandi" holati (1-vazifa).
