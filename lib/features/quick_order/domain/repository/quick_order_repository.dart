import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class QuickOrderRepository {
  /// `/send-sms` — telefon raqamga tasdiqlash kodi yuboradi.
  Future<Either<Failure, Unit>> sendCode(QuickOrderParams params);

  /// `/verify-sms` — kodni tekshiradi.
  Future<Either<Failure, Unit>> verifyCode(QuickOrderParams params, String code);

  /// `/tezkor/order` — buyurtmani yaratadi.
  Future<Either<Failure, Unit>> submit(QuickOrderParams params);
}
