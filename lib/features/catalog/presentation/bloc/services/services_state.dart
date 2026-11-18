part of 'services_bloc.dart';

enum ServicesStatus { initial, loading, success, failure }

class ServicesState extends Equatable {
  final ServicesStatus status;
  final List<ServiceEntity> services;
  final bool hasMore;

  /// Server bergan jami xizmatlar soni (paginatsiyadan qat'i nazar).
  final int totalCount;
  final int page;
  final bool loadingMore;

  /// Keyingi sahifani yuklab bo'lmadi (ro'yxat pastida "Qayta urinish").
  final bool loadMoreFailed;
  final int? categoryId;
  final String? keywords;
  final ServiceFilter filter;
  final String? error;

  const ServicesState({
    this.status = ServicesStatus.initial,
    this.services = const [],
    this.hasMore = false,
    this.totalCount = 0,
    this.page = 1,
    this.loadingMore = false,
    this.loadMoreFailed = false,
    this.categoryId,
    this.keywords,
    this.filter = ServiceFilter.empty,
    this.error,
  });

  ServicesState copyWith({
    ServicesStatus? status,
    List<ServiceEntity>? services,
    bool? hasMore,
    int? totalCount,
    int? page,
    bool? loadingMore,
    bool? loadMoreFailed,
    int? categoryId,
    String? keywords,
    ServiceFilter? filter,
    String? error,
  }) {
    return ServicesState(
      status: status ?? this.status,
      services: services ?? this.services,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      loadingMore: loadingMore ?? this.loadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      categoryId: categoryId ?? this.categoryId,
      keywords: keywords ?? this.keywords,
      filter: filter ?? this.filter,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        services,
        hasMore,
        totalCount,
        page,
        loadingMore,
        loadMoreFailed,
        categoryId,
        keywords,
        filter,
        error,
      ];
}
