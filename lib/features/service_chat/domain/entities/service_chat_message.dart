import 'package:equatable/equatable.dart';

/// One line inside a service chat room.
class ServiceChatMessage extends Equatable {
  const ServiceChatMessage({
    required this.id,
    required this.isMine,
    required this.content,
    required this.createdAt,
  });

  final int id;

  /// True when the signed-in reader wrote it, false when the service did.
  final bool isMine;
  final String content;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, isMine, content, createdAt];
}
