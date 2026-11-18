part of 'provider_profile_bloc.dart';

sealed class ProviderProfileEvent extends Equatable {
  const ProviderProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProviderProfileRequested extends ProviderProfileEvent {
  final int providerId;

  const ProviderProfileRequested(this.providerId);

  @override
  List<Object?> get props => [providerId];
}
