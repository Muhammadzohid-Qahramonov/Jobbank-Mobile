import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: AssistantRepository)
class AssistantRepositoryImpl implements AssistantRepository {
  final AssistantRemoteDataSource _remote;

  AssistantRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, AssistantMessage>> reply(AssistantQuery query) {
    return safeCall(() => _remote.reply(query));
  }
}
