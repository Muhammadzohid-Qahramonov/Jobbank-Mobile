import '../../../../src.dart';

abstract interface class MyOrdersRemoteDataSource {
  Future<List<MyOrderEntity>> getOrders();

  /// Bitta buyurtmaning to'liq ma'lumoti (baho, to'liq manzil).
  Future<MyOrderEntity> getOrder(String number);

  Future<MyOrderEntity> cancel(CancelMyOrderParams params);

  Future<MyOrderEntity> rate(
    String number,
    int rating, {
    String comment = '',
    List<String> photos = const [],
    List<String> tags = const [],
  });

  Future<MyOrderEntity> add(MyOrderEntity order);
}

/// "Buyurtmalarim" — mobil API (`/api/mobile/v1/user/orders`, Bearer token).
///
/// * Kirgan foydalanuvchi: buyurtmalar, tafsilot va baho serverdan.
/// * Mehmon: server ro'yxati yo'q — faqat shu sessiyada berilgan buyurtmalar
///   ([add]) ko'rinadi.
/// * Bekor qilish: `POST /user/orders/{id}/cancel {reason, comment}`.
/// * Baho: `POST /user/reviews` (rasm / teg bo'lsa multipart).
@LazySingleton(as: MyOrdersRemoteDataSource)
class MyOrdersRemoteDataSourceImpl implements MyOrdersRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;

  MyOrdersRemoteDataSourceImpl(this._dio, this._tokens);

  /// Sahifalash: bir so'rovda 50 ta, ko'pi bilan 10 sahifa.
  static const int _perPage = 50;
  static const int _maxPages = 10;

  /// Shu sessiyada ilovadan berilgan buyurtmalar (buyurtma berish hali
  /// serverga ulanmagan) va statik o'zgarishlar.
  final List<MyOrderEntity> _session = [];

  List<MyOrderEntity> _withSession(List<MyOrderEntity> server) => [
        for (final o in _session)
          if (!server.any((s) => s.number == o.number)) o,
        ...server,
      ];

  @override
  Future<List<MyOrderEntity>> getOrders() async {
    if (!await _tokens.hasToken()) return List.unmodifiable(_session);
    return dioGuard(() async {
      final orders = <MyOrderEntity>[];
      for (var page = 1; page <= _maxPages; page++) {
        final response = await _dio.get(
          ApiConst.userOrders,
          queryParameters: {'status': 'all', 'per_page': _perPage, 'page': page},
        );
        final data = _data(response.data);
        for (final item in jsonList(data['orders'])) {
          orders.add(MyOrderApiMapper.fromJson(jsonMap(item)));
        }
        final pagination = jsonMap(data['pagination']);
        if (jsonInt(pagination['current_page'], page) >= jsonInt(pagination['last_page'], 1)) {
          break;
        }
      }
      return List.unmodifiable(_withSession(orders));
    });
  }

  @override
  Future<MyOrderEntity> getOrder(String number) {
    final id = MyOrderApiMapper.idOf(number);
    if (id == null) {
      return Future.error(ServerException(AppErrors.orderNotFound, statusCode: 404));
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.userOrder(id));
      return MyOrderApiMapper.fromJson(jsonMap(_data(response.data)['order']));
    });
  }

  @override
  Future<MyOrderEntity> cancel(CancelMyOrderParams params) {
    final id = MyOrderApiMapper.idOf(params.number);
    if (id == null) {
      return Future.error(ServerException(AppErrors.orderNotFound, statusCode: 404));
    }
    // `POST /user/orders/{id}/cancel {reason, comment}` — faqat `pending`,
    // `accepted`, `in_conversation` holatlarida (aks holda 409).
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.userOrderCancel(id),
        data: {
          'reason': MyOrderApiMapper.reasonKey(params.reason),
          if (params.comment.trim().isNotEmpty) 'comment': params.comment.trim(),
        },
      );
      _data(response.data);
      return getOrder(params.number);
    });
  }

  @override
  Future<MyOrderEntity> rate(
    String number,
    int rating, {
    String comment = '',
    List<String> photos = const [],
    List<String> tags = const [],
  }) {
    final id = MyOrderApiMapper.idOf(number);
    if (id == null) {
      return Future.error(ServerException(AppErrors.orderNotFound, statusCode: 404));
    }
    // Rasm yoki teg bo'lsa — multipart (`images[]` ≤ 5, `tags[]`), aks holda JSON.
    return dioGuard(() async {
      final Object data;
      if (photos.isEmpty && tags.isEmpty) {
        data = {
          'order_id': id,
          'rating': rating,
          if (comment.trim().isNotEmpty) 'comment': comment.trim(),
        };
      } else {
        data = FormData.fromMap({
          'order_id': id,
          'rating': rating,
          if (comment.trim().isNotEmpty) 'comment': comment.trim(),
          // multiCompatible: `tags[]=…&tags[]=…`, `images[]` — fayllar.
          'tags': tags,
          'images': [
            for (final path in photos.take(5))
              await MultipartFile.fromFile(path, filename: path.split('/').last),
          ],
        }, ListFormat.multiCompatible);
      }
      final response = await _dio.post(ApiConst.userReviews, data: data);
      _data(response.data);
      try {
        return await getOrder(number);
      } catch (_) {
        final current = (await getOrders()).where((o) => o.number == number);
        if (current.isEmpty) rethrow;
        return current.first.copyWith(myRating: rating, canReview: false);
      }
    });
  }

  @override
  Future<MyOrderEntity> add(MyOrderEntity order) async {
    // Kirgan foydalanuvchining buyurtmasi serverda yaratilgan — ro'yxat
    // qayta yuklanadi (MyOrdersBloc), sessiyada saqlash shart emas.
    if (await _tokens.hasToken()) return order;
    _session.removeWhere((o) => o.number == order.number);
    _session.insert(0, order);
    return order;
  }

  Map<String, dynamic> _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return jsonMap(map['data']);
  }
}

