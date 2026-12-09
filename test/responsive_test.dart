import 'package:dali_alsham/app/app.dart';
import 'package:dali_alsham/app/splash_page.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/locale_repository.dart';
import 'package:dali_alsham/core/settings/domain/theme_repository.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/auth/domain/repositories/auth_repository.dart';
import 'package:dali_alsham/features/banners/domain/entities/banner_ad.dart';
import 'package:dali_alsham/features/banners/domain/usecases/get_banners.dart';
import 'package:dali_alsham/features/categories/domain/entities/category_page.dart';
import 'package:dali_alsham/features/categories/domain/entities/explore_category.dart';
import 'package:dali_alsham/features/categories/domain/usecases/get_category_page.dart';
import 'package:dali_alsham/features/categories/domain/usecases/get_random_categories.dart';
import 'package:dali_alsham/features/chat/domain/entities/chat_message.dart';
import 'package:dali_alsham/features/chat/domain/repositories/chat_repository.dart';
import 'package:dali_alsham/features/events/domain/entities/week_event.dart';
import 'package:dali_alsham/features/events/domain/repositories/event_repository.dart';
import 'package:dali_alsham/features/favorites/domain/entities/favorite_mutation.dart';
import 'package:dali_alsham/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:dali_alsham/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:dali_alsham/features/location/domain/entities/user_location.dart';
import 'package:dali_alsham/features/location/domain/usecases/get_current_location.dart';
import 'package:dali_alsham/features/location/domain/usecases/has_location_access.dart';
import 'package:dali_alsham/features/notifications/data/datasources/push_inbox.dart';
import 'package:dali_alsham/features/notifications/data/datasources/push_token_source.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/get_notifications.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/register_push_device.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/unregister_push_device.dart';
import 'package:dali_alsham/features/onboarding/domain/onboarding_repository.dart';
import 'package:dali_alsham/features/places/domain/entities/nearby_places.dart';
import 'package:dali_alsham/features/places/domain/entities/place.dart';
import 'package:dali_alsham/features/places/domain/entities/place_category.dart';
import 'package:dali_alsham/features/places/domain/repositories/stories_seen_repository.dart';
import 'package:dali_alsham/features/places/domain/usecases/get_nearby_places.dart';
import 'package:dali_alsham/features/places/presentation/pages/home_page.dart';
import 'package:dali_alsham/features/places/presentation/pages/place_details_page.dart';
import 'package:dali_alsham/features/regions/domain/entities/region.dart';
import 'package:dali_alsham/features/regions/domain/entities/region_page.dart';
import 'package:dali_alsham/features/regions/domain/usecases/get_random_regions.dart';
import 'package:dali_alsham/features/regions/domain/usecases/get_region_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_scope.dart';
import 'package:dali_alsham/features/services/domain/entities/service_summary.dart';
import 'package:dali_alsham/features/services/domain/usecases/get_service_page.dart';
import 'package:dali_alsham/features/services/presentation/widgets/service_card.dart';
import 'package:dali_alsham/features/services/presentation/widgets/services_rail.dart';
import 'package:dali_alsham/features/stories/domain/entities/story.dart';
import 'package:dali_alsham/features/stories/domain/entities/story_feed.dart';
import 'package:dali_alsham/features/stories/domain/usecases/get_service_story_feed.dart';
import 'package:dali_alsham/features/stories/domain/usecases/get_story_feed.dart';
import 'package:dali_alsham/features/stories/presentation/pages/service_stories_page.dart';
import 'package:dali_alsham/features/tutorial/domain/tutorial_repository.dart';
import 'package:dali_alsham/features/tutorial/presentation/feature_tour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocaleRepository extends Mock implements LocaleRepository {}

class _MockThemeRepository extends Mock implements ThemeRepository {}

class _MockGetCurrentLocation extends Mock implements GetCurrentLocation {}

class _MockHasLocationAccess extends Mock implements HasLocationAccess {}

class _MockGetNearbyPlaces extends Mock implements GetNearbyPlaces {}

class _MockPushTokenSource extends Mock implements PushTokenSource {}

class _MockRegisterPushDevice extends Mock implements RegisterPushDevice {}

class _MockUnregisterPushDevice extends Mock implements UnregisterPushDevice {}

class _MockGetNotifications extends Mock implements GetNotifications {}

class _MockMarkNotificationRead extends Mock implements MarkNotificationRead {}

class _MockMarkAllNotificationsRead extends Mock
    implements MarkAllNotificationsRead {}

class _MockPushInbox extends Mock implements PushInbox {}

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

