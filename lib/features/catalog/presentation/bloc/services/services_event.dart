part of 'services_bloc.dart';

sealed class ServicesEvent extends Equatable {
  const ServicesEvent();

  @override
  List<Object?> get props => [];
}

/// Ro'yxatni birinchi marta yuklash (filtr bilan).
class ServicesStarted extends ServicesEvent {
  final int? categoryId;
  final String? keywords;
  final ServiceFilter filter;

  const ServicesStarted({this.categoryId, this.keywords, this.filter = ServiceFilter.empty});

  @override
  List<Object?> get props => [categoryId, keywords, filter];
}

/// Pastga scroll qilinganda keyingi sahifa.
class ServicesNextPageRequested extends ServicesEvent {
  /// Oldingi urinish xato bo'lgan bo'lsa ham qayta so'rash ("Qayta urinish").
  final bool retry;

  const ServicesNextPageRequested({this.retry = false});

  @override
  List<Object?> get props => [retry];
}

/// Pull-to-refresh: joriy filtr bilan birinchi sahifadan qayta yuklash.
class ServicesRefreshed extends ServicesEvent {
  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const ServicesRefreshed({this.done});
}
