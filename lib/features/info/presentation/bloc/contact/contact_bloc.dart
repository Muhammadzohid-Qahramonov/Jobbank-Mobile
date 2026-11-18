import '../../../../../src.dart';

part 'contact_event.dart';
part 'contact_state.dart';

@injectable
class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final SendContactMessageUseCase _send;

  ContactBloc(this._send) : super(const ContactState()) {
    on<ContactSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ContactSubmitted event,
    Emitter<ContactState> emit,
  ) async {
    if (state.isLoading) return;
    emit(const ContactState(status: RequestStatus.loading));
    final result = await _send(event.params);
    result.fold(
      (failure) => emit(
        ContactState(status: RequestStatus.failure, error: failure.message),
      ),
      (_) => emit(const ContactState(status: RequestStatus.success)),
    );
  }
}
