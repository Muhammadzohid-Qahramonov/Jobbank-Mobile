import '../../../../src.dart';

/// `/api/services` javobi: xizmatlar ro'yxati + paginatsiya ma'lumoti.
class ServicesResult extends Equatable {
  final List<ServiceEntity> services;
  final int totalCount;
  final bool hasMore;

  const ServicesResult({
    this.services = const [],
    this.totalCount = 0,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [services, totalCount, hasMore];
}
