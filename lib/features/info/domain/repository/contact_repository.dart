import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class ContactRepository {
  /// "Biz bilan bog'lanish" formasini yuboradi.
  Future<Either<Failure, Unit>> sendMessage(ContactMessageParams params);
}
