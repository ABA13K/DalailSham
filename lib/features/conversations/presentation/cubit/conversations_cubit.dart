import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/usecases/delete_conversation.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/start_conversation.dart';

enum ConversationsStatus { initial, loading, ready, failure }

class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = ConversationsStatus.initial,
    this.conversations = const [],
    this.failure,
  });

  final ConversationsStatus status;
  final List<Conversation> conversations;
  final Failure? failure;

  ConversationsState copyWith({
    ConversationsStatus? status,
    List<Conversation>? conversations,
  }) => ConversationsState(
    status: status ?? this.status,
    conversations: conversations ?? this.conversations,
    failure: null,
  );

  @override
  List<Object?> get props => [status, conversations, failure];
}

/// The reader's conversations, plus starting a new one and deleting one.
class ConversationsCubit extends Cubit<ConversationsState> {
  ConversationsCubit(this._start, this._getConversations, this._delete)
    : super(const ConversationsState());

  final StartConversation _start;
  final GetConversations _getConversations;
  final DeleteConversation _delete;

  Future<void> load() async {
    emit(const ConversationsState(status: ConversationsStatus.loading));
    final result = await _getConversations(const NoParams());
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        ConversationsState(
          status: ConversationsStatus.failure,
          failure: failure,
        ),
      ),
      (conversations) => emit(
        ConversationsState(
          status: ConversationsStatus.ready,
          conversations: conversations,
        ),
      ),
    );
  }

  Future<void> retry() => load();

  /// Starts a fresh conversation and puts it on top of the list. Returns its id
  /// or null when the backend refused.
  Future<int?> start() async {
    final result = await _start(const NoParams());
    if (isClosed) return null;
    return result.fold((failure) => null, (conversation) {
      emit(
        state.copyWith(conversations: [conversation, ...state.conversations]),
      );
      return conversation.id;
    });
  }

  /// Deletes conversation [id] and drops it from the list. True on success.
  Future<bool> delete(int id) async {
    final result = await _delete(DeleteConversationParams(id: id));
    if (isClosed) return false;
    return result.fold((failure) => false, (_) {
      emit(
        state.copyWith(
          conversations: [
            for (final conversation in state.conversations)
              if (conversation.id != id) conversation,
          ],
        ),
      );
      return true;
    });
  }
}
