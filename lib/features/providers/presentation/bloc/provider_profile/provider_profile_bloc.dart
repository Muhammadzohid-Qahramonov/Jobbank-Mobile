import 'dart:async';

import '../../../../../src.dart';

part 'provider_profile_event.dart';
part 'provider_profile_state.dart';

@injectable
class ProviderProfileBloc extends Bloc<ProviderProfileEvent, ProviderProfileState> {
  final GetProviderProfileUseCase _getProfile;

  ProviderProfileBloc(this._getProfile) : super(const ProviderProfileState()) {
    on<ProviderProfileRequested>(_onRequested);
  }

  Future<void> _onRequested(
    ProviderProfileRequested event,
    Emitter<ProviderProfileState> emit,
  ) async {
    if (state.profile == null) emit(state.copyWith(status: RequestStatus.loading));
    try {
      // Pastga tortib yangilashda (done) — keshsiz, serverdan.
      final result = await _getProfile(event.providerId, force: event.done != null);
      result.fold(
        (failure) => emit(state.copyWith(
          status: RequestStatus.failure,
          error: failure.message,
        )),
        (profile) => emit(state.copyWith(
          status: RequestStatus.success,
          profile: profile,
        )),
      );
    } finally {
      event.done.finish();
    }
  }
}
