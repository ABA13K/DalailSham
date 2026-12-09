import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/conversation_message.dart';
import '../../domain/usecases/get_conversation_messages.dart';
import '../../domain/usecases/send_conversation_message.dart';

enum ConversationStatus { initial, loading, ready, failure }

class ConversationState extends Equatable {
  const ConversationState({
    this.status = ConversationStatus.initial,
    this.messages = const [],
    this.isSending = false,
    this.isLoadingMore = false,
    this.streamingMessageId,
    this.failure,
  });

  final ConversationStatus status;

  /// Newest first, so a `reverse: true` list puts the latest at the bottom.
  final List<ConversationMessage> messages;
  final bool isSending;
  final bool isLoadingMore;

  /// The id of the assistant message that should still type itself out; null
  /// once it finished.
  final int? streamingMessageId;
  final Failure? failure;

  ConversationState copyWith({
    ConversationStatus? status,
    List<ConversationMessage>? messages,
    bool? isSending,
    bool? isLoadingMore,
    int? streamingMessageId,
    bool clearStreaming = false,
  }) => ConversationState(
    status: status ?? this.status,
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    streamingMessageId: clearStreaming
        ? null
        : (streamingMessageId ?? this.streamingMessageId),
    failure: null,
  );

  @override
  List<Object?> get props => [
    status,
    messages,
    isSending,
    isLoadingMore,
    streamingMessageId,
    failure,
  ];
}

/// One conversation's messages, read and written to the backend. Older pages
/// are fetched one at a time as the reader scrolls to the top.
class ConversationCubit extends Cubit<ConversationState> {
  ConversationCubit(this._getMessages, this._send)
    : super(const ConversationState());

  final GetConversationMessages _getMessages;
  final SendConversationMessage _send;
  int? _conversationId;
  int? _previousPage;
  int _localId = 0;

  /// Unique negative ids for messages the app writes locally before the backend
  /// assigns real ones.
  int _nextLocalId() => --_localId;

  Future<void> load(int id) async {
    _conversationId = id;
    _previousPage = null;
    emit(const ConversationState(status: ConversationStatus.loading));
    // Page one is the oldest; reading it reveals how many pages exist so the
    // newest page can be shown first.
    final result = await _getMessages(ConversationMessagesParams(id: id));
    if (isClosed) return;
    await result.fold(
      (failure) async {
        emit(
          ConversationState(
            status: ConversationStatus.failure,
            failure: failure,
          ),
        );
      },
      (page) async {
        if (page.lastPage <= 1) {
          emit(
            ConversationState(
              status: ConversationStatus.ready,
              messages: _newestFirst(page.messages),
            ),
          );
          return;
        }
        final newest = await _getMessages(
          ConversationMessagesParams(id: id, page: page.lastPage),
        );
        if (isClosed) return;
        await newest.fold(
          (failure) async {
            emit(
              ConversationState(
                status: ConversationStatus.failure,
                failure: failure,
              ),
            );
          },
          (pageResult) async {
            _previousPage = pageResult.previousPage;
            emit(
              ConversationState(
                status: ConversationStatus.ready,
                messages: _newestFirst(pageResult.messages),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> retry() {
    final id = _conversationId;
    if (id == null) return Future.value();
    return load(id);
  }

  /// Fetches the page before the oldest one already on screen.
  Future<void> loadMore() async {
    final id = _conversationId;
    final page = _previousPage;
    if (id == null || page == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _getMessages(
      ConversationMessagesParams(id: id, page: page),
    );
    if (isClosed) return;
    await result.fold(
      (failure) async {
        emit(state.copyWith(isLoadingMore: false));
      },
      (pageResult) async {
        _previousPage = pageResult.previousPage;
        emit(
          state.copyWith(
            isLoadingMore: false,
            messages: [...state.messages, ..._newestFirst(pageResult.messages)],
          ),
        );
      },
    );
  }

  Future<void> send(String text) async {
    final id = _conversationId;
    final trimmed = text.trim();
    if (id == null || trimmed.isEmpty || state.isSending) return;

    // The user's line is shown right away; the assistant's reply arrives after.
    final userMessage = ConversationMessage(
      id: _nextLocalId(),
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );
    emit(
      state.copyWith(
        isSending: true,
        messages: [userMessage, ...state.messages],
      ),
    );

    final result = await _send(
      SendConversationMessageParams(id: id, text: trimmed),
    );
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(isSending: false)), (reply) {
      final assistant = ConversationMessage(
        id: _nextLocalId(),
        role: 'assistant',
        content: reply.reply,
        createdAt: DateTime.now(),
        services: reply.services,
      );
      emit(
        state.copyWith(
          isSending: false,
          streamingMessageId: assistant.id,
          messages: [assistant, ...state.messages],
        ),
      );
    });
  }

  /// Called by the UI once the typewriter finished revealing the reply, so the
  /// message stops streaming and its recommended services appear.
  void streamCompleted() {
    if (state.streamingMessageId == null) return;
    emit(state.copyWith(clearStreaming: true));
  }

  static List<ConversationMessage> _newestFirst(
    List<ConversationMessage> oldestFirst,
  ) => oldestFirst.reversed.toList();
}
