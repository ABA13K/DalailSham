import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/locale_repository.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/settings/presentation/locale_cubit.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/my_review.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/create_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/delete_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_my_reviews.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/update_service_review.dart';
import 'package:dali_alsham/features/service_profile/presentation/pages/my_reviews_page.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetMyReviews extends Mock implements GetMyReviews {}

class _MockCreateReview extends Mock implements CreateServiceReview {}

class _MockUpdateReview extends Mock implements UpdateServiceReview {}

class _MockDeleteReview extends Mock implements DeleteServiceReview {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockLocaleRepository extends Mock implements LocaleRepository {}

const _review = MyReview(
  id: 35,
  rating: 5,
  comment: 'رائع جدا',
  service: ReviewedService(
    id: 1,
    name: 'الاسد',
    slug: 'amran',
    regionName: 'المزة',
    categoryName: 'مطاعم',
  ),
);

const _page = MyReviewPage(reviews: [_review], hasMore: false, total: 1);

void main() {
  setUpAll(() {
    registerFallbackValue(const MyReviewsParams(locale: 'en'));
    registerFallbackValue(
      const CreateReviewParams(slug: 'amran', locale: 'en', rating: 5),
    );
    registerFallbackValue(
      const UpdateReviewParams(id: 35, locale: 'en', rating: 5),
    );
    registerFallbackValue(const DeleteReviewParams(id: 35));

    getIt.registerSingleton<GetMyReviews>(_MockGetMyReviews());
    getIt.registerSingleton<CreateServiceReview>(_MockCreateReview());
    getIt.registerSingleton<UpdateServiceReview>(_MockUpdateReview());
    getIt.registerSingleton<DeleteServiceReview>(_MockDeleteReview());
    getIt.registerSingleton<TokenRepository>(_MockTokenRepository());
    getIt.registerSingleton<LocaleRepository>(_MockLocaleRepository());
  });

  setUp(() {
    reset(getIt<GetMyReviews>());
    reset(getIt<UpdateServiceReview>());
    reset(getIt<DeleteServiceReview>());
    reset(getIt<TokenRepository>());
    reset(getIt<LocaleRepository>());

    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');
    when(
      () => getIt<LocaleRepository>().getLocaleCode(),
    ).thenAnswer((_) async => 'en');
    when(
      () => getIt<LocaleRepository>().saveLocaleCode(any()),
    ).thenAnswer((_) async {});
    when(
      () => getIt<GetMyReviews>().call(any()),
    ).thenAnswer((_) async => const Success(_page));
    when(() => getIt<UpdateServiceReview>().call(any())).thenAnswer(
      (_) async => const Success(ServiceReview(id: 35, rating: 2)),
    );
    when(
      () => getIt<DeleteServiceReview>().call(any()),
    ).thenAnswer((_) async => const Success('Review deleted.'));
  });

  Future<void> pumpPage(WidgetTester tester, {String locale = 'en'}) async {
    final tokenCubit = TokenCubit(getIt<TokenRepository>());
    await tokenCubit.load();
    final localeCubit = LocaleCubit(getIt<LocaleRepository>());
    addTearDown(tokenCubit.close);
    addTearDown(localeCubit.close);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const MyReviewsPage()),
        GoRoute(
          path: '/service/:slug',
          builder: (_, state) =>
              Scaffold(body: Text('opened ${state.pathParameters['slug']}')),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('login')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: tokenCubit),
          BlocProvider.value(value: localeCubit),
        ],
        child: MaterialApp.router(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('lists the review with its service and comment', (tester) async {
    await pumpPage(tester);

    expect(find.text('My reviews'), findsOneWidget);
    expect(find.text('الاسد'), findsOneWidget);
    expect(find.text('المزة · مطاعم'), findsOneWidget);
    expect(find.text('رائع جدا'), findsOneWidget);
    expect(find.byKey(const ValueKey('my-review-open-35')), findsOneWidget);
  });

  testWidgets('the Arabic screen reads the same rows', (tester) async {
    await pumpPage(tester, locale: 'ar');

    expect(find.text('تقييماتي'), findsOneWidget);
    expect(find.text('رائع جدا'), findsOneWidget);
  });

  testWidgets('an empty list says nothing was reviewed yet', (tester) async {
    when(() => getIt<GetMyReviews>().call(any())).thenAnswer(
      (_) async => const Success(MyReviewPage(reviews: [], hasMore: false)),
    );

    await pumpPage(tester);

    expect(
      find.text("You haven't reviewed any services yet."),
      findsOneWidget,
    );
  });

  testWidgets('a failed list offers a retry that reads again', (tester) async {
    when(
      () => getIt<GetMyReviews>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await pumpPage(tester);

    expect(
      find.text('Something went wrong while loading your reviews'),
      findsOneWidget,
    );

    when(
      () => getIt<GetMyReviews>().call(any()),
    ).thenAnswer((_) async => const Success(_page));
    await tester.tap(find.byKey(const ValueKey('my-reviews-retry')));
    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => getIt<GetMyReviews>().call(any())).called(2);
    expect(find.text('الاسد'), findsOneWidget);
  });

  testWidgets('without a token the page asks for an account', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => null);

    await pumpPage(tester);

    expect(
      find.text('Your reviews need an account. Sign in and try again.'),
      findsOneWidget,
    );
    expect(find.text('الاسد'), findsNothing);
  });

  testWidgets('the service row opens that service', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('my-review-open-35')));
    await tester.pumpAndSettle();

    expect(find.text('opened amran'), findsOneWidget);
  });

  testWidgets('editing rewrites the row on screen', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('my-review-edit-35')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-star-2')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('review-comment')),
      'مقبول',
    );
    await tester.tap(find.byKey(const ValueKey('review-submit')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final params =
        verify(
              () => getIt<UpdateServiceReview>().call(captureAny()),
            ).captured.single
            as UpdateReviewParams;
    expect(params.id, 35);
    expect(params.rating, 2);
    expect(params.comment, 'مقبول');
    expect(find.text('مقبول'), findsOneWidget);
    expect(find.text('Your review was updated.'), findsOneWidget);
  });

  testWidgets('a refused edit shows the backend words', (tester) async {
    when(() => getIt<UpdateServiceReview>().call(any())).thenAnswer(
      (_) async => const FailureResult(ServerFailure('HTTP 403')),
    );

    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('my-review-edit-35')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-star-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('review-submit')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('HTTP 403'), findsOneWidget);
    expect(find.text('رائع جدا'), findsOneWidget);
  });

  testWidgets('deleting asks first and then drops the row', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('my-review-delete-35')));
    await tester.pumpAndSettle();
    expect(find.text('Delete your review?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final params =
        verify(
              () => getIt<DeleteServiceReview>().call(captureAny()),
            ).captured.single
            as DeleteReviewParams;
    expect(params.id, 35);
    expect(find.text('الاسد'), findsNothing);
    expect(find.text('Review deleted.'), findsOneWidget);
  });

  testWidgets('backing out of the confirmation keeps the row', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('my-review-delete-35')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => getIt<DeleteServiceReview>().call(any()));
    expect(find.text('الاسد'), findsOneWidget);
  });

  testWidgets('the next page is asked for when more rows exist', (tester) async {
    when(() => getIt<GetMyReviews>().call(any())).thenAnswer(
      (_) async => const Success(
        MyReviewPage(reviews: [_review], hasMore: true, nextPage: 2, total: 2),
      ),
    );

    await pumpPage(tester);
    await tester.tap(find.text('Load more'));
    await tester.pump();
    await tester.pumpAndSettle();

    final params =
        verify(() => getIt<GetMyReviews>().call(captureAny())).captured.last
            as MyReviewsParams;
    expect(params.page, 2);
  });
}