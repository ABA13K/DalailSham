import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/service_chat_message.dart';
import '../../domain/usecases/get_vendor_service_chat_messages.dart';
import '../../domain/usecases/send_vendor_service_chat_message.dart';

enum VendorServiceChatStatus { initial, loading, ready, failure }

class VendorServiceChatState extends Equatable {
  const VendorServiceChatState({
    this.status = VendorServiceChatStatus.initial,
    this.messages = const [],
    this.isSending = false,
    this.failure,
  });

  final VendorServiceChatStatus status;
  final List<ServiceChatMessage> messages;
  final bool isSending;
  final Failure? failure;

  VendorServiceChatState copyWith({
    VendorServiceChatStatus? status,
    List<ServiceChatMessage>? messages,
    bool? isSending,
    Failure? failure,
  }) => VendorServiceChatState(
    status: status ?? this.status,
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, messages, isSending, failure];
}

/// Holds the lines of one vendor chat thread and sends new ones into it.
///
/// While the thread is open it polls the endpoint so a reader's reply appears
/// without a manual refresh.
class VendorServiceChatCubit extends Cubit<VendorServiceChatState> {
  VendorServiceChatCubit({
    required GetVendorServiceChatMessages getMessages,
    required SendVendorServiceChatMessage sendMessage,
    required this.conversationId,
  }) : _getMessages = getMessages,
       _sendMessage = sendMessage,
       super(const VendorServiceChatState());

  static const _pollInterval = Duration(seconds: 2);
  static const _perPage = 20;

  final GetVendorServiceChatMessages _getMessages;
  final SendVendorServiceChatMessage _sendMessage;
  final int conversationId;
  Timer? _pollTimer;

  Future<void> load() async {
    emit(const VendorServiceChatState(status: VendorServiceChatStatus.loading));
    final result = await _getMessages(
      VendorServiceChatMessagesParams(
        conversationId: conversationId,
        page: 1,
        perPage: _perPage,
      ),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        VendorServiceChatState(
          status: VendorServiceChatStatus.failure,
          failure: failure,
        ),
      ),
      (messages) {
        emit(
          VendorServiceChatState(
            status: VendorServiceChatStatus.ready,
            messages: messages,
          ),
        );
        _startPolling();
      },
    );
  }

  /// Re-reads the thread without a loading flash.
  Future<void> refresh() async {
    if (state.status != VendorServiceChatStatus.ready) return;
    final result = await _getMessages(
      VendorServiceChatMessagesParams(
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
      SendVendorServiceChatMessageParams(
        conversationId: conversationId,
        text: trimmed,
      ),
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
