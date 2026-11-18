part of 'service_detail_bloc.dart';

sealed class ServiceDetailEvent extends Equatable {
  const ServiceDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Tafsilot sahifasi ochilganda — o'xshash xizmatlarni yuklaydi.
class ServiceDetailStarted extends ServiceDetailEvent {
  final ServiceEntity service;

  const ServiceDetailStarted(this.service);

  @override
  List<Object?> get props => [service];
}
