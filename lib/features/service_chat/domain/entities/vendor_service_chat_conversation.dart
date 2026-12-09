import 'package:equatable/equatable.dart';

/// One chat thread in the signed-in vendor's inbox, with the customer who
/// started it.
class VendorServiceChatConversation extends Equatable {
  const VendorServiceChatConversation({
    required this.id,
    required this.userName,
    this.userAvatar,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  final int id;

  /// The customer's name, shown as the thread title.
  final String userName;
  final String? userAvatar;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  @override
  List<Object?> get props => [
    id,
    userName,
    userAvatar,
    lastMessage,
    lastMessageAt,
    unreadCount,
  ];
}
