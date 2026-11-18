import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ContactRepository)
class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource _remote;

  ContactRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, Unit>> sendMessage(ContactMessageParams params) {
    return safeCall(() async {
      await _remote.sendMessage(params);
      return unit;
    });
  }
}
