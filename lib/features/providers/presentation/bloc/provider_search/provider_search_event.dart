part of 'provider_search_bloc.dart';

sealed class ProviderSearchEvent extends Equatable {
  const ProviderSearchEvent();

  @override
  List<Object?> get props => [];
}

class ProviderSearchRequested extends ProviderSearchEvent {
  final String keywords;

  const ProviderSearchRequested(this.keywords);

  @override
  List<Object?> get props => [keywords];
}
