# Ilova: sahifalar bo'yicha qolgan ishlar (2026-11-20, yangilangan 15:50)

Backend tayyorlagan barcha endpointlar ilovaga ulangan (2026-11-20 da
mehmon buyurtmasi, mehmon uchun AI yordamchi va "Usta bo'shadi"
bildirishnomasi ham ulandi). Quyida hali qolganlar.

Belgi: **[ilova]** — ilova tomonida qilinadi · **[backend]** — backendchi ·
**[qaror]** — sizning qaroringiz / dizayn kerak.

| Sahifa | Nima qolgan | Kim |
|---|---|---|
| **Barcha sahifalar** | Push (FCM): server tayyor (`jobbank-6fd4d`). Ilovaga ulash uchun `google-services.json` va `GoogleService-Info.plist` kerak | [ilova] |
| **Splash** | `app-config` da do'kon havolalari (`store_url`) — ilova do'konlarga chiqqandan keyin | [backend] |
| **Buyurtma berish** | Ilova `ORDER_FLOW.md` ga mos ✅. Kun / vaqt yuborilmaydi — yangi logika bo'yicha qaror kerak; `final_price` / `call_fee` ni hech kim yozmaydi | [qaror] |
| **Tezkor ariza** | Ilova `QUICK_ORDER_FLOW.md` ga mos ✅ (mehmonga "shu raqam bilan kiring" izohi). Qaror kerak: SMS tasdiq / so'rov cheklovi (spam xavfi) | [qaror] + [backend] |
| **Chat** | ✅ Real vaqt, eski xabarlarni yuklash, video muqovasi, suhbatlar ro'yxati real vaqtda. Qolgan: "✓✓ o'qildi" belgisi (dizayn kerak) | [qaror] |
| **Bildirishnomalar** | `data` sxemasi swagger'da yozildi ✅ | — |
| **Mutaxassis profili** | ✅ Portfolio, "Hozir band" belgisi, kasb 3 tilda ulandi. Qolgan: ustalarda tajriba va "o'zi haqida" bo'sh | [backend] |
| **Profil → Hisobni almashtirish** | Faqat joriy akkaunt; qurilmadagi boshqa akkauntlarga o'tish yo'q | [qaror] |
| **Bog'lanish** | `app-config` da `support_email`, `telegram` bo'sh — ilova standart email'ni ko'rsatadi, Telegram qatori chiqmaydi | [backend] |
| **Xarita (iOS simulyatori)** | Simulyatorda ham xarita ko'rsatiladi. Yiqilsa — `--dart-define=SIM_MAP_OFF=true` bilan ishga tushiring | — |
