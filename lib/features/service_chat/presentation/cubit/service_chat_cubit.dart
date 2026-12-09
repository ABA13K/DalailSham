import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/service_chat_message.dart';
import '../../domain/usecases/get_service_chat_messages.dart';
import '../../domain/usecases/send_service_chat_message.dart';

enum ServiceChatStatus { initial, loading, ready, failure }

class ServiceChatState extends Equatable {
  const ServiceChatState({
    this.status = ServiceChatStatus.initial,
    this.messages = const [],
    this.isSending = false,
    this.failure,
  });

  final ServiceChatStatus status;

  /// Newest first, so a `reverse: true` list puts the latest at the bottom.
  final List<ServiceChatMessage> messages;
  final bool isSending;
  final Failure? failure;

  ServiceChatState copyWith({
    ServiceChatStatus? status,
    List<ServiceChatMessage>? messages,
    bool? isSending,
    Failure? failure,
  }) => ServiceChatState(
    status: status ?? this.status,
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, messages, isSending, failure];
}

/// Holds the lines of one service chat room and sends new ones into it.
///
/// While the room is open it polls the endpoint so a reply from the service
/// appears without a manual refresh.
class ServiceChatCubit extends Cubit<ServiceChatState> {
  ServiceChatCubit({
    required GetServiceChatMessages getMessages,
    required SendServiceChatMessage sendMessage,
    required this.conversationId,
  }) : _getMessages = getMessages,
       _sendMessage = sendMessage,
       super(const ServiceChatState());

  static const _pollInterval = Duration(seconds: 2);
  static const _perPage = 20;

  final GetServiceChatMessages _getMessages;
  final SendServiceChatMessage _sendMessage;
  final int conversationId;
  Timer? _pollTimer;

  Future<void> load() async {
    emit(const ServiceChatState(status: ServiceChatStatus.loading));
    final result = await _getMessages(
      ServiceChatMessagesParams(
        conversationId: conversationId,
        page: 1,
        perPage: _perPage,
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(ServiceChatState(status: ServiceChatStatus.failure, failure: failure)),
      (messages) {
        emit(
          ServiceChatState(
            status: ServiceChatStatus.ready,
            messages: messages,
          ),
        );
        _startPolling();
      },
    );
  }

  /// Re-reads the room without a loading flash, so a new line from the other
  /// side shows up on its own.
  Future<void> refresh() async {
    if (state.status != ServiceChatStatus.ready) return;
    final result = await _getMessages(
      ServiceChatMessagesParams(
        conversationId: conversationId,
        page: 1,
        perPage: _perPage,
      ),
    );
    if (isClosed) return;
    result.fold(
      (_) {},
      (messages) => emit(state.copyWith(messages: messages)),
    );
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) => refresh());
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;
    emit(state.copyWith(isSending: true));
    final result = await _sendMessage(
      SendServiceChatMessageParams(conversationId: conversationId, text: trimmed),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isSending: false)),
      (message) => emit(
        state.copyWith(
          isSending: false,
          messages: [message, ...state.messages],
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
