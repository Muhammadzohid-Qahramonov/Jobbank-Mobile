import '../../../../../src.dart';

/// Tanlangan xizmatlar filtri (masalan usta profilidagi "Xizmatlar" tabi).
class ServiceFilterCubit extends Cubit<ServiceFilter> {
  ServiceFilterCubit([super.initial = ServiceFilter.empty]);

  void set(ServiceFilter filter) => emit(filter);
}
