part of 'contact_bloc.dart';

sealed class ContactEvent extends Equatable {
  const ContactEvent();

  @override
  List<Object?> get props => [];
}

class ContactSubmitted extends ContactEvent {
  final ContactMessageParams params;

  const ContactSubmitted(this.params);

  @override
  List<Object?> get props => [params];
}
