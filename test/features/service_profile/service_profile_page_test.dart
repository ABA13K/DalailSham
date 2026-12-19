import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/favorites/domain/entities/favorite_mutation.dart';
import 'package:dali_alsham/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:dali_alsham/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:dali_alsham/features/location/domain/usecases/get_current_location.dart';
import 'package:dali_alsham/features/location/domain/usecases/has_location_access.dart';
import 'package:dali_alsham/features/location/presentation/location_cubit.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_detail.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_product.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/create_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/delete_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_detail.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_images.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_product_categories.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_products.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_reviews.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/update_service_review.dart';
import 'package:dali_alsham/features/service_profile/presentation/pages/service_profile_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_summary.dart';
import 'package:dali_alsham/features/services/domain/usecases/get_nearby_services.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetServiceDetail extends Mock implements GetServiceDetail {}

class _MockGetServiceImages extends Mock implements GetServiceImages {}

class _MockGetServiceProducts extends Mock implements GetServiceProducts {}

class _MockGetServiceProductCategories extends Mock
    implements GetServiceProductCategories {}

class _MockGetServiceReviews extends Mock implements GetServiceReviews {}

class _MockGetNearbyServices extends Mock implements GetNearbyServices {}

class _MockCreateReview extends Mock implements CreateServiceReview {}

class _MockUpdateReview extends Mock implements UpdateServiceReview {}

class _MockDeleteReview extends Mock implements DeleteServiceReview {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockGetCurrentLocation extends Mock implements GetCurrentLocation {}

class _MockHasLocationAccess extends Mock implements HasLocationAccess {}

class _MockFavoritesRepository extends Mock implements FavoritesRepository {}

const _detail = ServiceDetail(
  id: 1,
  name: 'الاسد',
  slug: 'amran',
  categoryName: 'مطاعم',
  regionName: 'المزة',
  address: 'دمشق',
  rating: 4.4,
  reviewsCount: 5,
  isFavorited: true,
  isAuthenticated: true,
  description: 'عمران',
  mainImage: 'https://dalildimashq.com/storage/cover.jpg',
  isOpenNow: true,
  visitsCount: 15,
  contacts: [
    ServiceContactGroup(
      type: 'phone',
      label: 'هاتف',
      values: [ServiceContactValue(value: '0999111222', isPrimary: true)],
    ),
    ServiceContactGroup(
      type: 'instagram',
      label: 'إنستغرام',
      values: [ServiceContactValue(value: 'https://instagram.com/amran')],
    ),
    ServiceContactGroup(
      type: 'email',
      label: 'بريد إلكتروني',
      values: [ServiceContactValue(value: 'amran@example.com')],
    ),
  ],
  workingHours: [
    ServiceWorkingDay(
      day: 'السبت',
      openTime: '10:00:00',
      closeTime: '22:00:00',
    ),
  ],
  amenities: ['مكان صلاة111'],
  imagesCount: 3,
  productsCount: 1,
);

const _products = ServiceProductPage(
  products: [
    ServiceProduct(
      id: 2,
      name: 'قهوة عربي',
      description: 'قهوة عربية بالهيل',
      price: 1001,
      quantity: 10001,
      categorySlug: 'hot-drinks',
      categoryName: 'مشروبات ساخنة',
    ),
  ],
  hasMore: false,
  total: 1,
);

const _reviewPage = ServiceReviewPage(
  reviews: [
    ServiceReview(
      id: 31,
      rating: 5,
      comment: 'رائع جدا',
      isMine: true,
      userName: 'عمران ابراهيم',
    ),
  ],
  hasMore: false,
  summary: ServiceReviewSummary(
    averageRating: 4.4,
    totalReviews: 5,
    breakdown: {5: 3, 4: 1, 3: 1, 2: 0, 1: 0},
  ),
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const ServiceDetailParams(slug: 'amran', locale: 'en'),
    );
    registerFallbackValue(const ServiceImagesParams(slug: 'amran'));
    registerFallbackValue(
      const ServiceProductsParams(slug: 'amran', locale: 'en'),
    );
    registerFallbackValue(
      const ServiceProductCategoriesParams(slug: 'amran', locale: 'en'),
    );
    registerFallbackValue(
      const ServiceReviewsParams(slug: 'amran', locale: 'en'),
    );
    registerFallbackValue(
      const CreateReviewParams(slug: 'amran', locale: 'en', rating: 5),
    );
    registerFallbackValue(
      const UpdateReviewParams(id: 31, locale: 'en', rating: 5),
    );
    registerFallbackValue(const DeleteReviewParams(id: 31));
    registerFallbackValue(
      const NearbyServicesParams(slug: 'amran', locale: 'en'),
    );

