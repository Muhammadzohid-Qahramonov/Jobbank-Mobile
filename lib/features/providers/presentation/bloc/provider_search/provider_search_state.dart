part of 'provider_search_bloc.dart';

class ProviderSearchState extends Equatable {
  final RequestStatus status;
  final List<ProviderPreviewEntity> items;
  final String keywords;
  final String? error;

  const ProviderSearchState({
    this.status = RequestStatus.initial,
    this.items = const [],
    this.keywords = '',
    this.error,
  });

  ProviderSearchState copyWith({
    RequestStatus? status,
    List<ProviderPreviewEntity>? items,
    String? keywords,
    String? error,
  }) {
    return ProviderSearchState(
      status: status ?? this.status,
      items: items ?? this.items,
      keywords: keywords ?? this.keywords,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, items, keywords, error];
}
