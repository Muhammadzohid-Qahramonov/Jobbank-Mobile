import '../../../../src.dart';

/// Xabar turi: mijoz (men), usta yoki tizim xabari ("Ish boshlandi · 15:35").
enum ChatMessageKind { me, master, system }

/// Chatga biriktirilgan rasm yoki video (dizayn 5.9b / 5.9c).
class ChatAttachment extends Equatable {
  /// Fayl yo'li (qurilmada), `assets/...` (statik) yoki URL.
  final String path;
  final bool isVideo;

  /// Video davomiyligi (ma'lum bo'lsa).
  final Duration? duration;

  /// Video muqovasi (serverdan `thumbnail_url`).
  final String? thumbnail;

  const ChatAttachment({
    required this.path,
    this.isVideo = false,
    this.duration,
    this.thumbnail,
  });

  bool get isAsset => path.startsWith('assets/');
  bool get isNetwork => path.startsWith('http');

  /// "0:24".
  String? get durationLabel {
    final d = duration;
    if (d == null) return null;
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [path, isVideo, duration, thumbnail];
}

/// Yuborish holati (faqat o'zimizning xabarlar).
enum ChatSendStatus { sent, sending, failed }

/// Chatdagi bitta xabar (dizayn 5.9).
class ChatMessageEntity extends Equatable {
  final String id;
  final ChatMessageKind kind;
  final String text;
  final DateTime sentAt;

  /// Rasm/video (ko'pi bilan 3 ta).
  final List<ChatAttachment> attachments;

  /// Qarshi tomon o'qidimi (`is_read`) — "✓✓".
  final bool isRead;

  /// Yuborilmoqda / xato (serverga yetmagan xabar, `local-` ID bilan).
  final ChatSendStatus sendStatus;

  /// Ilova bergan ID (`client_id`) — vaqtinchalik xabarni server xabari bilan
  /// aniq almashtirish uchun.
  final String? clientId;

  const ChatMessageEntity({
    required this.id,
    required this.kind,
    required this.text,
    required this.sentAt,
    this.attachments = const [],
    this.isRead = false,
    this.sendStatus = ChatSendStatus.sent,
    this.clientId,
  });

  bool get isLocal => id.startsWith('local-');

  ChatMessageEntity copyWith({bool? isRead, ChatSendStatus? sendStatus}) => ChatMessageEntity(
        id: id,
        kind: kind,
        text: text,
        sentAt: sentAt,
        attachments: attachments,
        isRead: isRead ?? this.isRead,
        sendStatus: sendStatus ?? this.sendStatus,
        clientId: clientId,
      );

  @override
  List<Object?> get props => [id, kind, text, sentAt, attachments, isRead, sendStatus, clientId];
}

/// Real vaqt hodisasi: yangi xabar yoki "o'qildi".
/// Xabarlar sahifasi: `GET /user/orders/{id}/messages` (yangidan eskiga,
/// `before_id` kursori bilan). [messages] — eskidan yangiga tartiblangan.
class ChatMessagesPage extends Equatable {
  final List<ChatMessageEntity> messages;

  /// Bundan eskiroq xabarlar bormi (serverning `has_more` i).
  final bool hasMore;

  const ChatMessagesPage({required this.messages, required this.hasMore});

  @override
  List<Object?> get props => [messages, hasMore];
}

sealed class ChatLiveEvent {
  const ChatLiveEvent();
}

class ChatLiveMessage extends ChatLiveEvent {
  final ChatMessageEntity message;

  const ChatLiveMessage(this.message);
}

/// Qarshi tomon `lastReadId` gacha bo'lgan xabarlarimizni o'qidi.
class ChatLiveRead extends ChatLiveEvent {
  final int lastReadId;

  const ChatLiveRead(this.lastReadId);
}

/// "Xabarlar" ro'yxatidagi suhbat (dizayn 5.8) — har bir buyurtma bo'yicha
/// biriktirilgan usta bilan alohida chat.
class ChatThreadEntity extends Equatable {
  /// Buyurtma raqami — chat identifikatori, masalan `JB-20482`.
  final String orderNumber;
  final String serviceTitle;
  final MyOrderStatus status;
  final String masterName;

  /// Usta profili uchun (chat sarlavhasi bosilganda).
  final int? masterId;

  /// Usta avatari (to'liq URL, `peer.avatar`); bo'lmasa — bosh harflar.
  final String? masterAvatar;
  final String masterPhone;
  final String specialty;
  final bool verified;
  final String lastMessage;
  final bool lastFromMe;

  /// So'nggi xabar ID si (serverdagi) — "o'qildi" hodisasini solishtirish uchun.
  final int? lastMessageId;

  /// So'nggi xabarimizni usta o'qidimi — ro'yxatda "✓✓".
  final bool lastRead;

  /// So'nggi xabardagi rasm va videolar soni (ro'yxatda "2 ta rasm, 1 ta video").
  final int lastPhotos;
  final int lastVideos;
  final DateTime lastAt;
  final int unread;

  const ChatThreadEntity({
    required this.orderNumber,
    required this.serviceTitle,
    required this.status,
    required this.masterName,
    this.masterId,
    this.masterAvatar,
    this.masterPhone = '',
    this.specialty = '',
    this.verified = true,
    this.lastMessage = '',
    this.lastFromMe = false,
    this.lastMessageId,
    this.lastRead = false,
    this.lastPhotos = 0,
    this.lastVideos = 0,
    required this.lastAt,
    this.unread = 0,
  });

  bool get lastHasMedia => lastPhotos + lastVideos > 0;

  /// So'nggi xabar bizniki va hali o'qilmagan — "o'qildi"ni kutyapmiz.
  bool get awaitingRead => lastFromMe && !lastRead && lastMessageId != null;

  /// "Akmal Karimov" → "AK".
  String get initials {
    final parts = masterName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  ChatThreadEntity copyWith({
    String? lastMessage,
    bool? lastFromMe,
    bool? lastRead,
    int? lastPhotos,
    int? lastVideos,
    DateTime? lastAt,
    int? unread,
  }) {
    return ChatThreadEntity(
      orderNumber: orderNumber,
      serviceTitle: serviceTitle,
      status: status,
      masterName: masterName,
      masterId: masterId,
      masterAvatar: masterAvatar,
      masterPhone: masterPhone,
      specialty: specialty,
      verified: verified,
      lastMessage: lastMessage ?? this.lastMessage,
      lastFromMe: lastFromMe ?? this.lastFromMe,
      lastMessageId: lastMessageId,
      lastRead: lastRead ?? this.lastRead,
      lastPhotos: lastPhotos ?? this.lastPhotos,
      lastVideos: lastVideos ?? this.lastVideos,
      lastAt: lastAt ?? this.lastAt,
      unread: unread ?? this.unread,
    );
  }

  @override
  List<Object?> get props => [
        orderNumber,
        serviceTitle,
        status,
        masterName,
        masterId,
        masterAvatar,
        masterPhone,
        specialty,
        verified,
        lastMessage,
        lastFromMe,
        lastMessageId,
        lastRead,
        lastPhotos,
        lastVideos,
        lastAt,
        unread,
      ];
}
