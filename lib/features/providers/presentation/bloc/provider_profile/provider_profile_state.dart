part of 'provider_profile_bloc.dart';

class ProviderProfileState extends Equatable {
  final RequestStatus status;
  final ProviderProfileEntity? profile;
  final String? error;

  const ProviderProfileState({
    this.status = RequestStatus.initial,
    this.profile,
    this.error,
  });

  ProviderProfileState copyWith({
    RequestStatus? status,
    ProviderProfileEntity? profile,
    String? error,
  }) {
    return ProviderProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, profile, error];
}
