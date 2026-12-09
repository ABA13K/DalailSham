import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/features/service_profile/data/datasources/service_profile_remote_datasource.dart';
import 'package:dali_alsham/features/service_profile/data/repositories/service_profile_repository_impl.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/my_review.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDataSource extends Mock implements ServiceProfileRemoteDataSource {}

const _review = MyReview(
  id: 35,
  rating: 5,
  service: ReviewedService(id: 1, name: 'الاسد', slug: 'amran'),
);

const _written = ServiceReview(id: 35, rating: 5, comment: 'رائع');

void main() {
  late _MockDataSource remote;
  late ServiceProfileRepositoryImpl repository;

  setUp(() {
    remote = _MockDataSource();
    repository = ServiceProfileRepositoryImpl(remote);
  });

  test('my-reviews passes the locale and page through', () async {
    when(
      () => remote.fetchMyReviews(locale: any(named: 'locale'), page: any(named: 'page')),
    ).thenAnswer(
      (_) async => const MyReviewPage(reviews: [_review], hasMore: false),
    );

    final result = await repository.getMyReviews(locale: 'ar', page: 2);

    expect(result.getOrElse((_) => const MyReviewPage(reviews: [], hasMore: false)).reviews, [_review]);
    verify(() => remote.fetchMyReviews(locale: 'ar', page: 2)).called(1);
  });

  test('a create answers with the written review', () async {
    when(
      () => remote.createReview(
        slug: any(named: 'slug'),
        locale: any(named: 'locale'),
        rating: any(named: 'rating'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async => _written);

    final result = await repository.createReview(
      slug: 'amran',
      locale: 'ar',
      rating: 5,
      comment: 'رائع',
    );

    expect(result.getOrElse((_) => const ServiceReview(rating: 0)), _written);
  });

  // The refusal is the backend's own sentence, so it must survive the mapping.
  test('a refused create keeps the backend message', () async {
    when(
      () => remote.createReview(
        slug: any(named: 'slug'),
        locale: any(named: 'locale'),
        rating: any(named: 'rating'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(const ServerException('لقد قمت بتقييم هذه الخدمة مسبقًا.'));

    final result = await repository.createReview(
      slug: 'amran',
      locale: 'ar',
      rating: 5,
    );

    expect(
      result.fold((failure) => failure.message, (_) => null),
      'لقد قمت بتقييم هذه الخدمة مسبقًا.',
    );
  });

  test('an update answers with the rewritten review', () async {
    when(
      () => remote.updateReview(
        id: any(named: 'id'),
        locale: any(named: 'locale'),
        rating: any(named: 'rating'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async => _written);

    final result = await repository.updateReview(
      id: 35,
      locale: 'ar',
      rating: 5,
    );

    expect(result.getOrElse((_) => const ServiceReview(rating: 0)), _written);
    verify(
      () => remote.updateReview(id: 35, locale: 'ar', rating: 5, comment: null),
    ).called(1);
  });

  test('a delete answers with the backend message', () async {
    when(
      () => remote.deleteReview(id: any(named: 'id')),
    ).thenAnswer((_) async => 'تم حذف التقييم بنجاح.');

    final result = await repository.deleteReview(id: 35);

    expect(result.getOrElse((_) => ''), 'تم حذف التقييم بنجاح.');
  });

  test('a lost connection reads as a network failure', () async {
    when(
      () => remote.fetchMyReviews(locale: any(named: 'locale'), page: any(named: 'page')),
    ).thenThrow(const NetworkException());

    final result = await repository.getMyReviews(locale: 'en', page: 1);

    expect(result.fold((failure) => failure, (_) => null), isA<NetworkFailure>());
  });

  test('a timeout reads as a timeout failure', () async {
    when(
      () => remote.deleteReview(id: any(named: 'id')),
    ).thenThrow(const TimeoutException());

    final result = await repository.deleteReview(id: 35);

    expect(result.fold((failure) => failure, (_) => null), isA<TimeoutFailure>());
  });
}