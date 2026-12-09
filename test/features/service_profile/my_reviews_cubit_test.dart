import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/my_review.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_my_reviews.dart';
import 'package:dali_alsham/features/service_profile/presentation/cubit/my_reviews_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetMyReviews extends Mock implements GetMyReviews {}

const _service = ReviewedService(
  id: 1,
  name: 'الاسد',
  slug: 'amran',
  regionName: 'المزة',
);

const _first = MyReview(id: 35, rating: 5, comment: 'رائع', service: _service);
const _second = MyReview(id: 36, rating: 3, service: _service);

const _firstPage = MyReviewPage(
  reviews: [_first],
  hasMore: true,
  nextPage: 2,
  total: 2,
);
const _secondPage = MyReviewPage(reviews: [_second], hasMore: false, total: 2);
const _emptyPage = MyReviewPage(reviews: [], hasMore: false);

void main() {
  late _MockGetMyReviews useCase;
  late MyReviewsCubit cubit;

  setUpAll(() {
    registerFallbackValue(const MyReviewsParams(locale: 'en'));
  });

  setUp(() {
    useCase = _MockGetMyReviews();
    cubit = MyReviewsCubit(useCase);
    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const Success(_firstPage));
  });

  tearDown(() => cubit.close());

  test('the first page arrives with the next one remembered', () async {
    await cubit.load(locale: 'ar');

    final params =
        verify(() => useCase.call(captureAny())).captured.single
            as MyReviewsParams;
    expect(params.locale, 'ar');
    expect(params.page, 1);
    expect(cubit.state.status, MyReviewsStatus.ready);
    expect(cubit.state.reviews, [_first]);
    expect(cubit.state.hasMore, isTrue);
  });

  test('the next page is appended, not swapped in', () async {
    await cubit.load(locale: 'ar');
    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const Success(_secondPage));

    await cubit.loadMore();

    final params =
        verify(() => useCase.call(captureAny())).captured.last
            as MyReviewsParams;
    expect(params.page, 2);
    expect(cubit.state.reviews, [_first, _second]);
    expect(cubit.state.hasMore, isFalse);
    expect(cubit.state.isLoadingMore, isFalse);
  });

  test('nothing more is asked once the last page arrived', () async {
    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const Success(_emptyPage));
    await cubit.load(locale: 'en');

    await cubit.loadMore();

    verify(() => useCase.call(any())).called(1);
    expect(cubit.state.reviews, isEmpty);
  });

  test('a failed first page offers the failure, a failed next one keeps the rows', () async {
    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await cubit.load(locale: 'en');
    expect(cubit.state.status, MyReviewsStatus.failure);
    expect(cubit.state.failure, isA<ServerFailure>());

    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const Success(_firstPage));
    await cubit.retry();
    expect(cubit.state.status, MyReviewsStatus.ready);
    expect(cubit.state.failure, isNull);

    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    await cubit.loadMore();
    expect(cubit.state.reviews, [_first]);
    expect(cubit.state.isLoadingMore, isFalse);
  });

  test('a deleted row leaves the list', () async {
    when(
      () => useCase.call(any()),
    ).thenAnswer((_) async => const Success(_secondPage));
    await cubit.load(locale: 'en');
    cubit
      ..remove(99)
      ..remove(36);

    expect(cubit.state.reviews, isEmpty);
  });

  test('an edited row keeps its service and date', () async {
    final dated = MyReview(
      id: 35,
      rating: 5,
      comment: 'رائع',
      createdAt: DateTime.utc(2026, 11, 6),
      service: _service,
    );
    when(() => useCase.call(any())).thenAnswer(
      (_) async => Success(MyReviewPage(reviews: [dated], hasMore: false)),
    );
    await cubit.load(locale: 'en');

    cubit.replace(const ServiceReview(id: 35, rating: 2, comment: 'مقبول'));

    final updated = cubit.state.reviews.single;
    expect(updated.rating, 2);
    expect(updated.comment, 'مقبول');
    expect(updated.service, _service);
    expect(updated.createdAt, DateTime.utc(2026, 11, 6));
  });
}