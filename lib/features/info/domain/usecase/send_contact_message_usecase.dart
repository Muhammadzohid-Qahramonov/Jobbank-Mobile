import '../../../../src2.dart';
import '../../../../src.dart';

class ContactMessageParams extends Equatable {
  final String name;

  /// "+998901234567" yoki bo'sh (ixtiyoriy maydon).
  final String phone;
  final String message;

  const ContactMessageParams({
    required this.name,
    required this.phone,
    required this.message,
  });

  @override
  List<Object?> get props => [name, phone, message];
}

@lazySingleton
class SendContactMessageUseCase extends BaseUseCase<Unit, ContactMessageParams> {
  final ContactRepository _repository;

  SendContactMessageUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(ContactMessageParams params) {
    return _repository.sendMessage(params);
  }
}
