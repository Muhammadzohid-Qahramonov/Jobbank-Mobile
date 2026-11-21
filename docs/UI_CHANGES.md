# Jobbank ilovasi — UI o'zgarishlari

Bu hujjatda ilovaning qaysi sahifasida nima o'zgargani sodda tilda yozilgan.
O'zgarishlar Figma dizaynining keyingi yangilanishlari va qo'shimcha
vazifalar asosida qilindi. Sahifalar ilovadagi tartibda berilgan.

> Belgilar: **Yangi** — yangi sahifa yoki qism, **O'zgardi** — mavjud joy
> yangilandi, **Olib tashlandi** — endi ko'rinmaydi.

---

## Butun ilova bo'yicha

- **O'zgardi — "usta" so'zi.** Hamma joyda "usta" o'rniga "mutaxassis"
  yoziladi ("Mutaxassis profili", "Mutaxassis chaqiruvi" va h.k.).
  "Usta / Remont" kategoriyasi endi "Ta'mirlash".
- **O'zgardi — narxlar.** Barcha narxlar taxminiy: "~325 000 so'm". Izoh:
  "Narx ish hajmiga qarab o'zgarishi mumkin."
- **O'zgardi — tasdiqlangan belgisi.** Mutaxassis ismi yonidagi belgi
  yangi ko'k "tasdiqlangan" belgisiga almashdi.
- **O'zgardi — tungi rejim ranglari.** Fon, kartalar, chegaralar va xira
  matnlar Figma'dagi tungi ranglarga to'liq moslandi. Kunduzgi rejim avvaldan
  mos edi; ba'zi gradient va soyalar ham to'g'rilandi.
- **O'zgardi — xabarlar (toast).** Ekranning tepasidan chiqadi, 4 soniyada
  yoki yuqoriga surilganda yopiladi.
- **Yangi — "Ha / Yo'q" tasdiqlashlari.** Oddiy oyna (dialog) o'rniga iPhone
  uslubidagi pastdan chiqadigan oyna ishlatiladi: chiqish, hisobni o'chirish,
  manzilni o'chirish, sevimlilarni tozalash.
- **Yangi — yuklanish holati.** Aylanib turuvchi belgi o'rniga sahifaning
  o'z shaklidagi "miltillovchi" (shimmer) kulrang bloklar chiqadi.
  Qayerlarda: bosh sahifa, xizmatlar, qidiruv, xizmat sahifasidagi sharhlar,
  mutaxassis profili, buyurtmalar, buyurtma tafsiloti, baholash, tezkor ariza,
  sevimlilar, manzillar, bildirishnomalar, xabarlar va chat, profil.
- **O'zgardi — tillar.** Matnlar endi `easy_localization` orqali
  `assets/translations/` dagi `uz.json`, `ru.json` va `en.json` fayllaridan
  olinadi. O'zbek kirill matnlari lotin matnlaridan avtomatik o'giriladi.
- **O'zgardi — SMS kod sahifalari.** Telefon raqam yashirin ko'rinadi:
  `+998*******67`.

---

## Ilova ochilishi

