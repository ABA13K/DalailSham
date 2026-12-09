import 'package:equatable/equatable.dart';

import 'embedded_service.dart';

/// What the backend answers when a message is sent: the assistant's reply and
/// any services it recommended in it.
class SendMessageResult extends Equatable {
  const SendMessageResult({required this.reply, this.services = const []});

  final String reply;
  final List<EmbeddedService> services;

  @override
  List<Object?> get props => [reply, services];
}
