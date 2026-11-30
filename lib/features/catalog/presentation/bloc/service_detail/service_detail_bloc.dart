import 'dart:async';

import '../../../../../src.dart';

part 'service_detail_event.dart';
part 'service_detail_state.dart';

/// Xizmat tafsiloti (dizayn 2.3): "Ustaning boshqa xizmatlari" va
/// "O'xshash xizmatlar" (shu kategoriyadagi boshqa ustalar xizmatlari).
@injectable
class ServiceDetailBloc extends Bloc<ServiceDetailEvent, ServiceDetailState> {
  static const int _limit = 10;

  final GetServicesUseCase _getServices;
  final GetProviderProfileUseCase _getProfile;
  final GetServiceUseCase _getService;
  final GetServiceReviewsUseCase _getReviews;

  ServiceDetailBloc(this._getServices, this._getProfile, this._getService, this._getReviews)
      : super(const ServiceDetailState()) {
    on<ServiceDetailStarted>((event, emit) async {
      try {
        await _onStarted(event, emit);
      } finally {
        event.done.finish();
      }
    });
  }

  Future<void> _onStarted(
    ServiceDetailStarted event,
    Emitter<ServiceDetailState> emit,
  ) async {
    final service = event.service;
    emit(state.copyWith(status: ServiceDetailStatus.loading));

    final providerId = service.provider?.id;
    // Hammasi parallel: tafsilot (galereya, mavjudlik), sharhlar, o'xshashlar
    // va usta profili.
    final detailFuture = _getService(service.id);
    final reviewsFuture = _getReviews(service.id);
    final similarFuture = _getServices(GetServicesParams(categoryId: service.categoryId));
    // Pastga tortib yangilashda (done) usta profili keshsiz olinadi.
    final profileFuture =
        providerId == null ? null : _getProfile(providerId, force: event.done != null);

    final detail = (await detailFuture).fold((_) => null, (d) => d);
    final reviews = (await reviewsFuture).fold((_) => const <ReviewEntity>[], (r) => r);
    if (detail != null || reviews.isNotEmpty) {
      emit(state.copyWith(detail: detail, serviceReviews: reviews));
    }
    final similarResult = await similarFuture;
    final profileResult = profileFuture == null ? null : await profileFuture;

    final similar = similarResult.fold(
      (_) => <ServiceEntity>[],
      (data) => data.services
          .where((s) => s.id != service.id)
          .where((s) => providerId == null || s.provider?.id != providerId)
          .take(_limit)
          .toList(),
    );
    final others = profileResult == null
        ? const <ServiceEntity>[]
        : profileResult.fold(
            (_) => <ServiceEntity>[],
            (profile) => profile.services
                .where((s) => s.id != service.id)
                .take(_limit)
                .toList(),
          );

    emit(state.copyWith(
      status: similarResult.isLeft() && (profileResult?.isLeft() ?? true)
          ? ServiceDetailStatus.failure
          : ServiceDetailStatus.success,
      similar: similar,
      providerServices: others,
      profile: profileResult?.fold((_) => null, (profile) => profile),
    ));
  }
}