### Splash (0.1–0.4) — Yangi
- Logotip, "Jobbank" yozuvi va yuklanish belgisi.
- Internet yo'q bo'lsa — Wi‑Fi belgili karta va "Qayta urinish" tugmasi.
- Majburiy yangilanish oynasi (hozircha o'chiq, server ulanganda ishlaydi).

### Tanishtiruv (0.5–0.8) — Yangi
- Ilova birinchi marta ochilganda 4 ta sahifa: xizmatlar, tezkor ariza,
  mutaxassislar va narx, buyurtmani kuzatish.
- "O'tkazib yuborish", "Keyingi", oxirida "Boshlash".
- Oxirgi sahifadagi "Hisobingiz bormi? Kirish" havolasi **olib tashlandi**.

---

## Bosh sahifa (1.1)

- **O'zgardi:** qo'ng'iroqcha belgisida o'qilmagan bildirishnomalar soni
  ko'rinadi (qizil doira ichida raqam).
- **O'zgardi:** matnlar — "Xizmat yoki mutaxassis qidiring...",
  "5 daqiqada yaqin mutaxassisni toping", "Tekshirilgan mutaxassislar".
- **Yangi:** ommabop xizmatlar yuklanayotganda shimmer kartalar.

## Bildirishnomalar (1.5)

- **Yangi — "Buyurtma bekor qilindi".** Mutaxassis buyurtmani bekor qilsa,
  qizil ✕ belgili bildirishnoma va "🔍 Boshqa mutaxassis topish" tugmasi
  chiqadi.

---

## Xizmatlar

### Filtr oynasi (2.2)
- **O'zgardi:** kategoriyalar rasmli tugmalar ko'rinishida (6 ta).
  Pastki tugma — "Natijalarni ko'rsatish".

### Xizmat sahifasi (2.3, 2.8)
- **Yangi — rasm galereyasi.** Xizmat rasmini chapga-o'ngga surib bir nechta
  rasm ko'rish mumkin. Burchakda "🖼 1 / 5", pastda nuqtalar.
- **Yangi:** rasm bosilsa to'liq ekranda ochiladi (pastdagi "To'liq ekran").
- **O'zgardi — narx bloki:** "Taxminiy narx" yozuvi va sariq izoh.
- **Yangi:** sharhlarda mijozlar yuklagan rasmlar (pastdagi "Sharhlar").

### To'liq ekranda rasm ko'rish (2.9, 2.10) — Yangi
- Qora fon, tepada ✕ va "2 / 5" hisob.
- Rasmni surish, ‹ › tugmalari, ikki barmoq bilan kattalashtirish.
- Pastda kichik rasmlar qatori. Xizmat rasmlarida xizmat nomi va mutaxassis
  ismi, sharh rasmlarida esa sharh kartasi (ism, yulduzlar, matn).

### Mutaxassis profili (2.4, 2.5)
- **Yangi — "Mutaxassis haqida" kartasi.** Ko'rsatkichlar ostida mutaxassis
  o'zi haqida yozgan matn. Uzun bo'lsa — "Batafsil".
- **Yangi — sharhlardagi rasmlar.** 72×72 rasmlar, 4 tadan ko'p bo'lsa
  oxirgisida "+2". Bosilsa — to'liq ekran.

---

## Buyurtma berish (3.1–3.7)

- **Olib tashlandi:** "⚡ Buyurtma darhol yuboriladi" sariq kartasi.
- **O'zgardi:** xizmat kartasidagi izoh — "Taxminiy narx · ish hajmiga qarab
  o'zgarishi mumkin".

## Tezkor ariza (4.1–4.3)

- **O'zgardi:** "Standart narx" yonidagi "(holatga qarab +10%)" olib tashlandi.

---

## Buyurtmalarim

### Buyurtmalar ro'yxati (5.1, 5.2, 5.10)
- **O'zgardi — karta ko'rinishi.** Karta Figma'dagidek: oq fon, och kulrang
  chegara va yengil soya (avval soya ko'rinmay qolardi).
- **O'zgardi — holat nomi.** "Mutaxassis biriktirildi" o'rniga qisqa
  **"Biriktirildi"**.
- **Yangi — "Bekor qilingan" kartalari.** Narx o'rniga "To'lov olinmadi".
  Pastda kim bekor qilgani:
  - mutaxassis bekor qilsa — qizil blok va uning izohi;
  - o'zingiz bekor qilsangiz — kulrang blok va "Sabab: …".
  Tugma — "Batafsil".

### Buyurtma tafsiloti (5.3, 5.11, 5.13)
- **O'zgardi — mutaxassis kartasi.** Kartaning istalgan joyini bossangiz
  mutaxassis profili ochiladi.
- **O'zgardi — qo'ng'iroq va chat.** Mutaxassis buyurtmani **tasdiqlamaguncha**
  ("Qabul qilindi" holati) qo'ng'iroq va xabar tugmalari ko'rinmaydi.
  Ular faqat "Biriktirildi", "Ish boshlandi" va "Bajarildi" holatlarida chiqadi.
- **Yangi — bekor qilingan buyurtma.** Tepada qizil panel ("Mutaxassis
  buyurtmani bekor qildi · Bugun, 11:42" yoki "Siz bekor qildingiz · …"),
  ostida "Bekor qilish sababi" kartasi. Narx bloki ko'rinmaydi. Pastki tugma:
  "Boshqa mutaxassis topish" yoki "Xizmatlarga o'tish".

### Buyurtmani bekor qilish (5.12) — Yangi
- Pastdan chiqadigan oyna: 5 ta sabab (masalan, "Rejalarim o'zgardi"),
  ixtiyoriy izoh (300 belgigacha), sariq ogohlantirish.
- Tugmalar: "Ortga" va qizil "Bekor qilish". Bekor qilingach, tepada xabar
  chiqadi.

### Xizmatni baholash (5.5, 5.5b)
- **Yangi — "Rasmlar" bloki.** 5 tagacha rasm qo'shish mumkin. Har birida ✕,
  oxirida uzuq chiziqli "Qo'shish" katagi.
- **Yangi — "Rasm qo'shish" oynasi.** Kamera yoki galereyadan bir nechtasini
  birdaniga tanlash.

### Xabarlar va chat (5.8, 5.9)
- **O'zgardi — chatlar ro'yxati.** Har bir qator ixchamroq. Qidiruv faqat
  mutaxassis ismi bo'yicha. Rasm/video yuborilgan bo'lsa: "Siz: 2 ta rasm,
  1 ta video".
- **O'zgardi — chat sarlavhasi.** Mutaxassis avatari yoki ismi bosilsa
  uning profili ochiladi.
- **Yangi — rasm va video yuborish.** 📎 tugmasi bilan bir xabarda 3 tagacha.
  Yuborishdan oldin tanlanganlar yozish maydoni ustida ko'rinadi.

---

## Profil

### Profil (6.1, 6.2)
- **Olib tashlandi:** ism ostidagi "Mijoz" belgisi va mehmon profilidagi
  izoh matni. Sarlavha — "Siz tizimga kirmagansiz".
- **O'zgardi:** "Chiqish" bosilganda iPhone uslubidagi pastki oyna so'raydi.

### Profilni tahrirlash (6.8)
- **O'zgardi — email maydoni.** Konvert belgisi kichraytirildi, endi boshqa
  maydonlardagi belgilar bilan bir xil o'lchamda.
- **Yangi — tug'ilgan sana tanlash.** Taqvim oynasi o'rniga iPhone'dagidek
  g'ildirakli tanlagich: kun · oy · yil. O'rtadagi qiymat katta va qalin,
  yon tomondagilar xiralashib boradi.
- **Olib tashlandi:** "Shahar" maydoni.
- **O'zgardi:** "Hisobni o'chirish" endi iPhone uslubidagi pastki oyna orqali
  tasdiqlanadi.

### Sevimlilar (6.6)
- **O'zgardi:** "Tozalash" bosilganda avval "Rostdan ham tozalaysizmi?"
  deb so'raladi (pastdan chiqadigan oyna).

---

## Manzillar

### Mening manzillarim (7.1)
- **Olib tashlandi:** sahifa tepasidagi izoh matni.
- **O'zgardi:** manzilni o'chirish iPhone uslubidagi pastki oyna orqali.

### Xaritadan tanlash (7.2, 7.2b–7.2d, 3.5)
- **Yangi — manzil qidirish.** Yozish bilan natijalar ro'yxati chiqadi:
  manzillar va joy nomlari (metro, savdo markazi va h.k.), masofasi bilan.
  Qidiruv faqat O'zbekiston hududida.
- **Yangi — "Manzil topilmadi" kartasi** va "Xaritadan belgilash" tugmasi.
- **Yangi — "+" va "−" tugmalari.** Xaritani yaqinlashtirish va
  uzoqlashtirish uchun, joylashuv tugmasi ustida.
- **O'zgardi — pastki panel.** "Tanlangan manzil" va tasdiqlash tugmasi;
  ko'k izoh olib tashlandi. Manzil o'qilishi oson ko'rinishda chiqadi:
  "Toshkent, Chilonzor tumani, Bunyodkor ko'chasi, 12" (mamlakat nomisiz).

### Manzil formasi (7.3)
- **O'zgardi — tepadagi xarita.** Avvalgi chizilgan rasm o'rniga haqiqiy
  Yandex xaritasi. Unda foydalanuvchi tanlagan nuqta pin bilan ko'rsatiladi.
  Bosilsa xaritadan tanlash sahifasi ochiladi.

---

## Kirish va ro'yxatdan o'tish (8.1–8.4)

- **Olib tashlandi (8.1):** sarlavha ostidagi izoh va "Parol kerak emas…"
  bloki.
- **O'zgardi (8.3, 8.4):** SMS kod matni qisqardi va raqam yashirin.

---

## Figma v8 yangilanishi (shimmer, sheetlar, ilova ikonkasi)

### Yuklanish holatlari — shimmer (10.1–10.15)
- **Qo'shildi.** Har bir sahifa yuklanayotganda Figmadagi "10 · Yuklanish
  holatlari" ekranlari 1:1 ko'rinadi: kulrang bloklar ustidan diagonal oq
  yaltiroq chiziq o'tib turadi (tungi rejimda xiraroq).
- Sahifalar: bosh sahifa, xizmatlar, qidiruv natijalari, xizmat sharhlari,
  mutaxassis profili, buyurtmalarim, buyurtma tafsiloti, baholash, tezkor
  buyurtma, sevimlilar, manzillar, bildirishnomalar, chatlar ro'yxati, chat.
  Profil sahifasida shimmer yo'q — u darhol ochiladi.
- Xizmatlar va chatlar sahifasida qidiruv/tab qatori haqiqiy bo'lib qoladi,
  faqat ro'yxat qismi shimmer bo'ladi.

### Tasdiqlash oynalari (6.10, 6.11, 6.12, 7.4)
- **O'zgardi.** Pastdan chiqadigan iOS uslubidagi oyna Figmadagidek:
  sarlavha va izoh kulrang, markazda; qizil amal tugmasi; alohida oq
  "Bekor qilish" tugmasi (ko'k, qalin). Orqa fon 40% qoraytiriladi.
- Matnlar:
  - Chiqish: "Hisobdan chiqmoqchimisiz?" — "Qayta kirish uchun telefon
    raqamingizga SMS kod yuboriladi." → **Chiqish**
  - Hisobni o'chirish: "Hisobni o'chirasizmi?" — profil, buyurtmalar tarixi
    va manzillar butunlay o'chirilishi haqida ogohlantirish → **Hisobni o'chirish**
  - Sevimlilar: "Rostdan ham tozalaysizmi?" → **Tozalash**
  - Manzil: "Manzilni o'chirasizmi?" — "«Uy» manzili ro'yxatdan
    o'chiriladi." → **O'chirish**

### Tug'ilgan sana tanlagich (6.13)
- **O'zgardi.** Tepada "Bekor qilish · Tug'ilgan sana · Tayyor" paneli,
  ostida kun · oy · yil g'ildiraklari. Tanlangan qator kulrang yo'lak ichida,
  atrofdagilar asta xiralashadi (iOS kalendaridek).

### Buyurtma tafsiloti — qabul qilindi (5.3b)
- **Qo'shildi.** Usta hali tasdiqlamagan buyurtmada mutaxassis kartasi
  ostida sariq izoh: "Mutaxassis tasdiqlagach qo'ng'iroq va chat ochiladi".
- **O'zgardi.** Yuqoridagi rangli blok sarlavhasi — "Biriktirildi".

### Xarita (7.2, 3.5)
- **O'zgardi.** +/− tugmalari Figmadagidek: oq kapsula, yumshoq soya,
  "+" ikonka va "−" chiziq, o'rtada ingichka ajratgich.

### Ilova ikonkasi
- **O'zgardi.** Telefon ekranidagi ilova belgisi — Jobbank logosi: to'q ko'k
  fon ustida ko'k gradientli pin va uy. iOS va Android (oddiy va Android 8+
  adaptiv ikonka) uchun barcha o'lchamlar tayyorlandi.

---

## Figma v9 yangilanishi

### Narxlar
- **O'zgardi.** Barcha narxlar oldidagi "~" belgisi olib tashlandi:
  "350 000 so'm". "Taxminiy narx" yozuvlari joyida qoldi.

### Bosh sahifa (1.1)
- **O'zgardi.** Kategoriya kartalaridagi kichik ikonkalar yangilandi:
  Santexnika — quvur, Tozalash — supurgi, Dezinfeksiya — "+" belgili qalqon.

### Qidiruv — bo'sh holat (1.3)
- **O'zgardi.** "Kategoriyalar bo'yicha" bo'limida endi bosh sahifadagi kabi
  6 ta rasmli kategoriya kartasi (3 ustun, 2 qator) chiqadi.

### Bildirishnomalar (1.5)
- **O'zgardi.** O'qilmagan bildirishnoma sarlavha yonidagi ko'k nuqta o'rniga
  chap chetidagi ingichka ko'k chiziq bilan ajralib turadi.
- **O'zgardi.** Usta kartasidagi "Qo'ng'iroq" tugmasi o'rnida yashil doira
  ichidagi qo'ng'iroq ikonkasi.

### AI yordamchi (1.7)
- **Olib tashlandi.** Kiritish maydoni ustidagi tayyor takliflar
  ("Kran oqyapti" va h.k.).

### Filtr oynasi (2.2, 2.7)
- **Olib tashlandi.** Narx slayderi. Narx endi "Dan" / "Gacha" maydonlariga
  klaviaturadan kiritiladi.
- **Olib tashlandi.** Kategoriya tanlanmaganda chiqadigan "bittasini tanlang"
  yozuvi.

### Xizmat tafsiloti (2.3, 2.8)
- **Qo'shildi.** Joylashuv va ko'rishlar yonida "1 248 marta buyurtma
  qilingan" belgisi (sumka ikonkasi bilan).
- **O'zgardi.** "Profilni ko'rish" tugmasidagi ikonka — odam ikonkasi.

### Buyurtma qabul qilindi (3.7)
- **O'zgardi.** Ikkinchi tugma — "Buyurtmalarga o'tish" (Buyurtmalar
  bo'limini ochadi).

### Profil (6.1, 6.2)
- **O'zgardi.** Foydalanuvchi kartasi: och ko'kdan to'q ko'kka diagonal
  gradient, ko'k soya va o'ng tomonda ikkita yarim shaffof bezak doira.
- **O'zgardi.** Mehmon kartasidagi ikonka foni — och ko'k.

### Mening manzillarim (7.1, 7.1b, 7.1c)
- **Olib tashlandi.** Kartaning pastidagi "Tahrirlash · O'chirish · Asosiy
  qilish" qatori.
- **Qo'shildi.** O'ng yuqoridagi ⋯ tugmasi menyu ochadi: Tahrirlash, Asosiy
  qilish, O'chirish (qizil).
- **Qo'shildi.** "Asosiy qilish" bosilganda pastdan tasdiqlash oynasi
  chiqadi: "«Ish» manzilini asosiy qilasizmi?".

### Tanishtiruv (0.8)
- **O'zgardi.** Buyurtma kartasida "Yangi buyurtma", chatdagi xabarlar:
  "Ish boshlandi, ko'p vaqt ketmaydi" va "Katta rahmat sizga".

---

## Figma v10 yangilanishi

### Bosh sahifa va Qidiruv (1.1, 1.3)
- **O'zgardi.** "Tozalash" kategoriyasining kichik ikonkasi — supurgi o'rniga
  purkagich (faqat kontur, ichi bo'sh).

### AI yordamchi tugmasi
- **O'zgardi.** Ko'k doira o'rniga qo'l silkitib turgan to'liq gavdali 3D
  robot (64×87) va oyog'i ostida yumshoq soya.
- **O'zgardi.** Tugma endi faqat **Bosh sahifa, Xizmatlar va Profil**
  sahifalarida ko'rinadi; ichki sahifalarda va boshqa tablarda yo'q.
  Profil'da AI o'chirilsa — hech qayerda ko'rinmaydi.
- **O'zgardi.** Chat sarlavhasi va profildagi AI belgisi — shu robotning
  yangi 3D boshi.

### Profil — kirgan foydalanuvchi (6.2, 6.2b)
- **O'zgardi — header (Yandex Go uslubida).** Dekorativ ko'k gradient karta:
  markazda katta avatar (bosilsa — profilni tahrirlash), to'liq ism va
  telefon raqami.
- **Yangi — 4 ta tezkor tugma:**
  - **Qorong'i / Yorug'** — bosilganda mavzu darhol almashadi, ikonka
    (oy ↔ quyosh) va yozuv ham o'zgaradi;
  - **AI yordamchi** — yoqilgan bo'lsa oq doira (tanlangan), o'chirilgan
    bo'lsa shaffof doira; bosish yoqadi/o'chiradi;
  - **Manzillar** — "Mening manzillarim" sahifasini ochadi;
  - **Chiqish** — qizil ikonka, bosilganda tasdiqlash oynasi chiqadi.
- **O'zgardi — menyu.** Sevimlilar va Til birinchi kartada; Biz haqimizda,
  Foydalanish shartlari, Maxfiylik siyosati, Qo'llab-quvvatlash ikkinchi
  kartada. "Ko'rinish", "AI yordamchi", "Mening manzillarim" va "Chiqish"
  qatorlari header tugmalariga ko'chdi.

### Profil — mehmon (6.1, 6.3)
- **O'zgardi.** Kirish kartasi dekorativ ko'k gradientda: chapda avatar,
  "Siz tizimga kirmagansiz" va "Buyurtma berish va uni kuzatish uchun
  hisobingizga kiring", ostida "Kirish" (oq) va "Ro'yxatdan o'tish"
  (shaffof) tugmalari.
- Menyu avvalgidek: Ko'rinish (oynasi ochiladi), Til, AI yordamchi
  (almashtirgich) va ma'lumot bo'limlari.

### Profil ikonkalari
- **O'zgardi.** Yangi ikki qatlamli (duotone) ikonkalar: rangli kontur va
  shu rangning och to'ldirilishi. Sevimlilar — yurak (qizil), Til — tarjima
  belgisi (havorang), Biz haqimizda — odamlar (ko'k), Foydalanish shartlari —
  ro'yxatli planshet (yashil), Maxfiylik siyosati — qulf (sariq),
  Qo'llab-quvvatlash — quloqchin (ko'k), o'ngdagi strelka — ingichka "›".
- Ikonka qutilari: kunduzi rang 12%, tunda 16%; qatorlar orasidagi chiziq
  matn boshidan boshlanadi.
- **O'zgardi (v10.1).** Biz haqimizda, Foydalanish shartlari, Maxfiylik siyosati,
  Qo'llab-quvvatlash va Til ikonkalari to'ldirilgan "bulk" uslubida: asosiy shakl
  40% shaffof, tafsilotlar to'liq rangda — quloqchin (ko'k), globus (havorang).
  Maxfiylik siyosati — to'liq to'ldirilgan qalqon (sariq).
- **O'zgardi (v10.2).** Biz haqimizda — "i" belgili info ikonka (ko'k),
  Foydalanish shartlari — imzo va qalamli shartnoma ikonkasi (yashil). Ikkalasi
  ham ilovadagi boshqa ikonkalar kabi 2D duotone uslubda
  (`duo_info.svg`, `duo_contract.svg`).

### Pastki menyu — Tezkor tugmasi
- **O'zgardi.** Tezkor (⚡) tugmasidagi ikonka — to'ldirilgan chaqmoq va chap
  tomonida tezlik chiziqlari (`bulk_quick`).

---

## AI yordamchi tugmasi (🤖) — surish

- **O'zgardi.** Tugmani endi uzoq bosmasdan, darhol barmoq bilan surish
  mumkin — WhatsApp'dagi video oynacha kabi. Qo'yib yuborilganda eng yaqin
  chetga (chap yoki o'ng) silliq yopishadi, tez otilsa — otilgan tomonga.
- Surish boshlanishi bilan ekran pastida ✕ chiqadi. Tugma ✕ ustiga olib
  borilib qo'yib yuborilsa, yordamchi o'chadi — Profildagi "AI yordamchi"
  tugmasi ham o'chiq holatga o'tadi va o'sha yerdan qayta yoqiladi.

---

## Yangi logo (v11)

- **O'zgardi — Jobbank logosi.** Barcha joylarda (splash, kirish, bosh sahifa
  sarlavhasi) yangi logo: och ko'k (`#00BFFF`) pin-halqa va ichida to'q ko'k
  (`#0075FB`) foydalanuvchi + lupa. Fayllar: `assets/images/brand/logo_mark.svg`
  (kvadrat), `logo_pin.svg`, `app_icon.svg`.
- **O'zgardi — ilova ikonkasi.** Telefon ekranidagi ikonka: oq fon ustida yangi
  logo. iOS (barcha o'lchamlar, alfasiz) va Android (oddiy + Android 8+ adaptiv,
  fon rangi `#FFFFFF`) uchun yangilandi. Eski fayllar: `_backup_before_new_logo/`.

---

## Figma v12 yangilanishi

### Tanishtiruv (0.5–0.7) — yangi
- **O'zgardi.** 4 ta sahifa o'rniga 3 ta: "Uy xizmatlari bir joyda",
  "Tekshirilgan va ishonchli mutaxassislar", "Tez, qulay va xavfsiz".
- Tepada Jobbank logosi va "O'tkazib yuborish"; katta fotosurat (santexnik,
  elektrik) va o'ng tomonida xizmat chiplari (emoji + nom); 3-sahifada
  xaritali telefon, "5 daqiqada" sekundomer va "Mutaxassis topildi!" kartasi.
- Rasm ostida to'lqinsimon chegara (ko'k gradientli chiziq bilan), nuqtalar
  va "Keyingi →" / "Boshlash →" tugmasi.

### Profil — kirgan foydalanuvchi (6.2, 6.2b)
- **O'zgardi — butun sahifa.** Och ko'k fon va tepasida yumshoq nur.
- Header: avatar (bosilsa — profilni tahrirlash), ism va › (bosilsa —
  akkauntni almashtirish oynasi), telefon va "MIJOZ" belgisi.
- Ikki karta: "Faol buyurtmalar" (faol buyurtmalar soni, bosilsa —
  Buyurtmalar) va "Tezkor ariza" ("Yuborish ›", bosilsa — Tezkor ariza).
- Menyu: Buyurtmalar tarixi · Manzillar (soni) · Sevimlilar (soni);
  Ko'rinish · Ilova tili · AI yordamchi (almashtirgich); Biz haqimizda ·
  Foydalanish shartlari · Maxfiylik siyosati · Qo'llab-quvvatlash.
  Ikonkalar — ingichka ko'k chiziqli (lucide).
- Pastda qizil "Chiqish" tugmasi (bosilsa — tasdiqlash oynasi) va versiya.

### Akkauntni almashtirish (6.15) — yangi
- Pastdan chiqadigan oyna: joriy akkaunt (ko'k hoshiya, "Joriy" belgisi,
  tanlangan radio) va "Boshqa akkaunt qo'shish" (uzuq-uzuq hoshiya, bosilsa —
  kirish sahifasi). Saqlangan boshqa akkauntlar backend tayyor bo'lganda
  chiqadi.

### Sozlamalar (6.14) — yangi sahifa
- Sevimlilar va Manzillar (soni bilan), Til, Mavzu, Bildirishnomalar
  (almashtirgich) va ostida izoh.

---

## Figma v13 yangilanishi

### Tanishtiruv (0.5–0.7)
- **O'zgardi — rasm osti.** To'lqinsimon chiziq o'rniga diagonal ko'k "swoosh":
  chapdan pastga tushuvchi ko'k o'roq (oq chegara chizig'i bilan) va o'ng
  chetda yuqoriga ko'tariluvchi oq kosa. Shakl Figma eksportidan o'lchab
  chizildi.
- **O'zgardi — sekundomer (0.7).** Endi rasm emas, kod bilan chiziladi:
  gradientli ko'k halqa, oq siferblat va 12 ta belgi, tepada toj va yon
  tugmalar, orqasida yumshoq ko'k nur; markazda katta "5" va "daqiqada".
- **O'zgardi — "Mutaxassis topildi!" kartasi.** ✅ belgisi sarlavha yonidan
  kartaning o'ng yuqori burchagiga ko'chdi — oq hoshiyali yashil doira.

### Profil — mehmon (6.1, 6.3)
- **O'zgardi — butun sahifa.** Kirgan foydalanuvchi profili (6.2) bilan bir
  xil ko'rinish: och ko'k fon va tepada yumshoq nur. Profil sarlavhasi
  (avatar, ism) faqat kirgan foydalanuvchida chiqadi — mehmonda sahifa
  darhol "Hisobingizga kiring" kartasidan boshlanadi.
- "Hisobingizga kiring" kartasi: ko'k gradient, kirish ikonkasi, izoh va
  "Kirish" / "Ro'yxatdan o'tish" tugmalari.
- Menyu kartalari 6.2 dagi bilan bir xil: Ko'rinish · Ilova tili ·
  AI yordamchi; Biz haqimizda · Foydalanish shartlari · Maxfiylik siyosati ·
  Qo'llab-quvvatlash. Pastda ilova versiyasi.

### Pastki menyu — Tezkor tugmasi
- **O'zgardi.** Ikonka — oddiy to'ldirilgan chaqmoq (tezlik chiziqlarisiz).
- **O'zgardi.** Ko'k doira 56 px, uning atrofida tashqi 4 px oq halqa
  (avval halqa doira ichida bo'lib, ko'k qism kichrayib qolgan edi);
  gradient: kunduzi `#60A5FA → #1D4ED8`, tunda `#3B82F6 → #1E40AF`.

### Matnlar
- "AI yordamchi yashirildi. Uni Profil bo'limidan qayta yoqishingiz mumkin."
  (avval "o'chirildi").

---

## Maydonlardagi yordamchi matnlar (hint)

Bo'sh maydonlarda endi nima yozish kerakligi ko'rinadi:

- **Ism va familiya** (ro'yxatdan o'tish, profilni tahrirlash, buyurtma,
  "Bog'lanish"): "Ism va familiyangiz".
- **Email** (profil): "example@gmail.com".
- **Izoh** (tezkor ariza): "Muammoni qisqacha yozing (ixtiyoriy)".
- **Xabar** ("Bog'lanish"): "Savolingiz yoki taklifingizni yozing".
- **Manzil formasi:** nomi — "Masalan: Uy, Ish, Onamning uyi"; xonadon / yo'lak /
  qavat — "12" / "2" / "5"; izoh — "Masalan: domofon 45K, Korzinka yonida".
- **Buyurtmani bekor qilish:** "Sababini qisqacha yozing...".
- **Xizmatni baholash:** "Xizmat haqida fikringizni yozing..." (avval noto'g'ri
  "Muammoni qisqacha yozing" turgan edi).
- **Filtr — narx:** "dan" — "0", "gacha" — "Cheksiz".

Barcha matnlar uz / ru / en tillarida.

---

## Sessiya, chiqish va sevimlilar

- **Splash (0.1–0.2).** Yuklanish paytida sessiya tekshiriladi: telefonda
  token saqlangan bo'lsa, foydalanuvchi ma'lumotlari serverdan olinadi
  (`GET /user/profile`). Ilova shundan keyin ochiladi.
- **Chiqish.** "Chiqish" yoki hisobni o'chirishdan keyin ilova splash
  sahifasiga qaytadi va qaytadan yuklanadi.
- **Hisobni o'chirish (6.11).** Tasdiqlash oynasi sarlavhasi: "Hisobingizni
  rostdan ham o'chirmoqchimisiz?".
- **Profilni tahrirlash (6.8).** Tug'ilgan sana kiritilmagan bo'lsa maydonda
  kulrang "Noma'lum" yozuvi turadi.
- **Sevimlilar.** Tizimga kirmagan foydalanuvchi ♡ ni bossa, "Hisobingizga
  kiring" oynasi chiqadi: sevimlilarga qo'shish uchun kirish kerakligi
  aytiladi, "Kirish" tugmasi kirish sahifasini ochadi.

---

## Profil ma'lumotlari serverdan va tarjimalar

- **Buyurtmalar (5.1–5.3, 5.10).** Kirgan foydalanuvchining buyurtmalari
  serverdan keladi; tafsilot sahifasi ochilganda buyurtma to'liq yuklanadi.
  Profildagi "Faol buyurtmalar" soni ham shundan. Mehmonda ro'yxat bo'sh.
- **Baholash (5.5).** Baho va izoh serverga yuboriladi; "Rahmat" ekrani faqat
  muvaffaqiyatdan keyin chiqadi, xatoda xabar ko'rsatiladi. "Baholash" tugmasi
  server ruxsat bergan buyurtmalarda chiqadi. Rasmlar hozircha yuborilmaydi.
- **Buyurtmani bekor qilish** tugmasi yashirildi — serverda mijoz uchun bu
  imkoniyat hali yo'q.
- **Sevimlilar (6.6).** Akkauntga bog'langan: boshqa telefonda kirsangiz ham
  bir xil. Namuna sevimlilar olib tashlandi.
- **Kirish / chiqishdan keyin** buyurtmalar va sevimlilar avtomatik yangilanadi.
- **Tarjimalar.** Xato xabarlari (internet yo'q, server xatosi va h.k.) endi
  tanlangan tilda. Server xabarlari ham foydalanuvchi tilida so'raladi.
  "So'nggi qidiruvlar"dagi o'zbekcha namunalar olib tashlandi.

---

## Barcha bo'limlar serverga ulandi

- **Sevimlilar ♡.** Bosilishi bilan ♡ darhol to'ladi (yoki bo'shaydi), so'ng
  so'rov ketadi. Muvaffaqiyatda ekranda hech narsa o'zgarmaydi; xatoda ♡
  avvalgi holatiga qaytadi va xato xabari chiqadi. "Qo'shildi" toastlari
  olib tashlandi.
- **Filtr oynasi (2.2).** Birinchi ochilishda kategoriyalar ko'rinmasligi
  tuzatildi: ular hali yuklanayotgan bo'lsa skeleton chiqadi va kelishi
  bilan ko'rinadi.
- **Katalog.** Kategoriyalar, xizmatlar, qidiruv, filtrlar, ommabop xizmatlar,
  bannerlar va mutaxassis profili — serverdan.
- **Buyurtma berish (3.x).** Kirgan foydalanuvchi buyurtmasi serverga
  yuboriladi va "Buyurtmalarim"da paydo bo'ladi. Mehmonga kirish taklif
  qilinadi.
- **Tezkor ariza (4.x).** Serverga yuboriladi; SMS kod bosqichi yo'q —
  forma yuborilgach darhol "Ariza qabul qilindi" ekrani.
- **Manzillar (7.x).** Asosiy manzil profil bilan sinxronlanadi (boshqa
  telefonda ham chiqadi); namuna manzillar olib tashlandi.
- **AI yordamchi.** Kirgan foydalanuvchining muammosini server tahlil qiladi.

## So'rovlar tartibga solindi

- **Bosh sahifa.** Butun sahifa shimmer bilan yopilmaydi: sahifa darhol
  ko'rinadi, faqat "Ommabop xizmatlar" o'z skeleton'i bilan yuklanadi.
  Shahar o'rnida foydalanuvchining asosiy manzili chiqadi; u yuklanguncha
  "Yuklanmoqda...". Bosh sahifa ochilganda faqat ommabop xizmatlar so'raladi
  (kategoriyalar va bannerlar so'ralmaydi).
- **Xizmatlar ro'yxati.** Keyingi sahifa oxirgi kartaga yetmasdan (~6 karta
  yoki 1.5 ekran qolganda) so'raladi. Xato bo'lsa pastda "Qayta urinish".
- **Filtr.** Ochilganda so'rov yo'q (natijalar soni ro'yxatdan olinadi). Son
  faqat filtr o'zgarganda, 0.4 soniya kutib, bitta so'rov bilan yangilanadi.
  Yo'nalishlar sonini olish uchun har bir yo'nalishga alohida so'rov
  yuborilardi — olib tashlandi.
- **Takroriy so'rovlar:**
  - `GET /user/profile` — bitta kesh (`ProfileCache`): splash, kirish va
    manzillar bir martada oladi;
  - `GET /public/categories` — 10 daqiqa kesh, bir vaqtdagi so'rovlar
    bittaga birlashadi; pull-to-refresh serverdan qayta oladi;
  - sevimlilar, manzillar, buyurtmalar ilova ochilganda ikki marta
    so'ralardi — endi faqat sessiya aniqlangach bir marta;
  - mutaxassis profili 2 daqiqa keshlanadi (xizmat tafsiloti va profil
    sahifasi bir xil so'rov yuborardi);
  - eski qidiruv/filtr javobi yangisining ustiga yozilmaydi;
  - hududlar jadvali bo'sh bo'lsa, har arizada qayta so'ralmaydi (5 daqiqa).

## Joylashuv, bildirishnomalar, filtr

- **Joylashuv (bosh sahifa).** Bosilganda "Manzilni tanlang" oynasi ochiladi;
  tanlangan (yoki yangi qo'shilgan) manzil asosiy bo'ladi va joylashuv darhol
  almashadi. Server xato bersa — avvalgi manzil qaytadi va xabar chiqadi.
- **Bildirishnomalar.** Mijoz buyurtmalari holatidan tuziladi (alohida
  so'rovsiz): qabul qilindi, mutaxassis biriktirildi, yo'lda, bajarildi /
  baholang, bekor qilindi. Holat o'zgarsa — yangi xabar. 3 kundan eski
  holatlar o'qilgan hisoblanadi.
- **Filtr.** Narx maydonlari ixchamlashtirildi (~44 px).
- **Asosiy xizmatlar.** Kartalar bosilganda rangi biroz o'zgaradi (InkWell
  highlight + ripple).

## Backend v2 ulandi (2026-11-19)

Backendchi qo'shgan 23 ta yangi endpoint va yangi maydonlar ulandi —
batafsil `docs/api/MOBILE_API.md` ("2026-11-19 da qo'shilgan"). Asosiylari:
bildirishnomalar va chat serverdan; manzillar serverda; buyurtmani bekor
qilish; baholashda rasm va teglar; mutaxassis profili alohida endpointdan;
xizmatlarda saralash, reyting filtri, galereya, mavjudlik; hisobni SMS kod
bilan o'chirish; push sozlamasi; bog'lanish formasi; chiqishda token serverda
bekor qilinadi; splash'da minimal versiya tekshiriladi.

---

## Dasturchilar uchun qisqa eslatma

- Matnlar: `assets/translations/{uz,ru,en}.json`. Yangi matn — uchala faylga
  kalit va `AppStrings` ga `String get key => tr('key');`.
- Tasdiqlash oynasi: `AppConfirmSheet.show(...)`.
- Shimmer: sahifa skeletonlari Figmadan yaratilgan —
  `features/shell/presentation/widgets/figma_skeletons.dart`
  (`HomeLoadingSkeleton`, `MyOrdersLoadingSkeleton` va h.k.), effekt —
  `FigmaShimmer`. Sahifalash (pagination) uchun `AppSkeleton` /
  `ServiceGridSkeleton` qoldi.
- Ilova ikonkasi manbasi: `assets/images/brand/app_icon.svg`.
- Profil sahifalari karkasi (6.1, 6.2): `_ProfileGlowScaffold`, umumiy menyular —
  `_PreferencesMenuCard`, `_InfoMenuCard` (`profile_user_view.dart`).
- Yangi ikonkalar: `lucideUserRound`, `lucideLogIn`, `quickBolt`.
- Duotone ikonkalar: `assets/icons/duo_*.svg`, to'ldirilgan: `bulk_*.svg` (`context.appSvgs.duoHeart` va h.k.);
  AI robot rasmlari: `assets/images/ai/robot.png` (bosh), `robot_full.png` (to'liq).
- G'ildirakli sana tanlagich: `AppWheelDatePicker.show(...)`.
- To'liq ekran rasm: `PhotoViewerPage.open(...)`.
- Serverga ulanadigan joylar kodda `// API:` izohi bilan belgilangan.
