import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/service_chat_conversation.dart';
import '../../domain/usecases/get_service_chat_conversations.dart';

enum ServiceChatConversationsStatus { initial, loading, ready, failure }

class ServiceChatConversationsState extends Equatable {
  const ServiceChatConversationsState({
    this.status = ServiceChatConversationsStatus.initial,
    this.conversations = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final ServiceChatConversationsStatus status;
  final List<ServiceChatConversation> conversations;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? failure;

  ServiceChatConversationsState copyWith({
    ServiceChatConversationsStatus? status,
    List<ServiceChatConversation>? conversations,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? failure,
  }) => ServiceChatConversationsState(
    status: status ?? this.status,
    conversations: conversations ?? this.conversations,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: failure,
  );

  @override
  List<Object?> get props =>
      [status, conversations, hasMore, isLoadingMore, failure];
}

/// Loads the signed-in reader's service chat rooms, newest first, and re-reads
/// them periodically so new replies and unread counts appear on their own.
class ServiceChatConversationsCubit
    extends Cubit<ServiceChatConversationsState> {
  ServiceChatConversationsCubit(this._getConversations)
    : super(const ServiceChatConversationsState());

  static const _pollInterval = Duration(seconds: 2);

  final GetServiceChatConversations _getConversations;
  int? _nextPage;
  Timer? _pollTimer;

  Future<void> load() async {
    emit(const ServiceChatConversationsState(status: ServiceChatConversationsStatus.loading));
    final result = await _getConversations(
      const ServiceChatConversationsParams(page: 1),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        ServiceChatConversationsState(
          status: ServiceChatConversationsStatus.failure,
          failure: failure,
        ),
      ),
      (page) {
        _nextPage = page.nextPage;
        emit(
          ServiceChatConversationsState(
            status: ServiceChatConversationsStatus.ready,
            conversations: page.conversations,
            hasMore: page.hasMore,
          ),
        );
        _startPolling();
      },
    );
  }

  /// Re-reads the first page without a loading flash.
  Future<void> refresh() async {
    if (state.status != ServiceChatConversationsStatus.ready) return;
    final result = await _getConversations(
      const ServiceChatConversationsParams(page: 1),
    );
    if (isClosed) return;
    result.fold(
      (_) {},
      (page) {
        _nextPage = page.nextPage;
        emit(
          state.copyWith(
            conversations: page.conversations,
            hasMore: page.hasMore,
          ),
        );
      },
    );
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) => refresh());
  }

  Future<void> loadMore() async {
    final next = _nextPage;
    if (next == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _getConversations(
      ServiceChatConversationsParams(page: next),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isLoadingMore: false)),
      (page) {
        _nextPage = page.nextPage;
        emit(
          state.copyWith(
            isLoadingMore: false,
            conversations: [...state.conversations, ...page.conversations],
            hasMore: page.hasMore,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
