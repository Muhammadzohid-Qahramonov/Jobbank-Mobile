import '../../../../src.dart';

/// AI yordamchi chatidagi xabar.
class AssistantMessage extends Equatable {
  final String text;
  final bool isUser;

  /// Javobda tavsiya qilingan kategoriya (bosilsa xizmatlar ochiladi).
  final int? categoryId;

  /// Tezkor buyurtmaga yo'naltirish taklifi.
  final bool suggestQuickOrder;

  const AssistantMessage({
    required this.text,
    required this.isUser,
    this.categoryId,
    this.suggestQuickOrder = false,
  });

  const AssistantMessage.user(this.text)
      : isUser = true,
        categoryId = null,
        suggestQuickOrder = false;

  @override
  List<Object?> get props => [text, isUser, categoryId, suggestQuickOrder];
}
