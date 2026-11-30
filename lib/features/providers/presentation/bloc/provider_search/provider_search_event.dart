part of 'provider_search_bloc.dart';

sealed class ProviderSearchEvent extends Equatable {
  const ProviderSearchEvent();

  @override
  List<Object?> get props => [];
}

class ProviderSearchRequested extends ProviderSearchEvent {
  final String keywords;

  /// Pastga tortib yangilash: natijalar yangisi kelguncha ko'rinib turadi
  /// va tugaganda shu bildiriladi ([refreshAndWait]).
  final Completer<void>? done;

  const ProviderSearchRequested(this.keywords, {this.done});

  @override
  List<Object?> get props => [keywords];
}
