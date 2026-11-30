part of 'service_detail_bloc.dart';

sealed class ServiceDetailEvent extends Equatable {
  const ServiceDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Tafsilot sahifasi ochilganda — o'xshash xizmatlarni yuklaydi.
class ServiceDetailStarted extends ServiceDetailEvent {
  final ServiceEntity service;

  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const ServiceDetailStarted(this.service, {this.done});

  @override
  List<Object?> get props => [service];
}