class _MockStoriesSeenRepository extends Mock
    implements StoriesSeenRepository {}

class _MockTutorialRepository extends Mock implements TutorialRepository {}

class _MockGetRandomCategories extends Mock implements GetRandomCategories {}

class _MockGetCategoryPage extends Mock implements GetCategoryPage {}

class _MockGetBanners extends Mock implements GetBanners {}

class _MockGetRandomRegions extends Mock implements GetRandomRegions {}

class _MockGetRegionPage extends Mock implements GetRegionPage {}

class _MockGetServicePage extends Mock implements GetServicePage {}

class _MockChatRepository extends Mock implements ChatRepository {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockFavoritesRepository extends Mock implements FavoritesRepository {}

class _MockEventRepository extends Mock implements EventRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockGetStoryFeed extends Mock implements GetStoryFeed {}

class _MockGetServiceStoryFeed extends Mock implements GetServiceStoryFeed {}

const _places = [
  Place(
    id: 'node/1',
    name: 'Abu Al Nour Restaurant and Cafe - Mazzeh Branch',
    nameAr: 'مطعم وكافيه أبو النور الدمشقي - فرع المزة الغربية',
    category: PlaceCategory.restaurant,
    latitude: 33.511,
    longitude: 36.293,
    distanceMeters: 120,
    address: 'شارع الجلاء، بناء رقم ١٢، الطابق الأرضي، المزة، دمشق، سوريا',
    openingHours: '09:00 - 24:00',
    phone: '+963 11 123 4567',
  ),
  Place(
    id: 'node/2',
    name: 'Nawfara Cafe',
    nameAr: 'مقهى النوفرة',
    category: PlaceCategory.cafe,
    latitude: 33.512,
    longitude: 36.292,
    distanceMeters: 260,
  ),
  Place(
    id: 'node/3',
    name: 'Souq Al Hamidiya',
    nameAr: 'سوق الحميدية',
    category: PlaceCategory.shopping,
    latitude: 33.513,
    longitude: 36.291,
    distanceMeters: 310,
  ),
  Place(
    id: 'node/4',
    name: 'National Museum of Damascus',
    nameAr: 'المتحف الوطني بدمشق',
    category: PlaceCategory.attraction,
    latitude: 33.514,
    longitude: 36.29,
    distanceMeters: 420,
  ),
  Place(
    id: 'node/5',
    name: 'Al Sham Pharmacy',
    nameAr: 'صيدلية الشام',
    category: PlaceCategory.health,
    latitude: 33.515,
    longitude: 36.289,
    distanceMeters: 480,
  ),
  Place(
    id: 'node/6',
    name: 'Tishreen Park',
    nameAr: 'حديقة تشرين',
    category: PlaceCategory.attraction,
    latitude: 33.516,
    longitude: 36.288,
    distanceMeters: 540,
  ),
];

/// The list under the home search field, long enough to overflow a short page.
const _feedServices = [
  ServiceSummary(
    id: 1,
    name: 'مطعم أبو النور',
    categoryName: 'مطاعم',
    regionName: 'المزة',
  ),
  ServiceSummary(
    id: 2,
    name: 'مقهى النوفرة',
    categoryName: 'مقاهي',
    regionName: 'المدارس',
  ),
  ServiceSummary(
    id: 3,
    name: 'صيدلية الشام',
    categoryName: 'صيدليات',
    regionName: 'شارع النيل',
  ),
];

/// A poll is the fullest of the three story kinds, so it is the one to lay out.
const _serviceStory = Story(
  id: 9,
  type: StoryType.poll,
  hoursLeft: 18,
  service: StoryService(id: 1, name: 'الاسد'),
  poll: StoryPoll(
    id: 4,
    question: 'ما هو طبقك المفضل؟',
    totalVotes: 10,
    options: [
      StoryPollOption(id: 7, text: 'شاورما', votesCount: 7),
      StoryPollOption(id: 8, text: 'فلافل', votesCount: 3),
    ],
  ),
);

/// Opens the place profile directly; the service feed lists services, not the
/// place pages these layout checks target.
Future<void> _openPlaceProfile(WidgetTester tester) async {
  final context = tester.element(find.byType(HomePage));
  GoRouter.of(context).push('/place', extra: _places.first);
  await tester.pumpAndSettle();
}

/// The rails sit above the service list, so a short page has to be moved
/// before the feed is built at all.
Future<void> _scrollToFeed(WidgetTester tester) async {
  final cards = find.byType(ServiceCard);
  for (var step = 0; step < 8 && cards.evaluate().isEmpty; step++) {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  Locale locale = const Locale('ar'),
  double textScale = 1.0,
  bool tutorialCompleted = true,
  List<Story> stories = const [],
}) async {
  getIt.registerSingleton<LocaleRepository>(_MockLocaleRepository());
  getIt.registerSingleton<ThemeRepository>(_MockThemeRepository());
  getIt.registerSingleton<GetCurrentLocation>(_MockGetCurrentLocation());
  getIt.registerSingleton<HasLocationAccess>(_MockHasLocationAccess());
  getIt.registerSingleton<GetNearbyPlaces>(_MockGetNearbyPlaces());
  getIt.registerSingleton<PushTokenSource>(_MockPushTokenSource());
  getIt.registerSingleton<RegisterPushDevice>(_MockRegisterPushDevice());
  getIt.registerSingleton<UnregisterPushDevice>(_MockUnregisterPushDevice());
  getIt.registerSingleton<GetNotifications>(_MockGetNotifications());
  getIt.registerSingleton<MarkNotificationRead>(_MockMarkNotificationRead());
  getIt.registerSingleton<MarkAllNotificationsRead>(
    _MockMarkAllNotificationsRead(),
  );
  getIt.registerSingleton<PushInbox>(_MockPushInbox());
  getIt.registerSingleton<OnboardingRepository>(_MockOnboardingRepository());
  getIt.registerSingleton<StoriesSeenRepository>(_MockStoriesSeenRepository());
  getIt.registerSingleton<TutorialRepository>(_MockTutorialRepository());
  getIt.registerSingleton<GetRandomCategories>(_MockGetRandomCategories());
  getIt.registerSingleton<GetCategoryPage>(_MockGetCategoryPage());
  getIt.registerSingleton<GetBanners>(_MockGetBanners());
  getIt.registerSingleton<GetRandomRegions>(_MockGetRandomRegions());
  getIt.registerSingleton<GetRegionPage>(_MockGetRegionPage());
  getIt.registerSingleton<GetServicePage>(_MockGetServicePage());
  getIt.registerSingleton<ChatRepository>(_MockChatRepository());
  getIt.registerSingleton<TokenRepository>(_MockTokenRepository());
  getIt.registerSingleton<FavoritesRepository>(_MockFavoritesRepository());
  getIt.registerSingleton<EventRepository>(_MockEventRepository());
  when(
    () => getIt<EventRepository>().list(
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async =>
        const Success(WeekEventPage(events: [], hasMore: false, total: 0)),
  );
  getIt.registerSingleton<AuthRepository>(_MockAuthRepository());
  // An empty service-story listing leaves the stories row to the nearby places,
  // which is how these tests reach a place profile.
  getIt.registerSingleton<GetStoryFeed>(_MockGetStoryFeed());
  // A tap gathers the service's whole archive before the viewer opens; these
  // tests lay out what the strip hands over, so the archive holds no more.
  getIt.registerSingleton<GetServiceStoryFeed>(_MockGetServiceStoryFeed());

  when(
    () => getIt<LocaleRepository>().getLocaleCode(),
  ).thenAnswer((_) async => locale.languageCode);
  when(
    () => getIt<LocaleRepository>().saveLocaleCode(any()),
  ).thenAnswer((_) async {});
  when(
    () => getIt<ThemeRepository>().getThemeMode(),
  ).thenAnswer((_) async => 'light');
  when(
    () => getIt<ThemeRepository>().saveThemeMode(any()),
  ).thenAnswer((_) async {});
  when(() => getIt<TokenRepository>().getToken()).thenAnswer((_) async => null);
  when(
    () => getIt<TokenRepository>().saveToken(any()),
  ).thenAnswer((_) async {});
  when(() => getIt<TokenRepository>().clearToken()).thenAnswer((_) async {});
  when(
    () => getIt<FavoritesRepository>().add(any()),
  ).thenAnswer((_) async => const Success(FavoriteMutation(isFavorited: true)));
  when(() => getIt<FavoritesRepository>().remove(any())).thenAnswer(
    (_) async => const Success(FavoriteMutation(isFavorited: false)),
  );
  when(
    () => getIt<PushTokenSource>().currentToken(),
  ).thenAnswer((_) async => 'test-fcm-token');
  when(
    () => getIt<PushTokenSource>().onTokenRefresh,
  ).thenAnswer((_) => const Stream<String>.empty());
  when(
    () => getIt<PushTokenSource>().deviceId(),
  ).thenAnswer((_) async => 'test-device');
  when(
    () => getIt<PushTokenSource>().deviceName(),
  ).thenAnswer((_) async => 'Test Device');
  when(() => getIt<PushTokenSource>().platform).thenReturn('android');
  when(
    () => getIt<RegisterPushDevice>().call(any()),
  ).thenAnswer((_) async => const Success(RegisteredDevice(deviceId: 1)));
  when(
    () => getIt<UnregisterPushDevice>().call(any()),
  ).thenAnswer((_) async => const Success('Device unregistered'));
  when(() => getIt<GetNotifications>().call(any())).thenAnswer(
    (_) async =>
        const Success(NotificationPage(recipients: [], hasMore: false)),
  );
  when(
    () => getIt<MarkNotificationRead>().call(any()),
  ).thenAnswer((_) async => const Success('Notification marked as read'));
  when(
    () => getIt<MarkAllNotificationsRead>().call(any()),
  ).thenAnswer((_) async => const Success(0));
  when(
    () => getIt<PushInbox>().start(
      onMessage: any(named: 'onMessage'),
      onOpened: any(named: 'onOpened'),
    ),
  ).thenAnswer((_) async {});
  when(() => getIt<AuthRepository>().account()).thenAnswer((_) async => null);
  when(() => getIt<GetCurrentLocation>().call(any())).thenAnswer(
    (_) async => const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
  );
  when(() => getIt<HasLocationAccess>()()).thenAnswer((_) async => true);
  when(
    () => getIt<GetNearbyPlaces>().call(any()),
  ).thenAnswer((_) async => const Success(NearbyPlaces(places: _places)));
  when(
    () => getIt<OnboardingRepository>().hasCompleted(),
  ).thenAnswer((_) async => true);
  when(
    () => getIt<OnboardingRepository>().markCompleted(),
  ).thenAnswer((_) async {});
  when(
    () => getIt<StoriesSeenRepository>().getViewedIds(),
  ).thenAnswer((_) async => <String>{});
  when(
    () => getIt<StoriesSeenRepository>().saveViewedIds(any()),
  ).thenAnswer((_) async {});
  when(
    () => getIt<TutorialRepository>().hasCompleted(),
  ).thenAnswer((_) async => tutorialCompleted);
  when(
    () => getIt<TutorialRepository>().setCompleted(any()),
  ).thenAnswer((_) async {});
  when(
    () => getIt<GetRandomCategories>().call(any()),
  ).thenAnswer((_) async => const Success<List<ExploreCategory>>([]));
  when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
    (_) async => const Success(CategoryPage(categories: [], hasMore: false)),
  );
  when(
    () => getIt<GetBanners>().call(any()),
  ).thenAnswer((_) async => const Success<List<BannerAd>>([]));
  when(
    () => getIt<GetRandomRegions>().call(any()),
  ).thenAnswer((_) async => const Success<List<Region>>([]));
  when(() => getIt<GetRegionPage>().call(any())).thenAnswer(
    (_) async => const Success(RegionPage(regions: [], hasMore: false)),
  );
  when(() => getIt<GetServicePage>().call(any())).thenAnswer(
    (_) async =>
        const Success(ServicePage(services: _feedServices, hasMore: false)),
  );
  when(
    () => getIt<ChatRepository>().getMessages(
      placeId: any(named: 'placeId'),
      placeName: any(named: 'placeName'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => Success<List<ChatMessage>>([]));
  when(() => getIt<GetStoryFeed>().call(any())).thenAnswer(
    (_) async => Success(StoryFeed(stories: stories, hasMore: false)),
  );
  when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer(
    (_) async => Success(StoryFeed(stories: const [], hasMore: false)),
  );

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const DaliAlshamApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const NearbyPlacesParams(latitude: 0, longitude: 0));
    registerFallbackValue(const RandomCategoriesParams(locale: 'en'));
    registerFallbackValue(const CategoryPageParams(locale: 'en'));
    registerFallbackValue(const RandomRegionsParams(locale: 'en'));
    registerFallbackValue(const RegionPageParams(locale: 'en'));
    registerFallbackValue(
      const ServicePageParams(
        scope: ServiceScope.category,
        scopeId: 1,
        locale: 'en',
      ),
    );
    registerFallbackValue(<String>{});
    registerFallbackValue(const StoryFeedParams(locale: 'en'));
    registerFallbackValue(
      const ServiceStoryFeedParams(serviceId: 1, locale: 'en'),
    );
    registerFallbackValue(
      const RegisterDeviceParams(
        token: 'test-fcm-token',
        platform: 'android',
        deviceId: 'test-device',
        deviceName: 'Test Device',
      ),
    );
    registerFallbackValue(
      const UnregisterDeviceParams(token: 'test-fcm-token', locale: 'en'),
    );
    registerFallbackValue(
      const NotificationsParams(deviceToken: 'test-fcm-token', locale: 'en'),
    );
    registerFallbackValue(
      const MarkNotificationReadParams(
        deviceToken: 'test-fcm-token',
        recipientId: 1,
      ),
    );
    registerFallbackValue(
      const MarkAllNotificationsReadParams(deviceToken: 'test-fcm-token'),
    );
  });

