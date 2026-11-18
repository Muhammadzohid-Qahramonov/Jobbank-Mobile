import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class AssistantRepository {
  /// Foydalanuvchi xabariga javob.
  Future<Either<Failure, AssistantMessage>> reply(AssistantQuery query);
}
