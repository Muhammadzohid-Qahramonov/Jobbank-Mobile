import '../../../../src.dart';

/// Backend tayyor bo'lgunicha "Buyurtmalarim" uchun statik ma'lumotlar
/// (dizayndagi 5.1–5.3 ekranlari bilan bir xil).
abstract class MyOrdersStaticData {
  static CategoryEntity _cat(int id, String slug, String uz, String ru, String en) =>
      CategoryEntity(id: id, titleUz: uz, titleRu: ru, titleEn: en, slug: slug);

  static final _plumbing = _cat(1, 'santexnika', 'Santexnik', 'Сантехник', 'Plumbing');
  static final _electrical = _cat(2, 'elektrika', 'Elektrik', 'Электрик', 'Electrical');
  static final _appliances =
      _cat(3, 'maishiy-texnika', 'Maishiy texnika', 'Бытовая техника', 'Appliances');
  static final _cleaning = _cat(4, 'tozalash', 'Tozalash', 'Уборка', 'Cleaning');

  static DateTime _day(int offset, [int hour = 0, int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour, minute);
  }

  static final _repair =
      _cat(7, 'uy-tamirlash', "Ta'mirlash", 'Ремонт', 'Repair');

  static const _phone = '+998 90 123 45 67';

  static List<MyOrderEntity> orders() => [
        MyOrderEntity(
          number: 'JB-20482',
          status: MyOrderStatus.accepted,
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          categoryTitle: 'Santexnik xizmati',
          category: _plumbing,
          serviceId: 1184,
          date: _day(0, 10, 42),
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          comment: 'Eski isitgichni olib ketish kerak',
          price: 325000,
          // Buyurtma xizmat egasiga yuborilgan — tasdiqlashi kutilmoqda.
          master: const MyOrderMaster(
            id: 361,
            name: 'Akmal Karimov',
            rating: 4.9,
            specialty: 'Santexnik',
            phone: '+998958893696',
          ),
        ),
        MyOrderEntity(
          number: 'JB-20476',
          status: MyOrderStatus.assigned,
          serviceTitle: "Rozetka va kalit o'rnatish",
          categoryTitle: 'Elektrik xizmati',
          category: _electrical,
          serviceId: 1386,
          date: _day(0, 9, 15),
          addressTitle: 'Ish',
          address: "Mirobod, Amir Temur ko'chasi, 108-uy",
          fullAddress: "Mirobod tumani, Amir Temur ko'chasi, 108-uy, 3-qavat",
          phone: _phone,
          price: 60000,
          master: const MyOrderMaster(
            id: 412,
            name: 'Bobur Aliyev',
            rating: 4.8,
            specialty: 'Elektrik',
            phone: '+998901112233',
          ),
        ),
        MyOrderEntity(
          number: 'JB-20471',
          status: MyOrderStatus.inProgress,
          serviceTitle: 'Kir yuvish mashinasini ulash',
          categoryTitle: 'Maishiy texnika xizmati',
          category: _appliances,
          serviceId: 1961,
          date: _day(0, 8, 40),
          startedAt: _day(0, 9, 20),
          addressTitle: 'Ish',
          address: "Mirobod, Amir Temur ko'chasi, 108-uy",
          fullAddress: "Mirobod tumani, Amir Temur ko'chasi, 108-uy, 3-qavat",
          phone: _phone,
          price: 120000,
          master: const MyOrderMaster(
            id: 455,
            name: 'Jamshid Rahimov',
            rating: 4.9,
            specialty: 'Maishiy texnika',
            phone: '+998935556677',
          ),
        ),
        MyOrderEntity(
          number: 'JB-20410',
          status: MyOrderStatus.completed,
          serviceTitle: 'Kvartirani umumiy tozalash',
          categoryTitle: 'Tozalash xizmati',
          category: _cleaning,
          serviceId: 526,
          date: _day(-5, 10),
          duration: '3 soat',
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          price: 780000,
          master: const MyOrderMaster(
            id: 503,
            name: 'Dilnoza Ergasheva',
            rating: 4.9,
            specialty: 'Tozalash',
            phone: '+998977778899',
          ),
        ),
        MyOrderEntity(
          number: 'JB-20388',
          status: MyOrderStatus.completed,
          serviceTitle: 'Kran almashtirish',
          categoryTitle: 'Santexnik xizmati',
          category: _plumbing,
          serviceId: 4128,
          date: _day(-9, 15, 30),
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          price: 150000,
          master: const MyOrderMaster(
            id: 361,
            name: 'Akmal Karimov',
            rating: 4.9,
            specialty: 'Santexnik',
            phone: '+998958893696',
          ),
          myRating: 5,
        ),
        MyOrderEntity(
          number: 'JB-20351',
          status: MyOrderStatus.completed,
          serviceTitle: "Xonani bo'yash",
          categoryTitle: "Bo'yoqchi xizmati",
          category: _repair,
          serviceId: 6102,
          date: _day(-13, 9),
          duration: '2 kun',
          addressTitle: 'Onamning uyi',
          address: 'Yunusobod, 4-kvartal, 17-uy',
          fullAddress: 'Yunusobod tumani, 4-kvartal, 17-uy, 12-xonadon',
          phone: _phone,
          price: 1200000,
          master: const MyOrderMaster(
            id: 620,
            name: "Ulug'bek Toshmatov",
            rating: 4.7,
            specialty: "Bo'yoqchi",
            phone: '+998944443322',
          ),
          myRating: 5,
        ),
        // Dizayn 5.10 / 5.11: mutaxassis bekor qilgan buyurtma.
        MyOrderEntity(
          number: 'JB-20463',
          status: MyOrderStatus.cancelled,
          serviceTitle: "Rozetka va kalit o'rnatish",
          categoryTitle: 'Elektrik xizmati',
          category: _electrical,
          serviceId: 1386,
          date: _day(0, 9, 15),
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          price: 60000,
          master: const MyOrderMaster(
            id: 412,
            name: 'Bobur Aliyev',
            rating: 4.9,
            specialty: 'Elektrik',
            phone: '+998901112233',
          ),
          cancellation: MyOrderCancellation(
            byMaster: true,
            comment: "Kerakli kalit va rozetkalar hozir omborda yo'q, 2–3 kun kutish kerak "
                "bo'ladi. Noqulaylik uchun uzr.",
            at: _day(0, 11, 42),
          ),
        ),
        // Dizayn 5.10 / 5.13: mijozning o'zi bekor qilgan buyurtma.
        MyOrderEntity(
          number: 'JB-20452',
          status: MyOrderStatus.cancelled,
          serviceTitle: 'Kran almashtirish',
          categoryTitle: 'Santexnik xizmati',
          category: _plumbing,
          date: _day(-4, 14, 5),
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          price: 80000,
          master: const MyOrderMaster(
            id: 361,
            name: 'Akmal Karimov',
            rating: 4.9,
            specialty: 'Santexnik',
            phone: '+998958893696',
          ),
          cancellation: MyOrderCancellation(
            byMaster: false,
            reason: MyOrderCancelReason.plansChanged,
            comment: "Bugun uyda bo'lmayman, keyinroq qayta buyurtma beraman.",
            at: _day(-4, 14, 20),
          ),
        ),
        MyOrderEntity(
          number: 'JB-20302',
          status: MyOrderStatus.cancelled,
          serviceTitle: 'Konditsioner tozalash',
          categoryTitle: 'Konditsioner mutaxassisi',
          category: _appliances,
          date: _day(-20, 14),
          addressTitle: 'Uy',
          address: "Chilonzor, Bunyodkor ko'chasi, 12-uy",
          fullAddress: "Chilonzor, Bunyodkor ko'chasi, 12-uy, 45-xonadon",
          phone: _phone,
          price: 120000,
          cancellation: MyOrderCancellation(
            byMaster: false,
            reason: MyOrderCancelReason.foundAnother,
            at: _day(-20, 15, 10),
          ),
        ),
      ];
}
