import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class ChatRepository {
  /// Mijozning barcha suhbatlari (so'nggisi birinchi).
  Future<Either<Failure, List<ChatThreadEntity>>> getThreads();

  /// Suhbat xabarlari (eskisi birinchi). Ochilganda o'qilgan hisoblanadi.
  Future<Either<Failure, List<ChatMessageEntity>>> getMessages(String orderNumber);

  Future<Either<Failure, ChatMessageEntity>> sendMessage(SendChatMessageParams params);

  /// Real vaqtda kelgan xabarlar (ulanish bo'lmasa — bo'sh oqim).
  Stream<ChatLiveEvent> watchMessages(String orderNumber);

  /// `beforeId` dan eskiroq xabarlar (eskisi birinchi).
  Future<Either<Failure, List<ChatMessageEntity>>> getOlderMessages(String orderNumber, int beforeId);

  /// Suhbatlar ro'yxati o'zgarganda signal (real vaqt).
  Stream<void> watchThreads();
}