/// Mobil API buyurtmasini ilova modeliga o'giradi.
///
/// Holatlar: `pending` → Qabul qilindi (tasdiq kutilmoqda) · `accepted`,
/// `in_conversation` → Mutaxassis biriktirildi · `on_the_way` → Ish boshlandi ·
/// `done` → Bajarildi · `rejected` (usta rad etdi), `canceled` → Bekor qilingan.
abstract final class MyOrderApiMapper {
  static String numberOf(int id) => 'JB-$id';

  static int? idOf(String number) => int.tryParse(number.replaceAll(RegExp(r'\D'), ''));

  static MyOrderStatus statusOf(String status) => switch (status) {
        'pending' => MyOrderStatus.accepted,
        'accepted' || 'in_conversation' => MyOrderStatus.assigned,
        'on_the_way' => MyOrderStatus.inProgress,
        'done' => MyOrderStatus.completed,
        _ => MyOrderStatus.cancelled,
      };

  static String reasonKey(MyOrderCancelReason reason) => switch (reason) {
        MyOrderCancelReason.masterLate => 'master_late',
        MyOrderCancelReason.foundAnother => 'found_another',
        MyOrderCancelReason.wrongOrder => 'wrong_order',
        MyOrderCancelReason.plansChanged => 'plans_changed',
        MyOrderCancelReason.other => 'other',
      };

  static MyOrderCancelReason? reasonOf(String? key) => switch (key) {
        'master_late' => MyOrderCancelReason.masterLate,
        'found_another' => MyOrderCancelReason.foundAnother,
        'wrong_order' => MyOrderCancelReason.wrongOrder,
        'plans_changed' => MyOrderCancelReason.plansChanged,
        'other' => MyOrderCancelReason.other,
        _ => null,
      };

  /// Buyurtma qabul qilinguncha usta telefoni yashirin (`90 *** ** 12`) —
  /// bunday raqamga qo'ng'iroq qilib bo'lmaydi.
  static String _phoneOf(dynamic value) {
    final phone = jsonString(value);
    return phone.contains('*') ? '' : phone;
  }

