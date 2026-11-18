part of 'contact_bloc.dart';

class ContactState extends Equatable {
  final RequestStatus status;
  final String? error;

  const ContactState({this.status = RequestStatus.initial, this.error});

  bool get isLoading => status == RequestStatus.loading;

  @override
  List<Object?> get props => [status, error];
}
