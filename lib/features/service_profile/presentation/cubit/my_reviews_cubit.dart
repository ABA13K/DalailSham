import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/my_review.dart';
import '../../domain/entities/service_review.dart';
import '../../domain/usecases/get_my_reviews.dart';

enum MyReviewsStatus { initial, loading, ready, failure }

class MyReviewsState extends Equatable {
  const MyReviewsState({
    this.status = MyReviewsStatus.initial,
    this.reviews = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final MyReviewsStatus status;
  final List<MyReview> reviews;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? failure;

  MyReviewsState copyWith({
    MyReviewsStatus? status,
    List<MyReview>? reviews,
    bool? hasMore,
    bool? isLoadingMore,
  }) => MyReviewsState(
    status: status ?? this.status,
    reviews: reviews ?? this.reviews,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: null,
  );

  @override
  List<Object?> get props => [status, reviews, hasMore, isLoadingMore, failure];
}

/// Every review the signed-in reader wrote, newest first, page by page.
class MyReviewsCubit extends Cubit<MyReviewsState> {
  MyReviewsCubit(this._getMyReviews) : super(const MyReviewsState());

  final GetMyReviews _getMyReviews;

  String _locale = 'en';
  int? _nextPage;
  int _requestId = 0;

  Future<void> load({required String locale}) async {
    _locale = locale;
    _nextPage = null;
    final requestId = ++_requestId;
    emit(const MyReviewsState(status: MyReviewsStatus.loading));
    await _fetch(requestId, page: 1, replace: true);
  }

  Future<void> loadMore() async {
    final next = _nextPage;
    if (next == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _fetch(++_requestId, page: next, replace: false);
  }

  Future<void> retry() => load(locale: _locale);

  /// Drops a row the backend just deleted.
  void remove(int id) {
    emit(
      state.copyWith(
        reviews: [
          for (final review in state.reviews)
            if (review.id != id) review,
        ],
      ),
    );
  }

  /// Puts the rating and comment the backend saved back into its row.
  void replace(ServiceReview updated) {
    emit(
      state.copyWith(
        reviews: [
          for (final review in state.reviews)
            if (review.id == updated.id)
              MyReview(
                id: review.id,
                rating: updated.rating,
                comment: updated.comment,
                createdAt: review.createdAt,
                service: review.service,
              )
            else
              review,
        ],
      ),
    );
  }

  Future<void> _fetch(
    int requestId, {
    required int page,
    required bool replace,
  }) async {
    final result = await _getMyReviews(
      MyReviewsParams(locale: _locale, page: page),
    );
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) {
        if (replace) {
          emit(
            MyReviewsState(status: MyReviewsStatus.failure, failure: failure),
          );
        } else {
          emit(state.copyWith(isLoadingMore: false));
        }
      },
      (myReviews) {
        _nextPage = myReviews.hasMore ? myReviews.nextPage : null;
        emit(
          state.copyWith(
            status: MyReviewsStatus.ready,
            reviews: replace
                ? myReviews.reviews
                : [...state.reviews, ...myReviews.reviews],
            hasMore: _nextPage != null,
            isLoadingMore: false,
          ),
        );
      },
    );
  }
}
