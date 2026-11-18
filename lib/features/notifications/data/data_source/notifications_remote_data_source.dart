import '../../../../src.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();

  Future<void> markAllRead();
}

@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  NotificationsRemoteDataSourceImpl(this._dio);

  /// Statik rejimda o'qilganlik holati (ilova qayta ochilguncha saqlanadi).
  bool _allRead = false;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.notifications);
    //   final data = response.data;
    //   if (data is! List) return <NotificationModel>[];
    //   return data
    //       .whereType<Map>()
    //       .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
    //       .toList();
    // });

    // STATIK:
    await StaticMode.delay();
    final now = DateTime.now();
    String ago(Duration d) => now.subtract(d).toIso8601String();
    DateTime at(int daysAgo, int hour, int minute) {
      final d = now.subtract(Duration(days: daysAgo));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    // Dizayn 1.5 bilan bir xil.
    return [
      {
        'id': 8,
        'type': 'order',
        'kind': 'order_cancelled',
        'order_number': 'JB-20463',
        'title_uz': 'Buyurtma bekor qilindi',
        'title_ru': 'Заказ отменён',
        'title_en': 'Order cancelled',
        'body_uz':
            "Bobur Aliyev #JB-20463 buyurtmani bekor qildi: «Kerakli kalit va rozetkalar hozir omborda yo'q…»",
        'body_ru':
            'Бобур Алиев отменил заказ #JB-20463: «Нужных выключателей и розеток сейчас нет на складе…»',
        'body_en':
            'Bobur Aliyev cancelled order #JB-20463: "The required switches and sockets are out of stock…"',
        'created_at': ago(const Duration(seconds: 10)),
        'is_read': _allRead,
      },
      {
        'id': 7,
        'type': 'order',
        'kind': 'master_assigned',
        'order_number': 'JB-20471',
        'title_uz': 'Ish boshlandi',
        'title_ru': 'Работа начата',
        'title_en': 'Work started',
        'body_uz': "Jamshid Rahimov #JB-20471 buyurtmangiz bo'yicha ishni boshladi",
        'body_ru': 'Джамшид Рахимов начал работу по заказу #JB-20471',
        'body_en': 'Jamshid Rahimov started work on your order #JB-20471',
        'master': {
          'name': 'Jamshid Rahimov',
          'rating': 4.9,
          'specialty': 'Maishiy texnika',
          'phone': '+998935556677',
        },
        'created_at': ago(const Duration(seconds: 20)),
        'is_read': _allRead,
      },
      {
        'id': 6,
        'type': 'order',
        'kind': 'rate_request',
        'order_number': 'JB-20410',
        'title_uz': 'Buyurtma bajarildi — ishni baholang',
        'title_ru': 'Заказ выполнен — оцените работу',
        'title_en': 'Order completed — rate the job',
        'body_uz':
            "Akmal Karimov «Ariston suv isitgichini o'rnatish» buyurtmasini yakunladi. Xizmat sizga yoqdimi?",
        'body_ru':
            'Акмал Каримов завершил заказ «Установка водонагревателя Ariston». Понравилась услуга?',
        'body_en':
            'Akmal Karimov completed the "Ariston water heater installation" order. Did you like it?',
        'created_at': ago(const Duration(minutes: 5)),
        'is_read': _allRead,
      },
      {
        'id': 5,
        'type': 'order',
        'kind': 'master_assigned',
        'order_number': 'JB-20476',
        'title_uz': 'Mutaxassis biriktirildi',
        'title_ru': 'Мастер назначен',
        'title_en': 'Specialist assigned',
        'body_uz':
            "Buyurtma #JB-20476 ga mutaxassis biriktirildi. U tez orada siz bilan bog'lanadi.",
        'body_ru': 'К заказу #JB-20476 назначен мастер. Он скоро свяжется с вами.',
        'body_en': 'A specialist was assigned to order #JB-20476. They will contact you soon.',
        'master': {
          'name': 'Bobur Aliyev',
          'rating': 4.8,
          'specialty': 'Elektrik',
          'phone': '+998901112233',
        },
        'created_at': ago(const Duration(minutes: 12)),
        'is_read': _allRead,
      },
      {
        'id': 4,
        'type': 'order',
        'kind': 'order_completed',
        'order_number': 'JB-20410',
        'rating': 5,
        'title_uz': 'Buyurtma bajarildi',
        'title_ru': 'Заказ выполнен',
        'title_en': 'Order completed',
        'body_uz': '«Kvartirani umumiy tozalash» — Dilnoza Ergasheva. Siz baho berdingiz:',
        'body_ru': '«Генеральная уборка квартиры» — Дилноза Эргашева. Ваша оценка:',
        'body_en': '"General apartment cleaning" — Dilnoza Ergasheva. Your rating:',
        'created_at': at(1, 18, 40).toIso8601String(),
        'is_read': true,
      },
      {
        'id': 3,
        'type': 'order',
        'kind': 'master_assigned',
        'order_number': 'JB-20410',
        'title_uz': 'Mutaxassis biriktirildi',
        'title_ru': 'Мастер назначен',
        'title_en': 'Specialist assigned',
        'body_uz': 'Buyurtma #JB-20410 ga Dilnoza Ergasheva biriktirildi.',
        'body_ru': 'К заказу #JB-20410 назначена Дилноза Эргашева.',
        'body_en': 'Dilnoza Ergasheva was assigned to order #JB-20410.',
        'created_at': at(1, 9, 12).toIso8601String(),
        'is_read': true,
      },
      {
        'id': 2,
        'type': 'order',
        'kind': 'order_completed',
        'order_number': 'JB-20388',
        'title_uz': 'Buyurtma bajarildi',
        'title_ru': 'Заказ выполнен',
        'title_en': 'Order completed',
        'body_uz': '«Kran almashtirish» — Akmal Karimov. Bahoingiz uchun rahmat!',
        'body_ru': '«Замена крана» — Акмал Каримов. Спасибо за оценку!',
        'body_en': '"Tap replacement" — Akmal Karimov. Thanks for your rating!',
        'created_at': at(5, 16, 0).toIso8601String(),
        'is_read': true,
      },
    ].map(NotificationModel.fromJson).toList();
  }

  @override
  Future<void> markAllRead() async {
    // API: await dioGuard(() => _dio.post(ApiConst.notificationsReadAll));

    // STATIK:
    _allRead = true;
  }
}
