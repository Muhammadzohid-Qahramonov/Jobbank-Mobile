part of 'service_detail_bloc.dart';

enum ServiceDetailStatus { initial, loading, success, failure }

class ServiceDetailState extends Equatable {
  final ServiceDetailStatus status;

  /// Shu kategoriyadagi boshqa ustalarning xizmatlari.
  final List<ServiceEntity> similar;

  /// Shu ustaning boshqa xizmatlari.
  final List<ServiceEntity> providerServices;

  /// Ustaning profili — baholar xulosasi va sharhlar (dizayn 2.8).
  final ProviderProfileEntity? profile;

  /// To'liq xizmat (`GET /public/services/{id}`): galereya, mavjudlik,
  /// usta statistikasi. Kelguncha ro'yxatdagi nusxa ko'rsatiladi.
  final ServiceEntity? detail;

  /// Shu xizmat sharhlari (`/public/services/{id}/reviews`).
  final List<ReviewEntity> serviceReviews;

  const ServiceDetailState({
    this.status = ServiceDetailStatus.initial,
    this.similar = const [],
    this.providerServices = const [],
    this.profile,
    this.detail,
    this.serviceReviews = const [],
  });

  /// Shu xizmatga yozilgan sharhlar; bo'lmasa — ustaning so'nggi sharhlari.
  List<ReviewEntity> reviewsOf(int serviceId) {
    if (serviceReviews.isNotEmpty) return serviceReviews.take(4).toList();
    final all = profile?.reviews ?? const <ReviewEntity>[];
    final own = all.where((r) => r.serviceId == serviceId).toList();
    return (own.isNotEmpty ? own : all).take(4).toList();
  }

  ServiceDetailState copyWith({
    ServiceDetailStatus? status,
    List<ServiceEntity>? similar,
    List<ServiceEntity>? providerServices,
    ProviderProfileEntity? profile,
    ServiceEntity? detail,
    List<ReviewEntity>? serviceReviews,
  }) {
    return ServiceDetailState(
      status: status ?? this.status,
      similar: similar ?? this.similar,
      providerServices: providerServices ?? this.providerServices,
      profile: profile ?? this.profile,
      detail: detail ?? this.detail,
      serviceReviews: serviceReviews ?? this.serviceReviews,
    );
  }

  @override
  List<Object?> get props =>
      [status, similar, providerServices, profile, detail, serviceReviews];
}