  static MyOrderEntity fromJson(Map<String, dynamic> json) {
    final id = jsonInt(json['id']);
    final rawStatus = jsonString(json['status']);
    final status = statusOf(rawStatus);
    final service = jsonMap(json['service']);
    final category = jsonMap(json['category']);
    final provider = jsonMap(json['provider']);
    final review = jsonMap(json['review']);
    final updatedAt = jsonDate(json['updated_at']) ?? DateTime.now();
    final address = jsonString(json['address']);
    final lang = AppLocale.current;

    String placeName(dynamic value) {
      final map = jsonMap(value);
      return jsonString(map['name_$lang'] ?? map['name_uz'] ?? map['name']);
    }

    // Manzil matnida tuman / viloyat allaqachon bo'lsa takrorlanmaydi
    // ("Toshkent shahri, Uchtepa, Uchtepa tumani, Toshkent shahri" bo'lmasin).
    final parts = <String>[if (address.trim().isNotEmpty) address.trim()];
    for (final place in [placeName(json['district']), placeName(json['region'])]) {
      final name = place.trim();
      if (name.isEmpty) continue;
      final key = name.split(' ').first.toLowerCase();
      if (parts.any((p) => p.toLowerCase().contains(key))) continue;
      parts.add(name);
    }
    final fullAddress = parts.join(', ');

    // Yakuniy narx (usta belgilagan) bo'lsa — shu, aks holda xizmat narxi.
    final price = jsonDoubleOrNull(json['final_price']) ??
        jsonDoubleOrNull(service['price']) ??
        jsonDoubleOrNull(json['price_range']);
    final canceledBy = jsonStringOrNull(json['canceled_by']);
    // Mutaxassis profilini ochish uchun (u xizmat orqali olinadi).
    ProviderServicesIndex.addRef(jsonInt(provider['id']), jsonInt(service['id']));
    final type = jsonString(json['type']);

    return MyOrderEntity(
      serverStatus: rawStatus,
      priceRange: jsonString(json['price_range']).trim(),
      id: id,
      number: numberOf(id),
      status: status,
      serviceTitle: jsonString(service['title'] ?? service['title_uz']),
      categoryTitle: jsonString(category['title'] ?? category['title_uz']),
      category: category.isEmpty
          ? null
          : CategoryModel.fromJson({
              'id': category['id'],
              'title_uz': category['title'] ?? category['title_uz'],
              'slug': category['slug'],
            }),
      serviceId: jsonIntOrNull(service['id']),
      isQuick: type.isNotEmpty && type != 'service',
      date: jsonDate(json['preferred_date']) ??
          jsonDate(json['order_date']) ??
          jsonDate(json['created_at']),
      startedAt: jsonDate(json['on_the_way_at']) ?? _historyAt(json, 'on_the_way'),
      address: address,
      fullAddress: fullAddress.isEmpty ? address : fullAddress,
      phone: jsonString(json['additional_phone']),
      comment: jsonString(json['notes']),
      price: price?.round() ?? 0,
      callFee: jsonDoubleOrNull(json['call_fee'])?.round() ?? 0,
      master: provider.isEmpty
          ? null
          : MyOrderMaster(
              id: jsonIntOrNull(provider['id']),
              name: jsonString(provider['full_name']),
              phone: _phoneOf(provider['phone']),
              rating: jsonDoubleOrNull(provider['average_rating']) ?? 0,
              specialty: jsonString(
                provider['profession'] ?? category['title'] ?? category['title_uz'],
              ),
              verified: jsonBool(provider['is_verified'], true),
            ),
      myRating: review.isEmpty ? null : jsonIntOrNull(review['rating']),
      reviewed: jsonBool(json['has_review']) || review.isNotEmpty,
      canReview: jsonBool(json['can_review'], status == MyOrderStatus.completed),
      cancellation: status == MyOrderStatus.cancelled
          ? MyOrderCancellation(
              // `canceled_by`: client | provider | admin.
              // Tizim (`admin`) bekor qilsa ham mijoz uchun "boshqa usta topish".
              byMaster: canceledBy == null
                  ? rawStatus == 'rejected'
                  : canceledBy == 'provider' || canceledBy == 'admin',
              reason: reasonOf(jsonStringOrNull(json['cancel_reason'])),
              comment: jsonString(json['cancel_comment']),
              at: jsonDate(json['canceled_at']) ?? updatedAt,
              bySystem: canceledBy == 'admin',
              code: jsonStringOrNull(json['cancel_reason']),
            )
          : null,
      updatedAt: jsonDate(json['updated_at']) ?? jsonDate(json['created_at']),
    );
  }

  /// `status_history [{status, at}]` dan berilgan holat vaqti.
  static DateTime? _historyAt(Map<String, dynamic> json, String status) {
    for (final item in jsonList(json['status_history'])) {
      final map = jsonMap(item);
      if (jsonString(map['status']) == status) return jsonDate(map['at']);
    }
    return null;
  }
}