  tearDown(() => resetDependencies());

  test('the home rails use a portrait card', () {
    expect(ServicesRail.cardHeight, greaterThan(ServicesRail.cardWidth));
    expect(ServicesRail.imageAspectRatio, greaterThan(1));
  });

  testWidgets('splash wordmark scales down on a 320 width phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: SplashPage(onboarding: _MockOnboardingRepository())),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final wordmark = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == 'assets/images/text.png',
    );
    expect(wordmark, findsOneWidget);
    final rect = tester.getRect(wordmark);
    expect(rect.width, lessThanOrEqualTo(272));
    expect(rect.left, greaterThanOrEqualTo(24));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 568), Size(1024, 768)]) {
    testWidgets('home fits $size with large fonts', (tester) async {
      await _pump(tester, size: size, textScale: 2.0);

      // The rails push the service list below the fold on a short page.
      await _scrollToFeed(tester);
      expect(find.byType(ServiceCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the whole feed scrolls as one page', (tester) async {
    // Short enough viewport that the feed overflows it.
    await _pump(tester, size: const Size(400, 300));
    expect(find.byType(RefreshIndicator), findsOneWidget);

    final scrollable = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    expect(tester.state<ScrollableState>(scrollable.first).position.pixels, 0);

    await _scrollToFeed(tester);

    // The cards came with the page: one scroll view holds the whole feed.
    expect(
      tester.state<ScrollableState>(scrollable.first).position.pixels,
      greaterThan(0),
    );
    expect(find.byType(ServiceCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the feed card keeps its heart in the corner', (tester) async {
    await _pump(tester, size: const Size(400, 800), locale: const Locale('en'));
    await _scrollToFeed(tester);

    final card = find.byType(ServiceCard).first;
    final heart = find.descendant(
      of: card,
      matching: find.byType(FavoriteButton),
    );
    expect(heart, findsOneWidget);

    final cardRect = tester.getRect(card);
    final heartRect = tester.getRect(heart);
    // The card's new border keeps the heart a few pixels inside its corner.
    expect(heartRect.top - cardRect.top, inInclusiveRange(0, 6));
    expect(cardRect.right - heartRect.right, inInclusiveRange(0, 6));
    // The heart is on the card, not over the photo at the far side.
    expect(heartRect.left, greaterThan(cardRect.left + 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('home content is capped and centered on desktop', (tester) async {
    await _pump(tester, size: const Size(1920, 1080));
    // Even a monitor this wide does not reach the list without scrolling.
    await _scrollToFeed(tester);
    final card = tester.getRect(find.byType(ServiceCard).first);
    expect(card.width, lessThanOrEqualTo(720));
    expect(card.center.dx, closeTo(960, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('details fit a tablet', (tester) async {
    await _pump(tester, size: const Size(1024, 768));
    await _openPlaceProfile(tester);
    expect(find.byType(PlaceDetailsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('business profile fits a small phone with large text', (
    tester,
  ) async {
    await _pump(tester, size: const Size(320, 640), textScale: 2);
    await _openPlaceProfile(tester);
    expect(find.byType(PlaceDetailsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a service story fits a tablet', (tester) async {
    await _pump(
      tester,
      size: const Size(1024, 768),
      stories: const [_serviceStory],
    );
    await tester.tap(find.byKey(const ValueKey('story-card-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ServiceStoriesPage), findsOneWidget);
    expect(find.text('ما هو طبقك المفضل؟'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tour card fits a desktop monitor', (tester) async {
    await _pump(tester, size: const Size(1920, 1080), tutorialCompleted: false);
    expect(find.byType(FeatureTour), findsOneWidget);
    final card = tester
        .widgetList<Material>(
          find.descendant(
            of: find.byType(FeatureTour),
            matching: find.byType(Material),
          ),
        )
        .firstWhere((material) => material.elevation == 8);
    expect(tester.getSize(find.byWidget(card)).width, lessThanOrEqualTo(460));
    expect(tester.takeException(), isNull);
  });
}