    getIt.registerSingleton<GetServiceDetail>(_MockGetServiceDetail());
    getIt.registerSingleton<GetServiceImages>(_MockGetServiceImages());
    getIt.registerSingleton<GetServiceProducts>(_MockGetServiceProducts());
    getIt.registerSingleton<GetServiceProductCategories>(
      _MockGetServiceProductCategories(),
    );
    getIt.registerSingleton<GetServiceReviews>(_MockGetServiceReviews());
    getIt.registerSingleton<GetNearbyServices>(_MockGetNearbyServices());
    getIt.registerSingleton<CreateServiceReview>(_MockCreateReview());
    getIt.registerSingleton<UpdateServiceReview>(_MockUpdateReview());
    getIt.registerSingleton<DeleteServiceReview>(_MockDeleteReview());
    getIt.registerSingleton<TokenRepository>(_MockTokenRepository());
    getIt.registerSingleton<GetCurrentLocation>(_MockGetCurrentLocation());
    getIt.registerSingleton<HasLocationAccess>(_MockHasLocationAccess());
    getIt.registerSingleton<FavoritesRepository>(_MockFavoritesRepository());
  });

  setUp(() {
    reset(getIt<GetServiceDetail>());
    reset(getIt<GetServiceImages>());
    reset(getIt<GetServiceProducts>());
    reset(getIt<GetServiceProductCategories>());
    reset(getIt<GetServiceReviews>());
    reset(getIt<GetNearbyServices>());
    reset(getIt<CreateServiceReview>());
    reset(getIt<UpdateServiceReview>());
    reset(getIt<DeleteServiceReview>());
    reset(getIt<TokenRepository>());
    reset(getIt<FavoritesRepository>());

    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => null);
    when(
      () => getIt<GetServiceDetail>().call(any()),
    ).thenAnswer((_) async => const Success(_detail));
    when(() => getIt<GetServiceImages>().call(any())).thenAnswer(
      (_) async => const Success(<String>['https://dalildimashq.com/a.jpg']),
    );
    when(
      () => getIt<GetServiceProducts>().call(any()),
    ).thenAnswer((_) async => const Success(_products));
    when(() => getIt<GetServiceProductCategories>().call(any())).thenAnswer(
      (_) async => const Success(<ServiceProductCategory>[
        ServiceProductCategory(
          slug: 'hot-drinks',
          name: 'مشروبات ساخنة',
          productsCount: 1,
        ),
      ]),
    );
    when(
      () => getIt<GetServiceReviews>().call(any()),
    ).thenAnswer((_) async => const Success(_reviewPage));
    when(() => getIt<GetNearbyServices>().call(any())).thenAnswer(
      (_) async => const Success(ServicePage(services: [], hasMore: false)),
    );
    when(
      () => getIt<CreateServiceReview>().call(any()),
    ).thenAnswer((_) async => const Success(ServiceReview(id: 40, rating: 4)));
    when(
      () => getIt<UpdateServiceReview>().call(any()),
    ).thenAnswer((_) async => const Success(ServiceReview(id: 31, rating: 4)));
    when(
      () => getIt<DeleteServiceReview>().call(any()),
    ).thenAnswer((_) async => const Success('Review deleted.'));
    when(() => getIt<FavoritesRepository>().add(any())).thenAnswer(
      (_) async => const Success(FavoriteMutation(isFavorited: true)),
    );
    when(() => getIt<FavoritesRepository>().remove(any())).thenAnswer(
      (_) async => const Success(FavoriteMutation(isFavorited: false)),
    );
  });

  Future<void> pumpProfile(WidgetTester tester, {String locale = 'en'}) async {
    final tokenCubit = TokenCubit(getIt<TokenRepository>());
    await tokenCubit.load();
    final locationCubit = LocationCubit(
      getIt<GetCurrentLocation>(),
      getIt<HasLocationAccess>(),
    );
    addTearDown(tokenCubit.close);
    addTearDown(locationCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: tokenCubit),
          BlocProvider.value(value: locationCubit),
          BlocProvider(
            create: (_) => FavoritesCubit(getIt<FavoritesRepository>()),
          ),
        ],
        child: MaterialApp(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ServiceProfilePage(slug: 'amran'),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('shows the record, menu, opinions and hours', (tester) async {
    await pumpProfile(tester);

    // The overview carries the facts that describe the place.
    expect(find.text('الاسد'), findsWidgets);
    expect(find.text('مطاعم · المزة'), findsOneWidget);
    expect(find.text('5 reviews'), findsWidgets);
    expect(find.text('10:00 – 22:00'), findsOneWidget);
    expect(find.text('مكان صلاة111'), findsOneWidget);

    await _openServiceTab(tester, 'phones');
    expect(find.text('0999111222'), findsOneWidget);

    await _openServiceTab(tester, 'menu');
    expect(find.text('قهوة عربي'), findsOneWidget);

    await _openServiceTab(tester, 'reviews');
    expect(find.text('رائع جدا'), findsOneWidget);
  });

  testWidgets('the Arabic screen shows the comments too', (tester) async {
    await pumpProfile(tester, locale: 'ar');

    await _openServiceTab(tester, 'reviews');
    expect(find.text('رائع جدا'), findsOneWidget);
    expect(find.text('عمران ابراهيم'), findsWidgets);
  });

  testWidgets('opens one section at a time from the chip row', (tester) async {
    await pumpProfile(tester);

    // The overview comes first and mixes nothing else in.
    expect(find.byKey(const ValueKey('service-tab-overview')), findsOneWidget);
    expect(find.text('0999111222'), findsNothing);
    expect(find.text('https://instagram.com/amran'), findsNothing);

    // The buttons wrap into rows of a grid, not one sideways strip.
    final overviewTile = tester.getTopLeft(
      find.byKey(const ValueKey('service-tab-overview')),
    );
    final phonesTile = tester.getTopLeft(
      find.byKey(const ValueKey('service-tab-phones')),
    );
    final contactTile = tester.getTopLeft(
      find.byKey(const ValueKey('service-tab-contact')),
    );
    expect(phonesTile.dy, overviewTile.dy);
    expect(phonesTile.dx, greaterThan(overviewTile.dx));
    expect(contactTile.dy, greaterThan(overviewTile.dy));

    final phones = find.byKey(const ValueKey('service-tab-phones'));
    final social = find.byKey(const ValueKey('service-tab-social'));
    final contact = find.byKey(const ValueKey('service-tab-contact'));
    expect(phones, findsOneWidget);
    expect(social, findsOneWidget);
    expect(contact, findsOneWidget);

    await _openServiceTab(tester, 'phones');
    expect(find.text('Phone numbers'), findsWidgets);
    expect(find.text('0999111222'), findsOneWidget);
    expect(find.text('https://instagram.com/amran'), findsNothing);

    await _openServiceTab(tester, 'social');
    expect(find.text('Social media'), findsWidgets);
    expect(find.text('https://instagram.com/amran'), findsOneWidget);
    expect(find.text('0999111222'), findsNothing);

    await _openServiceTab(tester, 'contact');
    expect(find.text('Contact & location'), findsOneWidget);
    expect(find.text('amran@example.com'), findsOneWidget);
    expect(find.text('0999111222'), findsNothing);
  });

  testWidgets('the details sheet has rounded top corners over the cover', (tester) async {
    await pumpProfile(tester);
    final clip = tester.widget<ClipRRect>(
      find.byKey(const ValueKey('service-cover-clip')),
    );
    expect(clip.borderRadius, const BorderRadius.vertical(top: Radius.circular(28)));
    final cap = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('service-details-rounded-top')),
    );
    expect((cap.decoration as BoxDecoration).borderRadius,
        const BorderRadius.vertical(top: Radius.circular(28)));
  });

  testWidgets('the title and compact rating appear below the cover', (tester) async {
    await pumpProfile(tester, locale: 'ar');
    final title = find.byKey(const ValueKey('service-profile-title'));
    final hero = find.byKey(const ValueKey('service-hero-photo'));
    expect(title, findsOneWidget);
    final coverBottom = tester.getRect(hero).bottom;
    expect(tester.getRect(title).top, greaterThanOrEqualTo(coverBottom));
    expect(tester.getRect(find.byIcon(Icons.star_rounded).first).top,
        greaterThanOrEqualTo(coverBottom));
    expect(find.text('4.4'), findsWidgets);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('circular hero photos open the correct gallery image', (tester) async {
    when(() => getIt<GetServiceImages>().call(any())).thenAnswer(
      (_) async => const Success(<String>[
        'https://dalildimashq.com/a.jpg',
        'https://dalildimashq.com/b.jpg',
        'https://dalildimashq.com/c.jpg',
        'https://dalildimashq.com/d.jpg',
      ]),
    );
    await pumpProfile(tester, locale: 'ar');
    expect(find.byKey(const ValueKey('hero-photo-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-photo-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-photo-more')), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    final rail = tester.getRect(find.byKey(const ValueKey('service-hero-rail')));
    final hero = tester.getRect(find.byKey(const ValueKey('service-hero-photo')));
    expect(rail.center.dx, lessThan(hero.center.dx));
    await tester.tap(find.byKey(const ValueKey('hero-photo-more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('service-gallery-close')), findsOneWidget);
    expect(find.text('3 من 4'), findsOneWidget);
  });

  testWidgets('the cover opens the main picture full screen', (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.byKey(const ValueKey('service-hero-photo')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('service-gallery-close')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('service-gallery-close')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('service-gallery-close')), findsNothing);
  });

  testWidgets('sections with nothing in them are not offered', (tester) async {
    when(() => getIt<GetServiceDetail>().call(any())).thenAnswer(
      (_) async =>
          const Success(ServiceDetail(id: 9, name: 'Empty', slug: 'empty')),
    );

    await pumpProfile(tester);

    // No hours, description or amenities behind the overview.
    expect(find.byKey(const ValueKey('service-tab-overview')), findsNothing);
    expect(find.byKey(const ValueKey('service-tab-photos')), findsNothing);
    expect(find.byKey(const ValueKey('service-tab-menu')), findsNothing);
    // The stubbed surroundings came back empty, so the tab folds away.
    expect(find.byKey(const ValueKey('service-tab-nearby')), findsNothing);
    // Reviews stay: that is where the first one is written.
    expect(find.byKey(const ValueKey('service-tab-reviews')), findsOneWidget);
  });

  testWidgets('shows the places around the service, nearest first', (
    tester,
  ) async {
    when(() => getIt<GetNearbyServices>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 2,
              name: 'عمران',
              slug: 'amran-1',
              regionName: 'المزة',
              rating: 5,
              distanceKm: 0.72,
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await pumpProfile(tester);

    await _openServiceTab(tester, 'nearby');
    expect(find.text('Nearby places'), findsWidgets);
    expect(find.text('عمران'), findsWidgets);
    expect(find.text('720 m'), findsOneWidget);

    final params =
        verify(
              () => getIt<GetNearbyServices>().call(captureAny()),
            ).captured.single
            as NearbyServicesParams;
    expect(params.slug, 'amran');
    expect(params.locale, 'en');
    expect(params.authenticated, isFalse);
  });

  testWidgets('the heart toggles the service by its slug', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'token');
    await pumpProfile(tester);

    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    verify(() => getIt<FavoritesRepository>().remove('amran')).called(1);
    expect(find.text('Removed from favorites'), findsOneWidget);
  });

  testWidgets('a guest heart asks to sign in without calling the API', (
    tester,
  ) async {
    await pumpProfile(tester);

    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pump();

    expect(
      find.text('Favorites need an account. Sign in and try again.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.byKey(const ValueKey('sign-in-required')), findsOneWidget);
    verifyNever(() => getIt<FavoritesRepository>().add(any()));
    verifyNever(() => getIt<FavoritesRepository>().remove(any()));
  });

  testWidgets('a failed record offers a retry that reads again', (
    tester,
  ) async {
    when(
      () => getIt<GetServiceDetail>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await pumpProfile(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.text('الاسد'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => getIt<GetServiceDetail>().call(any())).called(2);
  });

  testWidgets('a stored token asks for the signed-in variant', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');

    await pumpProfile(tester);

    final params =
        verify(
              () => getIt<GetServiceDetail>().call(captureAny()),
            ).captured.single
            as ServiceDetailParams;
    expect(params.slug, 'amran');
    expect(params.locale, 'en');
    expect(params.authenticated, isTrue);
  });

  testWidgets('a signed-out reader is asked to sign in first', (tester) async {
    await pumpProfile(tester);

    await _openServiceTab(tester, 'reviews');
    expect(find.text('Sign in to write a review'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-write')), findsNothing);
  });

  testWidgets('a signed-in reader rates the service once', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');
    when(() => getIt<GetServiceReviews>().call(any())).thenAnswer(
      (_) async => const Success(
        ServiceReviewPage(
          reviews: [ServiceReview(rating: 4, userName: 'Ali')],
          hasMore: false,
          summary: ServiceReviewSummary(averageRating: 4, totalReviews: 1),
        ),
      ),
    );

    await pumpProfile(tester);
    await _openServiceTab(tester, 'reviews');
    await _tapKey(tester, const ValueKey('review-write'));

    expect(find.text('Rate this service'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-star-4')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('review-comment')),
      'رائع جدا',
    );
    await tester.tap(find.byKey(const ValueKey('review-submit')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final params =
        verify(
              () => getIt<CreateServiceReview>().call(captureAny()),
            ).captured.single
            as CreateReviewParams;
    expect(params.slug, 'amran');
    expect(params.rating, 4);
    expect(params.comment, 'رائع جدا');
    expect(find.text('Your review was added.'), findsOneWidget);
  });

  testWidgets('a refused review shows the backend words', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');
    when(() => getIt<GetServiceReviews>().call(any())).thenAnswer(
      (_) async => const Success(
        ServiceReviewPage(
          reviews: [],
          hasMore: false,
          summary: ServiceReviewSummary(),
        ),
      ),
    );
    when(() => getIt<CreateServiceReview>().call(any())).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure('لقد قمت بتقييم هذه الخدمة مسبقًا.'),
      ),
    );

    await pumpProfile(tester);
    await _openServiceTab(tester, 'reviews');
    await _tapKey(tester, const ValueKey('review-write'));
    await tester.tap(find.byKey(const ValueKey('review-star-5')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('review-submit')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('لقد قمت بتقييم هذه الخدمة مسبقًا.'), findsOneWidget);
    expect(find.text('Your review was added.'), findsNothing);
  });

  testWidgets('the reader rewrites their own review', (tester) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');

    await pumpProfile(tester);
    await _openServiceTab(tester, 'reviews');
    await _tapKey(tester, const ValueKey('review-edit-31'));

    expect(find.text('Edit your review'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('review-star-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('review-submit')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final params =
        verify(
              () => getIt<UpdateServiceReview>().call(captureAny()),
            ).captured.single
            as UpdateReviewParams;
    expect(params.id, 31);
    expect(params.rating, 2);
    expect(params.comment, 'رائع جدا');
    expect(find.text('Your review was updated.'), findsOneWidget);
  });

  testWidgets('the reader removes their own review after confirming', (
    tester,
  ) async {
    when(
      () => getIt<TokenRepository>().getToken(),
    ).thenAnswer((_) async => 'abc');

    await pumpProfile(tester);
    await _openServiceTab(tester, 'reviews');
    await _tapKey(tester, const ValueKey('review-delete-31'));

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
    expect(params.id, 31);
    expect(find.text('Review deleted.'), findsOneWidget);
  });
}

/// Scrolls a control into view before tapping it, as the profile is longer
/// than one screen.
Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Picks one section of the service page; the chip row scrolls sideways, so
/// the chip is brought into view before it is tapped.
Future<void> _openServiceTab(WidgetTester tester, String tab) async {
  final finder = find.byKey(ValueKey('service-tab-$tab'));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
