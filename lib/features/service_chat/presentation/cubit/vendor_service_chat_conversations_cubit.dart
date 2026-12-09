import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/vendor_service_chat_conversation.dart';
import '../../domain/usecases/get_vendor_service_chat_conversations.dart';

enum VendorServiceChatConversationsStatus { initial, loading, ready, failure }

class VendorServiceChatConversationsState extends Equatable {
  const VendorServiceChatConversationsState({
    this.status = VendorServiceChatConversationsStatus.initial,
    this.conversations = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final VendorServiceChatConversationsStatus status;
  final List<VendorServiceChatConversation> conversations;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? failure;

  VendorServiceChatConversationsState copyWith({
    VendorServiceChatConversationsStatus? status,
    List<VendorServiceChatConversation>? conversations,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? failure,
  }) => VendorServiceChatConversationsState(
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

/// Loads the vendor's chat threads, newest first, and re-reads them so new
/// reader replies and unread counts appear on their own.
class VendorServiceChatConversationsCubit
    extends Cubit<VendorServiceChatConversationsState> {
  VendorServiceChatConversationsCubit(this._getConversations)
    : super(const VendorServiceChatConversationsState());

  static const _pollInterval = Duration(seconds: 2);

  final GetVendorServiceChatConversations _getConversations;
  int? _nextPage;
  Timer? _pollTimer;

  Future<void> load() async {
    emit(
      const VendorServiceChatConversationsState(
        status: VendorServiceChatConversationsStatus.loading,
      ),
    );
    final result = await _getConversations(
      const VendorServiceChatConversationsParams(page: 1),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        VendorServiceChatConversationsState(
          status: VendorServiceChatConversationsStatus.failure,
          failure: failure,
        ),
      ),
      (page) {
        _nextPage = page.nextPage;
        emit(
          VendorServiceChatConversationsState(
            status: VendorServiceChatConversationsStatus.ready,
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
    if (state.status != VendorServiceChatConversationsStatus.ready) return;
    final result = await _getConversations(
      const VendorServiceChatConversationsParams(page: 1),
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
      VendorServiceChatConversationsParams(page: next),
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
