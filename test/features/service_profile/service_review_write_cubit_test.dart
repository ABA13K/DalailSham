import 'dart:async';

import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/create_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/delete_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/update_service_review.dart';
import 'package:dali_alsham/features/service_profile/presentation/cubit/service_review_write_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreate extends Mock implements CreateServiceReview {}

class _MockUpdate extends Mock implements UpdateServiceReview {}

class _MockDelete extends Mock implements DeleteServiceReview {}

const _written = ServiceReview(id: 35, rating: 5, comment: 'رائع');

void main() {
  late _MockCreate create;
  late _MockUpdate update;
  late _MockDelete delete;
  late ServiceReviewWriteCubit cubit;

  setUpAll(() {
    registerFallbackValue(
      const CreateReviewParams(slug: 'amran', locale: 'en', rating: 5),
    );
    registerFallbackValue(
      const UpdateReviewParams(id: 35, locale: 'en', rating: 5),
    );
    registerFallbackValue(const DeleteReviewParams(id: 35));
  });

  setUp(() {
    create = _MockCreate();
    update = _MockUpdate();
    delete = _MockDelete();
    cubit = ServiceReviewWriteCubit(create, update, delete);
    when(
      () => create.call(any()),
    ).thenAnswer((_) async => const Success(_written));
    when(
      () => update.call(any()),
    ).thenAnswer((_) async => const Success(_written));
    when(
      () => delete.call(any()),
    ).thenAnswer((_) async => const Success('تم حذف التقييم بنجاح.'));
  });

  tearDown(() => cubit.close());

  test('a saved review answers with nothing to report', () async {
    final message = await cubit.add(
      slug: 'amran',
      locale: 'ar',
      rating: 5,
      comment: 'رائع',
    );

    final params =
        verify(() => create.call(captureAny())).captured.single
            as CreateReviewParams;
    expect(params.slug, 'amran');
    expect(params.locale, 'ar');
    expect(params.rating, 5);
    expect(params.comment, 'رائع');
    expect(message, isNull);
    expect(cubit.state.isBusy, isFalse);
  });

  // A second review of the same service is refused in the backend's own words,
  // and those words are what the reader sees.
  test('a refusal answers with the backend message', () async {
    when(() => create.call(any())).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure('لقد قمت بتقييم هذه الخدمة مسبقًا.'),
      ),
    );

    final message = await cubit.add(slug: 'amran', locale: 'ar', rating: 5);

    expect(message, 'لقد قمت بتقييم هذه الخدمة مسبقًا.');
    expect(cubit.state.isBusy, isFalse);
  });

  test('editing addresses the review by its id', () async {
    final message = await cubit.edit(
      id: 35,
      locale: 'ar',
      rating: 3,
      comment: 'مقبول',
    );

    final params =
        verify(() => update.call(captureAny())).captured.single
            as UpdateReviewParams;
    expect(params.id, 35);
    expect(params.rating, 3);
    expect(params.comment, 'مقبول');
    expect(message, isNull);
  });

  test('deleting answers with nothing when it worked', () async {
    final message = await cubit.remove(id: 35);

    final params =
        verify(() => delete.call(captureAny())).captured.single
            as DeleteReviewParams;
    expect(params.id, 35);
    expect(message, isNull);
  });

  test('a failed delete reports the failure message', () async {
    when(
      () => delete.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure('HTTP 403')));

    expect(await cubit.remove(id: 35), 'HTTP 403');
  });

  test('a write in flight blocks a second one', () async {
    final pending = Completer<Result<ServiceReview>>();
    when(() => create.call(any())).thenAnswer((_) => pending.future);

    final first = cubit.add(slug: 'amran', locale: 'ar', rating: 5);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.isBusy, isTrue);

    await cubit.add(slug: 'amran', locale: 'ar', rating: 4);
    verify(() => create.call(any())).called(1);

    pending.complete(const Success(_written));
    expect(await first, isNull);
    expect(cubit.state.isBusy, isFalse);
  });
}