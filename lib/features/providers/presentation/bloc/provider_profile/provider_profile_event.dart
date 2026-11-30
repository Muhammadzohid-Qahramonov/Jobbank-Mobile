part of 'provider_profile_bloc.dart';

sealed class ProviderProfileEvent extends Equatable {
  const ProviderProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProviderProfileRequested extends ProviderProfileEvent {
  final int providerId;

  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const ProviderProfileRequested(this.providerId, {this.done});

  @override
  List<Object?> get props => [providerId];
}
