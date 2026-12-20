import 'package:dali_alsham/core/icons/app_icons.dart';
import 'dart:async';
import 'dart:convert' show base64Decode;
import 'dart:typed_data';

import 'package:dali_alsham/app/app.dart';
import 'package:dali_alsham/app/app_bottom_bar.dart';
import 'package:dali_alsham/core/animation/app_motion.dart';
import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/locale_repository.dart';
import 'package:dali_alsham/core/settings/domain/theme_repository.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/translation/translation_service.dart';
import 'package:dali_alsham/core/maps/place_search_service.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/core/widgets/radial_reveal.dart';
import 'package:dali_alsham/core/widgets/shimmer.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/auth/domain/entities/auth_outcome.dart';
import 'package:dali_alsham/features/auth/domain/entities/auth_session.dart';
import 'package:dali_alsham/features/auth/domain/entities/auth_user.dart';
import 'package:dali_alsham/features/auth/domain/entities/credentials.dart';
import 'package:dali_alsham/features/auth/domain/entities/join_request.dart';
import 'package:dali_alsham/features/auth/domain/entities/registration.dart';
import 'package:dali_alsham/features/auth/domain/repositories/auth_repository.dart';
import 'package:dali_alsham/features/auth/presentation/pages/login_page.dart';
import 'package:dali_alsham/features/auth/presentation/pages/register_page.dart';
import 'package:dali_alsham/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:dali_alsham/features/banners/domain/entities/banner_ad.dart';
import 'package:dali_alsham/features/banners/domain/usecases/get_banners.dart';
import 'package:dali_alsham/features/categories/domain/entities/category_page.dart';
import 'package:dali_alsham/features/categories/domain/entities/explore_category.dart';
import 'package:dali_alsham/features/categories/domain/usecases/get_category_page.dart';
import 'package:dali_alsham/features/categories/domain/usecases/get_random_categories.dart';
import 'package:dali_alsham/features/categories/presentation/pages/categories_page.dart';
import 'package:dali_alsham/features/categories/presentation/widgets/category_rail.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation.dart';
import 'package:dali_alsham/features/conversations/domain/usecases/delete_conversation.dart';
import 'package:dali_alsham/features/conversations/domain/usecases/get_conversations.dart';
import 'package:dali_alsham/features/conversations/domain/usecases/start_conversation.dart';
import 'package:dali_alsham/features/conversations/presentation/pages/conversations_page.dart';
import 'package:dali_alsham/features/chat/domain/entities/chat_message.dart';
import 'package:dali_alsham/features/chat/domain/repositories/chat_repository.dart';
import 'package:dali_alsham/features/chat/presentation/pages/chat_page.dart';
import 'package:dali_alsham/features/events/presentation/widgets/week_events_carousel.dart';
import 'package:dali_alsham/features/favorites/domain/entities/favorite_mutation.dart';
import 'package:dali_alsham/features/favorites/domain/repositories/favorites_repository.dart';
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
import 'package:dali_alsham/features/notifications/presentation/pages/notifications_page.dart';
import 'package:dali_alsham/features/onboarding/domain/onboarding_repository.dart';
import 'package:dali_alsham/features/places/domain/entities/nearby_places.dart';
import 'package:dali_alsham/features/places/domain/entities/place.dart';
import 'package:dali_alsham/features/places/domain/entities/place_category.dart';
import 'package:dali_alsham/features/places/domain/repositories/stories_seen_repository.dart';
import 'package:dali_alsham/features/places/domain/usecases/get_nearby_places.dart';
import 'package:dali_alsham/features/places/presentation/pages/home_page.dart';
import 'package:dali_alsham/features/places/presentation/pages/place_details_page.dart';
import 'package:dali_alsham/features/places/presentation/pages/stories_page.dart';
import 'package:dali_alsham/features/places/presentation/widgets/advertise_bar.dart';
import 'package:dali_alsham/features/stories/domain/entities/story.dart';
import 'package:dali_alsham/features/stories/domain/entities/story_feed.dart';
import 'package:dali_alsham/features/stories/domain/usecases/get_service_story_feed.dart';
import 'package:dali_alsham/features/stories/domain/usecases/get_story_feed.dart';
import 'package:dali_alsham/features/stories/domain/usecases/record_story_view.dart';
import 'package:dali_alsham/features/stories/domain/usecases/vote_story_poll.dart';
import 'package:dali_alsham/features/stories/presentation/cubit/story_feed_cubit.dart';
import 'package:dali_alsham/features/stories/presentation/pages/service_stories_page.dart';
import 'package:dali_alsham/features/stories/presentation/pages/service_story_list_page.dart';
import 'package:dali_alsham/features/stories/presentation/story_counts.dart';
import 'package:dali_alsham/features/stories/presentation/story_posters.dart';
import 'package:dali_alsham/features/stories/presentation/widgets/story_strip.dart';
import 'package:dali_alsham/features/profile/domain/entities/avatar_file.dart';
import 'package:dali_alsham/features/auth/domain/entities/password_change.dart';
import 'package:dali_alsham/features/profile/domain/entities/profile_edit.dart';
import 'package:dali_alsham/features/profile/domain/repositories/avatar_picker.dart';
import 'package:dali_alsham/features/profile/domain/repositories/profile_repository.dart';
import 'package:dali_alsham/features/profile/presentation/pages/change_password_page.dart';
import 'package:dali_alsham/features/profile/presentation/pages/profile_page.dart';
import 'package:dali_alsham/features/vendor/domain/entities/contact_group.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_amenity.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_amenity_edit.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_amenity_gallery.dart';
import 'package:dali_alsham/features/vendor/domain/entities/contact_type.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_contact.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_contact_edit.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_image.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_image_gallery.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_product.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_product_edit.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_product_page.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_product_query.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_service.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_service_edit.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_story.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_story_edit.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/story_file_picker.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_amenity_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_contact_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_image_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_picker_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_product_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_story_repository.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_working_hours_repository.dart';
import 'package:dali_alsham/features/events/domain/entities/week_event.dart';
import 'package:dali_alsham/features/events/domain/repositories/event_repository.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_working_hours.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_event.dart';
import 'package:dali_alsham/features/vendor/domain/repositories/vendor_event_repository.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_working_hours_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_event_form_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_location_picker_page.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_amenities_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_amenity_form_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_contact_form_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_contacts_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_images_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_join_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_password_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_product_form_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_products_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_service_page.dart';
import 'package:dali_alsham/features/vendor/presentation/pages/vendor_story_form_page.dart';
import 'package:dali_alsham/features/regions/domain/entities/region.dart';
import 'package:dali_alsham/features/regions/domain/entities/region_page.dart';
import 'package:dali_alsham/features/regions/domain/usecases/get_random_regions.dart';
import 'package:dali_alsham/features/regions/domain/usecases/get_region_page.dart';
import 'package:dali_alsham/features/regions/presentation/pages/regions_page.dart';
import 'package:dali_alsham/features/regions/presentation/widgets/region_rail.dart';
import 'package:dali_alsham/features/services/domain/entities/service_summary.dart';
import 'package:dali_alsham/features/service_chat/domain/usecases/get_service_chat_conversations.dart';
import 'package:dali_alsham/features/service_chat/domain/usecases/start_service_chat.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/create_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/delete_service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_detail.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_images.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_product_categories.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_products.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/get_service_reviews.dart';
import 'package:dali_alsham/features/service_profile/domain/usecases/update_service_review.dart';
import 'package:dali_alsham/features/service_profile/presentation/widgets/service_hero.dart';
import 'package:dali_alsham/features/services/domain/entities/service_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_scope.dart';
import 'package:dali_alsham/features/services/domain/entities/service_search_query.dart';
import 'package:dali_alsham/features/services/domain/entities/service_sort.dart';
import 'package:dali_alsham/features/services/domain/usecases/get_nearby_services.dart';
import 'package:dali_alsham/features/services/domain/usecases/get_service_page.dart';
import 'package:dali_alsham/features/services/domain/usecases/search_services.dart';
import 'package:dali_alsham/features/services/presentation/pages/services_page.dart';
import 'package:dali_alsham/features/services/presentation/pages/services_search_page.dart';
import 'package:dali_alsham/features/services/presentation/widgets/nearby_rail.dart';
import 'package:dali_alsham/features/services/presentation/widgets/service_card.dart';
import 'package:dali_alsham/features/services/presentation/widgets/top_rated_rail.dart';
import 'package:dali_alsham/features/tutorial/domain/tutorial_repository.dart';
import 'package:dali_alsham/features/tutorial/presentation/feature_tour.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

/// The story viewer draws its close cross with Cupertino's mark; older slides
/// used the app icon. Either one is the way out.
Finder get _storyClose => find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      (widget.icon == CupertinoIcons.xmark ||
          widget.icon == AppIcons.close_rounded),
);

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

class _MockSearchServices extends Mock implements SearchServices {}

/// The service profile page is opened whole in the reveal test, so its own
/// use cases answer with a failure instead of reaching a network client.
class _MockGetServiceDetail extends Mock implements GetServiceDetail {}

class _MockGetServiceImages extends Mock implements GetServiceImages {}

class _MockGetServiceProducts extends Mock implements GetServiceProducts {}

class _MockGetServiceProductCategories extends Mock
    implements GetServiceProductCategories {}

class _MockGetServiceReviews extends Mock implements GetServiceReviews {}

class _MockGetNearbyServices extends Mock implements GetNearbyServices {}

class _MockCreateServiceReview extends Mock implements CreateServiceReview {}

class _MockUpdateServiceReview extends Mock implements UpdateServiceReview {}

class _MockDeleteServiceReview extends Mock implements DeleteServiceReview {}

class _MockGetServiceChatConversations extends Mock
    implements GetServiceChatConversations {}

class _MockStartServiceChat extends Mock implements StartServiceChat {}

class _MockGetStoryFeed extends Mock implements GetStoryFeed {}

class _MockGetServiceStoryFeed extends Mock implements GetServiceStoryFeed {}

class _MockRecordStoryView extends Mock implements RecordStoryView {}

class _MockVoteStoryPoll extends Mock implements VoteStoryPoll {}

class _MockChatRepository extends Mock implements ChatRepository {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockFavoritesRepository extends Mock implements FavoritesRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockAvatarPicker extends Mock implements AvatarPicker {}

class _MockVendorRepository extends Mock implements VendorRepository {}

class _MockVendorPickerRepository extends Mock
    implements VendorPickerRepository {}

class _MockVendorContactRepository extends Mock
    implements VendorContactRepository {}

class _MockVendorImageRepository extends Mock
    implements VendorImageRepository {}

class _MockVendorProductRepository extends Mock
    implements VendorProductRepository {}

class _MockVendorAmenityRepository extends Mock
    implements VendorAmenityRepository {}

class _MockVendorStoryRepository extends Mock
    implements VendorStoryRepository {}

class _MockVendorWorkingHoursRepository extends Mock
    implements VendorWorkingHoursRepository {}

class _MockVendorEventRepository extends Mock
    implements VendorEventRepository {}

class _MockEventRepository extends Mock implements EventRepository {}

/// The public events the home carousel sees; tests set it before pumping.
List<WeekEvent> _stubbedHomeEvents = const [];

class _MockTranslationService extends Mock implements TranslationService {}

class _MockPlaceSearchService extends Mock implements PlaceSearchService {}

class _MockStoryFilePicker extends Mock implements StoryFilePicker {}

class _MockGetConversations extends Mock implements GetConversations {}

class _MockStartConversation extends Mock implements StartConversation {}

class _MockDeleteConversation extends Mock implements DeleteConversation {}

Future<void> _pumpSplash(
  WidgetTester tester, {
  bool onboardingCompleted = true,
  bool tutorialCompleted = true,
  Result<UserLocation>? location,
  Result<NearbyPlaces>? places,
  List<Story> stories = const [],
  Result<StoryFeed>? storyArchive,
  String? token,
  AuthUser? account,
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
  getIt.registerSingleton<SearchServices>(_MockSearchServices());
  getIt.registerSingleton<GetStoryFeed>(_MockGetStoryFeed());
  getIt.registerSingleton<GetServiceStoryFeed>(_MockGetServiceStoryFeed());
  getIt.registerSingleton<RecordStoryView>(_MockRecordStoryView());
  getIt.registerSingleton<VoteStoryPoll>(_MockVoteStoryPoll());
  getIt.registerSingleton<ChatRepository>(_MockChatRepository());
  getIt.registerSingleton<TokenRepository>(_MockTokenRepository());
  getIt.registerSingleton<FavoritesRepository>(_MockFavoritesRepository());
  getIt.registerSingleton<AuthRepository>(_MockAuthRepository());
  getIt.registerSingleton<ProfileRepository>(_MockProfileRepository());
  getIt.registerSingleton<AvatarPicker>(_MockAvatarPicker());
  getIt.registerSingleton<VendorRepository>(_MockVendorRepository());
  getIt.registerSingleton<VendorPickerRepository>(
    _MockVendorPickerRepository(),
  );
  getIt.registerSingleton<VendorContactRepository>(
    _MockVendorContactRepository(),
  );
  getIt.registerSingleton<VendorImageRepository>(_MockVendorImageRepository());
  getIt.registerSingleton<VendorProductRepository>(
    _MockVendorProductRepository(),
  );
  getIt.registerSingleton<VendorAmenityRepository>(
    _MockVendorAmenityRepository(),
  );
  getIt.registerSingleton<VendorStoryRepository>(_MockVendorStoryRepository());
  getIt.registerSingleton<VendorWorkingHoursRepository>(
    _MockVendorWorkingHoursRepository(),
  );
  getIt.registerSingleton<VendorEventRepository>(_MockVendorEventRepository());
  getIt.registerSingleton<EventRepository>(_MockEventRepository());
  getIt.registerSingleton<TranslationService>(_MockTranslationService());
  getIt.registerSingleton<PlaceSearchService>(_MockPlaceSearchService());
  getIt.registerSingleton<StoryFilePicker>(_MockStoryFilePicker());
  getIt.registerSingleton<GetConversations>(_MockGetConversations());
  getIt.registerSingleton<StartConversation>(_MockStartConversation());
  getIt.registerSingleton<DeleteConversation>(_MockDeleteConversation());

  when(
    () => getIt<LocaleRepository>().getLocaleCode(),
  ).thenAnswer((_) async => 'en');
  when(
    () => getIt<LocaleRepository>().saveLocaleCode(any()),
  ).thenAnswer((_) async {});
  when(
    () => getIt<ThemeRepository>().getThemeMode(),
  ).thenAnswer((_) async => 'system');
  when(
    () => getIt<ThemeRepository>().saveThemeMode(any()),
  ).thenAnswer((_) async {});
  // Storage that answers what it was last handed, so signing in or out moves
  // every screen that switches on a bearer token.
  var storedToken = token;
  when(
    () => getIt<TokenRepository>().getToken(),
  ).thenAnswer((_) async => storedToken);
  when(() => getIt<TokenRepository>().saveToken(any())).thenAnswer((
    invocation,
  ) async {
    storedToken = invocation.positionalArguments.single as String;
  });
  when(() => getIt<TokenRepository>().clearToken()).thenAnswer((_) async {
    storedToken = null;
  });
  when(
    () => getIt<FavoritesRepository>().add(any()),
  ).thenAnswer((_) async => const Success(FavoriteMutation(isFavorited: true)));
  when(() => getIt<FavoritesRepository>().remove(any())).thenAnswer(
    (_) async => const Success(FavoriteMutation(isFavorited: false)),
  );
  // The push identity this install reports, and the empty delivery list the
  // bell reads until a test hands it something to show.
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
    () => getIt<GetConversations>().call(any()),
  ).thenAnswer((_) async => const Success<List<Conversation>>([]));
  when(
    () => getIt<PushInbox>().start(
      onMessage: any(named: 'onMessage'),
      onOpened: any(named: 'onOpened'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => getIt<AuthRepository>().account(),
  ).thenAnswer((_) async => account);
  when(
    () => getIt<AuthRepository>().signOut(),
  ).thenAnswer((_) => getIt<TokenRepository>().clearToken());
  when(() => getIt<AuthRepository>().login(any())).thenAnswer(
    (_) async => const FailureResult(
      ServerFailure('These credentials do not match our records.'),
    ),
  );
  when(() => getIt<AuthRepository>().register(any())).thenAnswer(
    (_) async => const FailureResult(
      ServerFailure('The mobile has already been taken.'),
    ),
  );
  when(
    () => getIt<ProfileRepository>().load(any()),
  ).thenAnswer((_) async => const Success(_profile));
  when(
    () => getIt<ProfileRepository>().update(
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_profile));
  when(
    () => getIt<ProfileRepository>().uploadAvatar(
      file: any(named: 'file'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async =>
        const Success('https://dalildimashq.com/storage/avatars/99.jpg'),
  );
  when(
    () => getIt<ProfileRepository>().removeAvatar(),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<ProfileRepository>().changePassword(any()),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<ProfileRepository>().deleteAccount(any()),
  ).thenAnswer((_) async => const Success<void>(null));
  when(() => getIt<AvatarPicker>().pick()).thenAnswer((_) async => null);
  when(
    () => getIt<StoryFilePicker>().pickImage(),
  ).thenAnswer((_) async => null);
  when(
    () => getIt<StoryFilePicker>().pickVideo(),
  ).thenAnswer((_) async => null);
  when(
    () => getIt<VendorStoryRepository>().add(
      edit: any(named: 'edit'),
      file: any(named: 'file'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_postedStory));
  when(
    () => getIt<VendorRepository>().load(any()),
  ).thenAnswer((_) async => const Success(_vendorService));
  when(
    () => getIt<VendorRepository>().update(
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorRepository>().removeMainImage(),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorRepository>().changePassword(any()),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorPickerRepository>().regions(
      locale: any(named: 'locale'),
      query: any(named: 'query'),
    ),
  ).thenAnswer(
    (_) async => const Success(<Region>[
      Region(id: 1, name: 'المزة'),
      Region(id: 2, name: 'ابن العماد'),
    ]),
  );
  when(
    () => getIt<VendorPickerRepository>().categories(
      locale: any(named: 'locale'),
      query: any(named: 'query'),
    ),
  ).thenAnswer(
    (_) async =>
        const Success(<ExploreCategory>[ExploreCategory(id: 4, name: 'مطاعم')]),
  );
  when(
    () =>
        getIt<VendorContactRepository>().contacts(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(_contactGroups));
  when(
    () => getIt<VendorContactRepository>().types(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(_contactTypes));
  when(
    () => getIt<VendorContactRepository>().add(
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_whatsappContact));
  when(
    () => getIt<VendorContactRepository>().update(
      id: any(named: 'id'),
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_whatsappContact));
  when(
    () => getIt<VendorContactRepository>().remove(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorContactRepository>().setPrimary(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_primaryPhone));
  // The vendor's own photo set: the gallery, the limit it carries, and the two
  // deletions.
  when(
    () => getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(_vendorImages));
  when(
    () => getIt<VendorImageRepository>().add(
      file: any(named: 'file'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_vendorImageAdded));
  when(
    () => getIt<VendorImageRepository>().remove(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorImageRepository>().clear(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(2));
  // The vendor's own products: the listing answers page by page and records
  // every query it was sent, the categories the form picks from, and the three
  // writes.
  _productRequests.clear();
  when(() => getIt<VendorProductRepository>().products(any())).thenAnswer((
    invocation,
  ) async {
    _productRequests.add(
      invocation.positionalArguments.single as VendorProductQuery,
    );
    return const Success(_vendorProducts);
  });
  when(
    () => getIt<VendorProductRepository>().categories(
      locale: any(named: 'locale'),
      query: any(named: 'query'),
    ),
  ).thenAnswer(
    (_) async => const Success(<ExploreCategory>[
      ExploreCategory(id: 4, name: 'مقاهي'),
      ExploreCategory(id: 5, name: 'حلويات'),
    ]),
  );
  when(
    () => getIt<VendorProductRepository>().add(
      edit: any(named: 'edit'),
      image: any(named: 'image'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_coffeeProduct));
  when(
    () => getIt<VendorProductRepository>().update(
      id: any(named: 'id'),
      edit: any(named: 'edit'),
      image: any(named: 'image'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_juiceProduct));
  when(
    () => getIt<VendorProductRepository>().remove(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  // What the vendor offers: the read carries the limit, and the four writes
  // answer with the line they stored.
  when(
    () =>
        getIt<VendorAmenityRepository>().gallery(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(_vendorAmenities));
  // No test reaches the translation endpoint unless it stubs an answer.
  when(
    () => getIt<TranslationService>().translate(
      text: any(named: 'text'),
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).thenAnswer((_) async => null);
  when(
    () => getIt<PlaceSearchService>().search(
      any(),
      language: any(named: 'language'),
    ),
  ).thenAnswer((_) async => const []);
  when(
    () => getIt<VendorEventRepository>().list(
      status: any(named: 'status'),
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async =>
        const Success(VendorEventPage(events: [], hasMore: false, total: 0)),
  );
  when(
    () => getIt<VendorEventRepository>().bookings(
      id: any(named: 'id'),
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async => const Success(
      VendorEventBookings(
        eventId: 0,
        eventTitle: '',
        bookings: [],
        hasMore: false,
        total: 0,
      ),
    ),
  );
  when(
    () => getIt<VendorEventRepository>().delete(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<EventRepository>().list(
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async => Success(
      WeekEventPage(
        events: _stubbedHomeEvents,
        hasMore: false,
        total: _stubbedHomeEvents.length,
      ),
    ),
  );
  when(
    () => getIt<EventRepository>().myBookings(
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async => const Success(
      UserEventBookingPage(bookings: [], hasMore: false, total: 0),
    ),
  );
  when(
    () => getIt<VendorAmenityRepository>().add(
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_hallAmenity));
  when(
    () => getIt<VendorAmenityRepository>().update(
      id: any(named: 'id'),
      edit: any(named: 'edit'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success(_hallAmenity));
  when(
    () => getIt<VendorAmenityRepository>().remove(
      id: any(named: 'id'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => const Success<void>(null));
  when(
    () => getIt<VendorAmenityRepository>().clear(locale: any(named: 'locale')),
  ).thenAnswer((_) async => const Success(2));
  when(() => getIt<GetCurrentLocation>().call(any())).thenAnswer(
    (_) async => location ?? const FailureResult(LocationPermissionFailure()),
  );
  when(() => getIt<HasLocationAccess>()()).thenAnswer((_) async => false);
  when(
    () => getIt<GetNearbyPlaces>().call(any()),
  ).thenAnswer((_) async => places ?? const Success(NearbyPlaces(places: [])));
  when(
    () => getIt<OnboardingRepository>().hasCompleted(),
  ).thenAnswer((_) async => onboardingCompleted);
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
    (_) async => const Success(ServicePage(services: [], hasMore: false)),
  );
  _searchLog.clear();
  StoryPosterCache.instance.clear();
  StoryCountProbe.instance.clear();
  when(() => getIt<SearchServices>().call(any())).thenAnswer((
    invocation,
  ) async {
    _searchLog.add(invocation.positionalArguments.single as ServiceSearchQuery);
    return const Success(ServicePage(services: [], hasMore: false));
  });
  // An empty listing leaves the stories row out; a test that hands stories
  // fills the row.
  when(() => getIt<GetStoryFeed>().call(any())).thenAnswer(
    (_) async => Success(StoryFeed(stories: stories, hasMore: false)),
  );
  // A signed-in reader's view and vote both land, unless a test says otherwise.
  when(
    () => getIt<RecordStoryView>().call(any()),
  ).thenAnswer((_) async => const Success('View recorded'));
  when(
    () => getIt<VoteStoryPoll>().call(any()),
  ).thenAnswer((_) async => const Success('Vote recorded'));
  // The archive behind a service's story. By default the service has posted
  // nothing beyond the page the strip shows, so a tap plays the strip's own
  // set; a test that gathers a whole archive says so itself.
  when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer(
    (_) async =>
        storyArchive ?? Success(StoryFeed(stories: const [], hasMore: false)),
  );
  when(
    () => getIt<ChatRepository>().getMessages(
      placeId: any(named: 'placeId'),
      placeName: any(named: 'placeName'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((_) async => Success<List<ChatMessage>>([]));
  when(
    () => getIt<ChatRepository>().sendMessage(
      placeId: any(named: 'placeId'),
      text: any(named: 'text'),
    ),
  ).thenAnswer(
    (_) async => Success(
      ChatMessage(
        id: 'local/1',
        author: '',
        text: 'placeholder',
        createdAt: DateTime(2026, 10, 27, 21),
        isMine: true,
      ),
    ),
  );

  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const DaliAlshamApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _pumpApp(
  WidgetTester tester, {
  bool tutorialCompleted = true,
  Result<UserLocation>? location,
  Result<NearbyPlaces>? places,
  List<Story> stories = const [],
  Result<StoryFeed>? storyArchive,
  String? token,
  AuthUser? account,
}) async {
  await _pumpSplash(
    tester,
    tutorialCompleted: tutorialCompleted,
    location: location,
    places: places,
    stories: stories,
    storyArchive: storyArchive,
    token: token,
    account: account,
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// A poll, a clip and a picture, as the public listing hands them to the strip.
const _serviceStories = [
  Story(
    id: 5,
    type: StoryType.poll,
    caption: 'عرض جديد اليوم',
    hoursLeft: 21,
    service: StoryService(id: 1, name: 'الاسد'),
    poll: StoryPoll(
      id: 2,
      question: 'ما هو طبقك المفضل؟',
      totalVotes: 10,
      options: [
        StoryPollOption(id: 4, text: 'شاورما', votesCount: 7),
        StoryPollOption(id: 5, text: 'فلافل', votesCount: 3),
      ],
    ),
  ),
  Story(
    id: 3,
    type: StoryType.video,
    videoUrl: 'https://dalildimashq.com/storage/stories/3.mp4',
    service: StoryService(id: 1, name: 'الاسد'),
  ),
  Story(
    id: 2,
    type: StoryType.image,
    imageUrl: 'https://dalildimashq.com/storage/stories/2.png',
    caption: 'عرض جديد اليوم',
    service: StoryService(id: 1, name: 'الاسد'),
  ),
];

/// Everything one service posted, which is the set the strip mixed together and
/// the feed cut off after its newest page.
const _serviceArchive = [
  Story(
    id: 6,
    type: StoryType.poll,
    caption: 'عرض جديد اليوم',
    hoursLeft: 23,
    service: StoryService(id: 1, name: 'الاسد'),
    poll: StoryPoll(
      id: 3,
      question: 'ما هو طبقك المفضل؟',
      totalVotes: 0,
      options: [
        StoryPollOption(id: 8, text: 'شاورما', votesCount: 0),
        StoryPollOption(id: 9, text: 'فلافل', votesCount: 0),
        StoryPollOption(id: 10, text: 'برجر', votesCount: 0),
      ],
    ),
  ),
  Story(
    id: 4,
    type: StoryType.poll,
    caption: 'عرض جديد اليوم',
    hoursLeft: 22,
    service: StoryService(id: 1, name: 'الاسد'),
    poll: StoryPoll(
      id: 1,
      question: 'متى تزورنا؟',
      totalVotes: 1,
      options: [
        StoryPollOption(id: 1, text: 'صباحاً', votesCount: 1),
        StoryPollOption(id: 2, text: 'مساءً', votesCount: 0),
      ],
    ),
  ),
  Story(
    id: 3,
    type: StoryType.video,
    videoUrl: 'https://dalildimashq.com/storage/stories/3.mp4',
    caption: 'عرض جديد اليوم',
    hoursLeft: 21,
    service: StoryService(id: 1, name: 'الاسد'),
  ),
  Story(
    id: 2,
    type: StoryType.image,
    imageUrl: 'https://dalildimashq.com/storage/stories/2.png',
    caption: 'عرض جديد اليوم',
    hoursLeft: 20,
    service: StoryService(id: 1, name: 'الاسد'),
  ),
];

/// Out of the strip and into the viewer. A tap gathers the service's whole
/// archive first, so a test that wants one says so before calling this.
Future<void> _openServiceViewer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('story-card-5')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// From the viewer, through the story's service row, into the archive behind it.
Future<void> _openServiceArchive(WidgetTester tester) async {
  await _openServiceViewer(tester);
  // The viewer's header row is the way into the service behind the story.
  await tester.tap(find.text('الاسد').first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// The whole set one service posted, newest first: the three the strip mixed
/// together, plus the older ones its page cut off.
const _serviceWholeSet = [
  Story(
    id: 5,
    type: StoryType.poll,
    caption: 'عرض جديد اليوم',
    hoursLeft: 21,
    service: StoryService(id: 1, name: 'الاسد'),
    poll: StoryPoll(
      id: 2,
      question: 'ما هو طبقك المفضل؟',
      totalVotes: 10,
      options: [
        StoryPollOption(id: 4, text: 'شاورما', votesCount: 7),
        StoryPollOption(id: 5, text: 'فلافل', votesCount: 3),
      ],
    ),
  ),
  Story(
    id: 4,
    type: StoryType.poll,
    caption: 'عرض جديد اليوم',
    hoursLeft: 22,
    service: StoryService(id: 1, name: 'الاسد'),
    poll: StoryPoll(
      id: 1,
      question: 'متى تزورنا؟',
      totalVotes: 1,
      options: [
        StoryPollOption(id: 1, text: 'صباحاً', votesCount: 1),
        StoryPollOption(id: 2, text: 'مساءً', votesCount: 0),
      ],
    ),
  ),
  Story(
    id: 3,
    type: StoryType.video,
    videoUrl: 'https://dalildimashq.com/storage/stories/3.mp4',
    service: StoryService(id: 1, name: 'الاسد'),
  ),
  Story(
    id: 2,
    type: StoryType.image,
    imageUrl: 'https://dalildimashq.com/storage/stories/2.png',
    caption: 'عرض جديد اليوم',
    service: StoryService(id: 1, name: 'الاسد'),
  ),
];

/// The page that follows it, which the strip never showed at all.
const _serviceWholeSetNextPage = [
  Story(
    id: 1,
    type: StoryType.image,
    imageUrl: 'https://dalildimashq.com/storage/stories/1.png',
    caption: 'خصم على القائمة',
    hoursLeft: 8,
    service: StoryService(id: 1, name: 'الاسد'),
  ),
];

/// The service's archive as a tap gathers it: [pages] answered one after
/// another, each offering the next until the last, which offers none.
void _stubArchivePages(List<List<Story>> pages, {Failure? failure}) {
  when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer((
    invocation,
  ) async {
    if (failure != null) return FailureResult<StoryFeed>(failure);
    final params =
        invocation.positionalArguments.single as ServiceStoryFeedParams;
    final index = params.page - 1;
    final follows = index + 1 < pages.length;
    return Success(
      StoryFeed(
        stories: index < pages.length ? pages[index] : const <Story>[],
        hasMore: follows,
        nextPage: follows ? params.page + 1 : null,
      ),
    );
  });
}

/// Opens the place profile directly; the home feed lists services, not the
/// place pages these tests target.
Future<void> _openPlaceProfile(WidgetTester tester, Place place) async {
  final context = tester.element(find.byType(HomePage));
  GoRouter.of(context).push('/place', extra: place);
  await tester.pumpAndSettle();
}

/// The home top-rated rail shares [GetServicePage] with the listing pages, so
/// the listing request is the most recent one rather than the only one.
ServicePageParams _lastServicePageRequest() => _servicePageRequests.last;

Iterable<ServicePageParams> get _servicePageRequests => verify(
  () => getIt<GetServicePage>().call(captureAny()),
).captured.cast<ServicePageParams>();

/// The home feed carries two short listings at once, so a rail test names the
/// scope whose request it wants to read.
ServicePageParams _lastServicePageRequestOf(ServiceScope scope) =>
    _servicePageRequests.lastWhere((params) => params.scope == scope);

/// Two rows the feed under the search field can be counted against.
const _feedServices = [
  ServiceSummary(
    id: 5,
    name: 'Nawfara Cafe',
    categoryName: 'Cafés',
    regionName: 'Al Fazari',
    distanceText: '400 m',
  ),
  ServiceSummary(
    id: 6,
    name: 'Al Baraka Bakery',
    categoryName: 'Bakeries',
    regionName: 'Barzeh',
    distanceText: '1 km',
  ),
];

/// The feed shares [GetServicePage] with both rails and answers page by page,
/// so a feed test replies per scope and then asks the page to reload.
Future<void> _stubFeed(
  WidgetTester tester, {
  List<ServiceSummary>? firstPage,
  List<ServiceSummary>? secondPage,
  Failure? failure,
}) async {
  when(() => getIt<GetServicePage>().call(any())).thenAnswer((
    invocation,
  ) async {
    final params = invocation.positionalArguments.single as ServicePageParams;
    if (params.scope != ServiceScope.nearby) {
      return const Success(ServicePage(services: [], hasMore: false));
    }
    if (failure != null) return FailureResult(failure);
    if (params.page > 1) {
      return Success(
        ServicePage(services: secondPage ?? const [], hasMore: false),
      );
    }
    return Success(
      ServicePage(
        services: firstPage ?? _feedServices,
        hasMore: secondPage != null,
        nextPage: secondPage != null ? 2 : null,
      ),
    );
  });

  await _refreshHome(tester);
  await tester.pumpAndSettle();
}

/// The rows each home listing keeps between one pull and the next. The rail
/// and the list under the search field read the same nearby page, and the rest
/// of the directory answers with nothing, as it did before the pull.
List<ServiceSummary> _keptRows(ServicePageParams params) =>
    switch (params.scope) {
      ServiceScope.nearby || ServiceScope.topRated => _feedServices,
      _ => const <ServiceSummary>[],
    };

/// The header filter shares [GetServicePage] with the feed and the rails, so a
/// region test answers per scope too: the region page carries its own place.
void _stubRegionFeed() {
  when(() => getIt<GetServicePage>().call(any())).thenAnswer((
    invocation,
  ) async {
    final params = invocation.positionalArguments.single as ServicePageParams;
    return switch (params.scope) {
      ServiceScope.region => const Success(
        ServicePage(
          services: [ServiceSummary(id: 88, name: 'Mazzeh Grill')],
          hasMore: false,
        ),
      ),
      ServiceScope.nearby => const Success(
        ServicePage(services: _feedServices, hasMore: false),
      ),
      _ => const Success(ServicePage(services: [], hasMore: false)),
    };
  });
}

/// A row of the sheet the header filter opens. The page behind the sheet can
/// carry the same words in its title, so the tap is aimed inside the sheet.
Finder _sheetOption(String name) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(name));

/// The showcase behind the tabs, answered per test so a refresh can hand back a
/// different set of categories.
void _stubCategories(List<ExploreCategory> categories) {
  when(
    () => getIt<GetRandomCategories>().call(any()),
  ).thenAnswer((_) async => Success<List<ExploreCategory>>(categories));
}

/// The pills sit above the list, and a short test window leaves them out of
/// reach; a tall one keeps every section of the home page laid out.
void _showWholeFeed(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Pulls the home feed down to trigger its pull-to-refresh, standing in for the
/// refresh button that used to sit in the app bar. Invokes the indicator's
/// `onRefresh` directly so the test does not depend on gesture timing.
Future<void> _refreshHome(WidgetTester tester) async {
  final indicator = tester.widget<RefreshIndicator>(
    find.byType(RefreshIndicator),
  );
  await indicator.onRefresh();
  await tester.pumpAndSettle();
}

/// Whether the tile with this key is drawn as the chosen one: only the chosen
/// tile carries the selection check badge.
bool _pillIsChosen(WidgetTester tester, String key) {
  final location = find.byKey(ValueKey(key));
  final icon = tester.widget<Icon>(
    find.descendant(of: location, matching: find.byType(Icon)),
  );
  return icon.color == Theme.of(tester.element(location)).colorScheme.onPrimary;
}

/// Only the search page asks [SearchServices] for anything, so the log is one
/// entry per trip from the field or from one of the four filters. A test that
/// reads it more than once would have to re-verify the same call, so the mock
/// writes it here instead.
final _searchLog = <ServiceSearchQuery>[];

ServiceSearchQuery _lastSearchRequest() => _searchLog.last;

/// Typing in the home field narrows the feed; the keyboard action hands the
/// words to the backend search instead.
Future<void> _openBackendSearch(WidgetTester tester, String words) async {
  await tester.enterText(find.byType(TextField), words);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

void _stubSearchResults(List<ServiceSummary> services, {int? nextPage}) {
  when(() => getIt<SearchServices>().call(any())).thenAnswer((
    invocation,
  ) async {
    _searchLog.add(invocation.positionalArguments.single as ServiceSearchQuery);
    return Success(
      ServicePage(
        services: services,
        hasMore: nextPage != null,
        nextPage: nextPage,
      ),
    );
  });
}

void _stubSearchFailure() {
  when(() => getIt<SearchServices>().call(any())).thenAnswer((
    invocation,
  ) async {
    _searchLog.add(invocation.positionalArguments.single as ServiceSearchQuery);
    return const FailureResult(ServerFailure());
  });
}

/// The two menus that do not need a pick list: the order and the rating. The
/// bar scrolls sideways, so the button is brought on screen first.
Future<void> _chooseFromMenu(
  WidgetTester tester,
  String buttonKey,
  String option,
) async {
  final button = find.byKey(ValueKey(buttonKey));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
}

const _imran = AuthUser(
  id: 12,
  fullName: 'Imran Alsalame',
  mobile: '0944444444',
  locale: 'en',
);

const _profile = AuthUser(
  id: 12,
  fullName: 'Imran Alsalame',
  mobile: '0944444444',
  gender: 'male',
  address: 'Straight Street',
  locale: 'en',
);

/// The same account, but flagged as a vendor — the only kind that owns a
/// service the `/vendor/service` endpoints edit.
const _vendorImran = AuthUser(
  id: 12,
  fullName: 'Imran Alsalame',
  mobile: '0944444444',
  locale: 'en',
  type: 'vendor',
);

const _vendorService = VendorService(
  id: 1,
  nameAr: 'الاسد',
  nameEn: 'amran',
  isMain: true,
  regionName: 'المزة',
  categoryName: 'مطاعم',
  addressAr: 'دمشق',
  addressEn: 'damascus',
  googleMapsUrl: 'https://maps.app.goo.gl/g22L9Fc5YDcy7FCC7',
  lat: 33,
  descriptionAr: 'عمران',
  descriptionEn: 'amran',
  subscriptionType: 'free',
  mainImage: 'https://dalildimashq.com/storage/join_requests/images/a.png',
);

/// The service after its cover picture is gone.
const _serviceWithoutImage = VendorService(
  id: 1,
  nameAr: 'الاسد',
  nameEn: 'amran',
  isMain: true,
  regionName: 'المزة',
  categoryName: 'مطاعم',
  addressAr: 'دمشق',
  addressEn: 'damascus',
  googleMapsUrl: 'https://maps.app.goo.gl/g22L9Fc5YDcy7FCC7',
  lat: 33,
  descriptionAr: 'عمران',
  descriptionEn: 'amran',
  subscriptionType: 'free',
);

final _picked = AvatarFile(
  bytes: Uint8List.fromList([1, 2, 3]),
  fileName: 'me.jpg',
);

/// The two pictures `GET /vendor/images` answers with. One still waits for an
/// admin, so only that tile carries the badge.
const _vendorImagePair = <VendorImage>[
  VendorImage(
    id: 1,
    url: 'https://dalildimashq.com/storage/vendor/images/1.png',
    isApproved: false,
    sortOrder: 1,
  ),
  VendorImage(
    id: 2,
    url: 'https://dalildimashq.com/storage/vendor/images/2.png',
    isApproved: true,
    sortOrder: 2,
  ),
];

const _vendorImages = VendorImageGallery(
  images: _vendorImagePair,
  maxAllowed: 20,
  canAdd: true,
);

/// The same set once the endpoint says there is no room for a third.
const _vendorImagesFull = VendorImageGallery(
  images: _vendorImagePair,
  maxAllowed: 2,
  canAdd: false,
);

/// A service with no pictures yet, and the one the upload endpoint echoes back.
const _vendorImagesEmpty = VendorImageGallery(
  images: <VendorImage>[],
  maxAllowed: 20,
  canAdd: true,
);

const _vendorImageAdded = VendorImage(
  id: 3,
  url: 'https://dalildimashq.com/storage/vendor/images/3.png',
  isApproved: false,
  sortOrder: 3,
);

/// The two rows `GET /vendor/products` answers with. One still waits for an
/// admin and is hidden, so only those carry a badge.
const _coffeeProduct = VendorProduct(
  id: 3,
  nameAr: 'قهوة',
  nameEn: 'Coffee',
  categoryId: 4,
  categoryName: 'مقاهي',
  price: 1200,
  quantity: 4,
  imageUrl: 'https://dalildimashq.com/storage/vendor/products/3.png',
);

const _juiceProduct = VendorProduct(
  id: 7,
  nameAr: 'عصير',
  price: 9000,
  quantity: 2,
  isApproved: true,
  isActive: false,
);

const _vendorProducts = VendorProductPage(
  products: [_coffeeProduct, _juiceProduct],
  hasMore: true,
  nextPage: 2,
  count: 21,
);

const _vendorProductsEmpty = VendorProductPage(
  products: <VendorProduct>[],
  hasMore: false,
);

/// Every listing request the products page made, so a filter test reads the
/// query that went out instead of only counting calls.
final _productRequests = <VendorProductQuery>[];

VendorProductQuery _lastProductRequest() => _productRequests.last;

/// The two lines `GET /vendor/amenities` answers with. One reached customers
/// and one still waits, so only the second carries a badge.
const _wifiAmenity = VendorAmenity(
  id: 1,
  nameAr: 'واي فاي',
  nameEn: 'Wi-Fi',
  isApproved: true,
  status: 'approved',
);

const _hallAmenity = VendorAmenity(
  id: 2,
  nameAr: 'قاعة اجتماعات',
  nameEn: 'Conference Rooms',
  isApproved: false,
  status: 'pending',
);

const _vendorAmenities = VendorAmenityGallery(
  amenities: [_wifiAmenity, _hallAmenity],
  maxAllowed: 20,
  canAdd: true,
);

/// The same set once the endpoint says there is no room for a third.
const _vendorAmenitiesFull = VendorAmenityGallery(
  amenities: [_wifiAmenity, _hallAmenity],
  maxAllowed: 2,
  canAdd: false,
);

/// A service that has offered nothing yet.
const _vendorAmenitiesEmpty = VendorAmenityGallery(
  amenities: <VendorAmenity>[],
  maxAllowed: 20,
  canAdd: true,
);

/// The lines `GET /vendor/contacts` groups, and the two types the form offers.
/// Every row carries its group's label; the repository fills it in because the
/// reply names the type only once, on the group.
const _contactGroups = [
  ContactGroup(
    type: 'phone',
    typeLabel: 'هاتف',
    contacts: [
      VendorContact(
        id: 2,
        type: 'phone',
        typeLabel: 'هاتف',
        value: '0999111222',
        isPrimary: true,
      ),
      VendorContact(
        id: 3,
        type: 'phone',
        typeLabel: 'هاتف',
        value: '0999111333',
      ),
    ],
  ),
  ContactGroup(
    type: 'email',
    typeLabel: 'بريد إلكتروني',
    contacts: [
      VendorContact(
        id: 6,
        type: 'email',
        typeLabel: 'بريد إلكتروني',
        value: 'amran1@gmail.com',
      ),
    ],
  ),
];

const _contactTypes = [
  ContactType(value: 'phone', label: 'هاتف'),
  ContactType(value: 'whatsapp', label: 'واتساب'),
];

const _whatsappContact = VendorContact(
  id: 11,
  type: 'whatsapp',
  typeLabel: 'واتساب',
  value: '+9630933314349',
);

const _primaryPhone = VendorContact(
  id: 3,
  type: 'phone',
  value: '0999111333',
  isPrimary: true,
);

/// The signed-in route to the profile: the drawer greets the account by name,
/// and that greeting is the tile the page hangs off.
Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.byIcon(AppIcons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('drawer-account')));
  await tester.pumpAndSettle();
}

/// The fields live under the "Profile details" row, which starts collapsed.
Future<void> _openProfileDetails(WidgetTester tester) async {
  await _scrollAndTap(tester, 'profile-details-tile');
}

/// Password and account deletion live in the profile's settings sheet.
Future<void> _openProfileSettings(WidgetTester tester) async {
  await _scrollAndTap(tester, 'profile-settings-tile');
}

/// The vendor form is long, so its lower fields are scrolled into view before
/// they are typed into — a tap on an off-screen field would miss.
Future<void> _scrollAndEnter(
  WidgetTester tester,
  String key,
  String text,
) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.enterText(finder, text);
}

Future<void> _openVendorJoin(WidgetTester tester) async {
  await tester.tap(find.byIcon(AppIcons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('drawer-vendor-join')));
  await tester.pumpAndSettle();
}

Future<void> _fillJoinAccount(WidgetTester tester) async {
  await _scrollAndEnter(tester, 'join-full-name', 'Imran Alsalame');
  await _scrollAndEnter(tester, 'join-mobile', '0944444444');
  await _scrollAndEnter(tester, 'join-password', 'secret1');
  await _scrollAndEnter(tester, 'join-confirm', 'secret1');
}

Future<void> _pickJoinGender(WidgetTester tester) async {
  final option = find.text('Female');
  await tester.ensureVisible(option);
  await tester.pumpAndSettle();
  await tester.tap(option);
  await tester.pumpAndSettle();
}

/// Opens one of the two pick lists, types the search it sends as `q`, and takes
/// the row the list answers with.
Future<void> _chooseFromSheet(
  WidgetTester tester, {
  required String tileKey,
  required String search,
  required String option,
}) async {
  final tile = find.byKey(ValueKey(tileKey));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();

  await tester.enterText(find.byKey(const ValueKey('option-search')), search);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();

  // The typed search sits in the field above the list, so the same words can
  // be on screen twice; the row is the one inside a list tile.
  await tester.tap(find.widgetWithText(ListTile, option));
  await tester.pumpAndSettle();
}

Future<void> _openVendorHome(WidgetTester tester) async {
  await tester.tap(find.byIcon(AppIcons.menu));
  await tester.pumpAndSettle();
  final row = find.byKey(const ValueKey('drawer-vendor'));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _openVendorCard(WidgetTester tester, String cardKey) async {
  await _openVendorHome(tester);
  final card = find.byKey(ValueKey(cardKey));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _openVendorService(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-service');

Future<void> _openVendorContacts(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-contacts');

Future<void> _openVendorImages(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-images');

Future<void> _openVendorProducts(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-products');

Future<void> _openVendorAmenities(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-amenities');

Future<void> _openVendorStory(WidgetTester tester) =>
    _openVendorCard(tester, 'vendor-card-story');

/// The read answers with a different set per call, so a test can watch what the
/// page shows after a write asked for it again.
Future<void> _stubAmenityGallery(
  WidgetTester tester,
  VendorAmenityGallery gallery,
) async {
  when(
    () =>
        getIt<VendorAmenityRepository>().gallery(locale: any(named: 'locale')),
  ).thenAnswer((_) async => Success(gallery));
}

VendorEvent _concertEvent() => VendorEvent(
  id: 3,
  title: 'Music Concert',
  startsAt: DateTime(2026, 12, 8, 18),
  endsAt: DateTime(2026, 12, 8, 22),
  price: 50000,
  status: 'approved',
  remainingBookingSlots: 50,
);

void _stubEventList(List<VendorEvent> events) {
  when(
    () => getIt<VendorEventRepository>().list(
      status: any(named: 'status'),
      page: any(named: 'page'),
      perPage: any(named: 'perPage'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer(
    (_) async => Success(
      VendorEventPage(events: events, hasMore: false, total: events.length),
    ),
  );
}

/// The listing answers page by page, so a paging test replies with the second
/// set once the page asks for it and hands the first page back.
Future<void> _stubProductPages(
  WidgetTester tester, {
  required VendorProductPage firstPage,
  VendorProductPage? secondPage,
}) async {
  when(() => getIt<VendorProductRepository>().products(any())).thenAnswer((
    invocation,
  ) async {
    _productRequests.add(
      invocation.positionalArguments.single as VendorProductQuery,
    );
    final query = _productRequests.last;
    if (query.page > 1) {
      return Success(secondPage ?? _vendorProductsEmpty);
    }
    return Success(firstPage);
  });
}

/// The picture the vendor picks for a service photo.
final _pickedPhoto = AvatarFile(
  bytes: Uint8List.fromList([1, 2, 3]),
  fileName: 'shop.png',
);

/// A real 1×1 picture, because the product form previews what was picked before
/// it is uploaded and the preview has to decode.
final _pickedPng = AvatarFile(
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  ),
  fileName: 'coffee.png',
);

/// The story the endpoint answers a successful post with, still waiting for an
/// admin.
const _postedStory = VendorStory(
  id: 12,
  type: VendorStoryType.image,
  status: 'pending',
);

/// A clip needs no decoding, since the form only names the file it picked.
final _pickedClip = AvatarFile(
  bytes: Uint8List.fromList([1, 2, 3]),
  fileName: 'story.mp4',
);

/// The form opens empty for a new line ([editId] null) and filled for the one
/// whose id is given.
Future<void> _openContactForm(WidgetTester tester, {int? editId}) async {
  await tester.tap(
    find.byKey(
      ValueKey(editId == null ? 'contact-add' : 'contact-edit-$editId'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _chooseContactType(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const ValueKey('contact-type-tile')));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, label));
  await tester.pumpAndSettle();
}

Future<void> _fillContactForm(
  WidgetTester tester, {
  required String label,
  required String value,
}) async {
  await _chooseContactType(tester, label);
  await tester.enterText(
    find.byKey(const ValueKey('contact-value-field')),
    value,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('contact-save')));
  await tester.pumpAndSettle();
}

/// The vendor form carries nine fields, so its buttons sit below the fold in a
/// test window; they have to be scrolled to before they can be hit.
Future<void> _scrollAndTap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fillPasswords(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const ValueKey('current-password-field')),
    'secret1',
  );
  await tester.enterText(
    find.byKey(const ValueKey('new-password-field')),
    'secret2',
  );
  await tester.enterText(
    find.byKey(const ValueKey('confirm-password-field')),
    'secret2',
  );
  await tester.pump();
}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(<VendorWorkingDayEdit>[]);
    registerFallbackValue(
      VendorEventEdit(
        titleAr: '',
        startsAt: DateTime(2026),
        endsAt: DateTime(2026),
      ),
    );
    registerFallbackValue(const NearbyPlacesParams(latitude: 0, longitude: 0));
    registerFallbackValue(
      const UnregisterDeviceParams(token: 'token', locale: 'en'),
    );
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
    registerFallbackValue(
      const ServiceSearchQuery(text: 'Imran', locale: 'en'),
    );
    registerFallbackValue(const StoryFeedParams(locale: 'en'));
    registerFallbackValue(
      const ServiceStoryFeedParams(serviceId: 1, locale: 'en'),
    );
    registerFallbackValue(const StoryViewParams(storyId: 0, locale: 'en'));
    registerFallbackValue(
      const StoryPollVoteParams(storyId: 0, optionId: 0, locale: 'en'),
    );
    registerFallbackValue(<String>{});
    registerFallbackValue(
      const Credentials(login: '0944444444', password: 'secret1'),
    );
    registerFallbackValue(
      const Registration(
        fullName: 'Imran',
        mobile: '0944444444',
        password: 'secret1',
        gender: AuthGender.male,
      ),
    );
    registerFallbackValue(
      const JoinRequest(
        fullName: 'Imran',
        mobile: '0944444444',
        password: 'secret1',
        gender: AuthGender.male,
        regionId: 1,
        categoryId: 1,
        nameAr: 'الاسد',
        nameEn: 'Asad',
      ),
    );
    registerFallbackValue(
      const ProfileEdit(fullName: 'Imran', gender: AuthGender.male),
    );
    registerFallbackValue(AvatarFile(bytes: Uint8List(0), fileName: 'me.jpg'));
    registerFallbackValue(
      const VendorServiceEdit(nameAr: 'الاسد', nameEn: 'amran'),
    );
    registerFallbackValue(
      const VendorContactEdit(type: 'phone', value: '0999111222'),
    );
    registerFallbackValue(
      const VendorProductEdit(categoryId: 4, nameAr: 'قهوة', price: 1200),
    );
    registerFallbackValue(const VendorProductQuery(locale: 'en'));
    registerFallbackValue(const VendorAmenityEdit(nameAr: 'واي فاي'));
    registerFallbackValue(
      const VendorStoryEdit(type: VendorStoryType.image, captionAr: 'قهوة'),
    );
    registerFallbackValue(
      const PasswordChange(
        currentPassword: 'secret1',
        password: 'secret2',
        confirmation: 'secret2',
      ),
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

  tearDown(() {
    resetDependencies();
    _stubbedHomeEvents = const [];
  });

  testWidgets('shows the animated logo splash before the feed', (tester) async {
    await _pumpSplash(tester);

    expect(find.byKey(const ValueKey('splash-logo')), findsOneWidget);
    expect(find.text('Nearby places'), findsNothing);
  });

  testWidgets('shows onboarding on first launch', (tester) async {
    await _pumpSplash(tester, onboardingCompleted: false);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Dalil Dimashq'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Nearby places'), findsNothing);
    expect(
      tester.getSize(find.byType(Image)),
      tester.getSize(find.byType(Scaffold).first),
    );
  });

  testWidgets('skipping onboarding opens the feed', (tester) async {
    await _pumpSplash(tester, onboardingCompleted: false);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby places'), findsOneWidget);
    verify(() => getIt<OnboardingRepository>().markCompleted()).called(1);
  });

  testWidgets('shows the services feed under the search field', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Nearby places'), findsOneWidget);
    expect(find.text('Discover places around you'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('No services here yet'), findsOneWidget);
  });

  testWidgets('drawer holds language and theme controls', (tester) async {
    await _pumpApp(tester);

    expect(find.byIcon(AppIcons.translate_rounded), findsNothing);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-language')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-theme')), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('the drawer slides over the bottom bar', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    final drawer = tester.getRect(find.byType(Drawer));
    final bar = tester.getRect(find.byType(AppBottomBar));

    expect(
      drawer.bottom,
      bar.bottom,
      reason:
          'the drawer reaches the bottom of the screen, not the top of '
          'the bar',
    );
    expect(drawer.top, lessThan(bar.top));
  });

  testWidgets('drawer toggles dark mode and persists it', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

    expect(brightness(), Brightness.light);

    await tester.tap(find.byKey(const ValueKey('drawer-theme')));
    await tester.pumpAndSettle();

    expect(brightness(), Brightness.dark);
    verify(() => getIt<ThemeRepository>().saveThemeMode('dark')).called(1);
  });

  testWidgets('drawer switches the app language', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drawer-language')));
    await tester.pumpAndSettle();

    expect(find.text('الأماكن القريبة'), findsOneWidget);
    verify(() => getIt<LocaleRepository>().saveLocaleCode('ar')).called(1);
  });

  testWidgets('shows the guided tour until it is completed', (tester) async {
    await _pumpApp(tester, tutorialCompleted: false);

    expect(find.byType(FeatureTour), findsOneWidget);
    expect(
      find.text(
        'Tap any circle at the top to preview places full-screen. Watched stories turn grey.',
      ),
      findsOneWidget,
    );

    for (var step = 0; step < 3; step++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Got it'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(find.byType(FeatureTour), findsNothing);
    verify(() => getIt<TutorialRepository>().setCompleted(true)).called(1);
  });

  testWidgets('replays the tutorial from the drawer', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drawer-tutorial')));
    await tester.pumpAndSettle();

    expect(find.byType(FeatureTour), findsOneWidget);
    verify(() => getIt<TutorialRepository>().setCompleted(false)).called(1);
  });

  testWidgets('opens each information page from the drawer', (tester) async {
    await _pumpApp(tester);

    Future<void> openFromDrawer(String key) async {
      await tester.tap(find.byIcon(AppIcons.menu));
      await tester.pumpAndSettle();
      final tile = find.byKey(ValueKey(key));
      // The taller drawer header keeps the last rows off screen, and a lazy
      // list only builds what it shows.
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }

    await openFromDrawer('drawer-about');
    expect(find.text('About us'), findsOneWidget);
    expect(find.byKey(const ValueKey('about-address')), findsOneWidget);
    expect(find.byKey(const ValueKey('about-phone')), findsOneWidget);
    expect(find.byKey(const ValueKey('about-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('about-map')), findsOneWidget);
    expect(find.text('info@dalildimashq.com'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await openFromDrawer('drawer-privacy');
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.textContaining('Last updated: 19/12/2026'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('4. Information we collect'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('4. Information we collect'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await openFromDrawer('drawer-terms');
    expect(find.text('Terms of service'), findsOneWidget);
    expect(find.text('Acceptable use'), findsOneWidget);
  });

  testWidgets('the drawer logo stays put while its rows scroll', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    final logo = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Image),
    );
    expect(logo, findsOneWidget);
    final before = tester.getTopLeft(logo);

    await tester.drag(
      find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(logo),
      before,
      reason: 'the logo sits above the rows, not inside their scroll',
    );
  });

  testWidgets('does not invent ratings for a business profile', (tester) async {
    const place = Place(
      id: 'node/1',
      name: 'Al Khawali Restaurant',
      nameAr: 'مطعم الخوالي',
      category: PlaceCategory.restaurant,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    await _openPlaceProfile(tester, place);

    expect(find.text('Business profile'), findsOneWidget);
    expect(find.byIcon(AppIcons.star_rounded), findsNothing);
    expect(find.textContaining('out of 5'), findsNothing);
    expect(find.text('Ratings & reviews'), findsNothing);
  });

  testWidgets('shows only listing facts with quick actions', (tester) async {
    const place = Place(
      id: 'node/42',
      name: 'Al Khawali Restaurant',
      nameAr: 'مطعم الخوالي',
      category: PlaceCategory.restaurant,
      latitude: 33.511,
      longitude: 36.293,
      address: 'Straight Street',
      phone: '+963 11 000 0001',
      website: 'alkhawali.example',
      openingHours: '12:00–23:30',
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    await _openPlaceProfile(tester, place);

    expect(find.text('Business profile'), findsOneWidget);
    expect(find.text('Contact & location'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    expect(find.text('Visit website'), findsOneWidget);
    expect(find.text('Straight Street'), findsOneWidget);
    expect(find.text('About'), findsNothing);
    expect(find.text('Services & amenities'), findsNothing);
    expect(find.text('Menu'), findsNothing);
  });

  testWidgets('opens the place chat room and sends a message', (tester) async {
    const place = Place(
      id: 'node/1',
      name: 'Nawfara Cafe',
      nameAr: 'مقهى النوفرة',
      category: PlaceCategory.cafe,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    when(
      () => getIt<ChatRepository>().getMessages(
        placeId: any(named: 'placeId'),
        placeName: any(named: 'placeName'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => Success<List<ChatMessage>>([
        ChatMessage(
          id: 'demo/1',
          author: 'Sara',
          text: 'Is Nawfara Cafe open tonight?',
          createdAt: DateTime(2026, 10, 27, 18),
        ),
      ]),
    );
    when(
      () => getIt<ChatRepository>().sendMessage(
        placeId: any(named: 'placeId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((invocation) async {
      final text = invocation.namedArguments[#text] as String;
      return Success(
        ChatMessage(
          id: 'local/1',
          author: '',
          text: text,
          createdAt: DateTime(2026, 10, 27, 21),
          isMine: true,
        ),
      );
    });

    await _openPlaceProfile(tester, place);

    await tester.tap(
      find.descendant(
        of: find.byType(PlaceDetailsPage),
        matching: find.text('Chat'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Chat room'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Is Nawfara Cafe open tonight?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      'What time do you close?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();

    // The message must leave the composer and appear as a bubble.
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('chat-input')),
    );
    expect(field.controller!.text, isEmpty);
    expect(find.text('What time do you close?'), findsOneWidget);
  });

  testWidgets('opens an empty chat room with no canned messages', (
    tester,
  ) async {
    const place = Place(
      id: 'node/7',
      name: 'Nawfara Cafe',
      nameAr: 'مقهى النوفرة',
      category: PlaceCategory.cafe,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    when(
      () => getIt<ChatRepository>().getMessages(
        placeId: any(named: 'placeId'),
        placeName: any(named: 'placeName'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success<List<ChatMessage>>([]));

    await _openPlaceProfile(tester, place);
    await tester.tap(
      find.descendant(
        of: find.byType(PlaceDetailsPage),
        matching: find.text('Chat'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(
      find.text('No messages yet — start the conversation.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Messages stay on this device only — chat is not connected yet.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('opens the place story from its profile', (tester) async {
    const place = Place(
      id: 'node/1',
      name: 'Nawfara Cafe',
      nameAr: 'مقهى النوفرة',
      category: PlaceCategory.cafe,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    await _openPlaceProfile(tester, place);
    await tester.tap(find.text('Watch story'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(StoriesPage);
    expect(viewer, findsOneWidget);
    expect(
      find.descendant(of: viewer, matching: find.text('Nawfara Cafe')),
      findsWidgets,
    );

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
    expect(find.byType(StoriesPage), findsNothing);
  });

  testWidgets('profile avatar chooses between photo and story', (tester) async {
    const place = Place(
      id: 'node/1',
      name: 'Nawfara Cafe',
      nameAr: 'مقهى النوفرة',
      category: PlaceCategory.cafe,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );

    await _openPlaceProfile(tester, place);

    await tester.tap(find.byKey(const ValueKey('profile-avatar')));
    await tester.pumpAndSettle();
    expect(find.text('Show photo'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Watch story'), findsOneWidget);

    await tester.tap(find.text('Show photo'));
    await tester.pumpAndSettle();
    final photo = find.byKey(const ValueKey('profile-photo'));
    expect(photo, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-photo-close')));
    await tester.pumpAndSettle();
    expect(photo, findsNothing);

    await tester.tap(find.byKey(const ValueKey('profile-avatar')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Watch story'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoriesPage), findsOneWidget);
  });

  testWidgets('shows live banners as the hero under the search field', (
    tester,
  ) async {
    const place = Place(
      id: 'node/1',
      name: 'Al Khawali Restaurant',
      nameAr: 'مطعم الخوالي',
      category: PlaceCategory.restaurant,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );
    // Without banners the bar collapses and leaves no trace in the feed.
    expect(find.text('Ad'), findsNothing);

    when(() => getIt<GetBanners>().call(any())).thenAnswer(
      (_) async => const Success<List<BannerAd>>([
        BannerAd(id: 1, text: '20% discount with Banque Saudi Fransi (BSF)'),
        BannerAd(id: 2, text: 'Free delivery across Damascus this week'),
      ]),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    final ads = find.byType(AdvertiseBar);
    expect(ads, findsOneWidget);
    expect(
      find.text('20% discount with Banque Saudi Fransi (BSF)'),
      findsOneWidget,
    );
    expect(find.text('Ad'), findsOneWidget);
    expect(
      tester.getTopLeft(ads).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(TextField)).dy),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('ad-dot-0'))).width,
      greaterThan(tester.getSize(find.byKey(const ValueKey('ad-dot-1'))).width),
    );

    await tester.pump(AdvertiseBar.autoAdvance);
    await tester.pumpAndSettle();

    expect(
      find.text('Free delivery across Damascus this week'),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('ad-dot-1'))).width,
      greaterThan(tester.getSize(find.byKey(const ValueKey('ad-dot-0'))).width),
    );
  });

  testWidgets('a picture-only banner still fills the advertise bar', (
    tester,
  ) async {
    await _pumpApp(tester);
    when(() => getIt<GetBanners>().call(any())).thenAnswer(
      (_) async => const Success<List<BannerAd>>([
        BannerAd(
          id: 8,
          imageUrl:
              'https://dalildimashq.com/storage/app/public/banners/art.jpg',
        ),
      ]),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    final ads = find.byType(AdvertiseBar);
    expect(ads, findsOneWidget);
    expect(tester.getSize(ads).height, greaterThan(100));
    expect(find.text('Ad'), findsNothing);
  });

  testWidgets('shows shimmer placeholders while banners reload', (
    tester,
  ) async {
    const place = Place(
      id: 'node/1',
      name: 'Al Khawali Restaurant',
      nameAr: 'مطعم الخوالي',
      category: PlaceCategory.restaurant,
      latitude: 33.511,
      longitude: 36.293,
      distanceMeters: 120,
    );

    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
      places: const Success(NearbyPlaces(places: [place])),
    );
    expect(find.byType(ShimmerBox), findsNothing);

    final pending = Completer<Result<List<BannerAd>>>();
    when(
      () => getIt<GetBanners>().call(any()),
    ).thenAnswer((_) => pending.future);

    final indicator = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await indicator.onRefresh();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ShimmerBox), findsWidgets);

    pending.complete(
      const Success<List<BannerAd>>([
        BannerAd(id: 1, text: '20% discount with Banque Saudi Fransi (BSF)'),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ShimmerBox), findsNothing);
    expect(
      find.text('20% discount with Banque Saudi Fransi (BSF)'),
      findsOneWidget,
    );
  });

  testWidgets('the stories the services posted take over the strip', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);

    final strip = find.byType(StoryStrip);
    expect(strip, findsOneWidget);

    // One card per service: its three stories share the one card, named by the
    // newest of them.
    expect(find.byKey(const ValueKey('story-card-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-card-3')), findsNothing);
    expect(find.byKey(const ValueKey('story-card-2')), findsNothing);
    expect(
      find.descendant(of: strip, matching: find.text('الاسد')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: strip, matching: find.text('Poll')),
      findsOneWidget,
    );

    // The ring is cut into one arc per story of the service, none watched yet.
    final ring = tester.widget<StoryRing>(
      find.byKey(const ValueKey('story-ring-5')),
    );
    expect(ring.viewed, [false, false, false]);
  });

  testWidgets('closing a story hands the reader back to the feed', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ServiceStoriesPage), findsOneWidget);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();

    expect(find.byType(ServiceStoriesPage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(StoryStrip), findsOneWidget);
  });

  testWidgets('the home card wears a clip frame as its cover', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);

    // The clip's first frame is kept; the service card is led by its poll, so
    // the cover has to come from the clip behind it.
    StoryPosterCache.instance.save(
      3,
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
        'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      ),
    );
    await tester.pumpAndSettle();

    final cover = find.descendant(
      of: find.byKey(const ValueKey('story-card-5')),
      matching: find.byType(Image),
    );
    expect(cover, findsOneWidget);
    expect(
      tester.widget<Image>(cover).image,
      isA<MemoryImage>(),
      reason: 'the clip frame covers the card even when a poll leads it',
    );
  });

  testWidgets('an opened image story greys the ring at once', (tester) async {
    await _pumpApp(
      tester,
      stories: const [
        Story(
          id: 9,
          type: StoryType.image,
          imageUrl: 'https://dalildimashq.com/storage/app/public/x.png',
          service: StoryService(id: 7, name: 'Cafe'),
        ),
      ],
    );

    StoryRing ring() =>
        tester.widget<StoryRing>(find.byKey(const ValueKey('story-ring-9')));
    expect(ring().viewed, [false]);

    await tester.tap(find.byKey(const ValueKey('story-card-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();

    expect(ring().viewed, [
      true,
    ], reason: 'the ring greys as soon as the story is on screen');
  });

  test('the story ring is blue until watched, then grey', () {
    expect(StoryRing.activeColor, const Color(0xFF2F63BC));
    expect(StoryRing.viewedColor, const Color(0xFFBDBDBD));
  });

  testWidgets('watching one story greys the whole service ring', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);

    // The service's archive knows more stories than this feed page shows.
    StoryPosterCache.instance.saveCount(1, 5);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(_storyClose);
    await tester.pumpAndSettle();

    final ring = tester.widget<StoryRing>(
      find.byKey(const ValueKey('story-ring-5')),
    );
    expect(ring.viewed, everyElement(isTrue));
  });

  testWidgets('a saved clip frame stands in for the story cover', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      stories: const [
        Story(
          id: 3,
          type: StoryType.video,
          videoUrl: 'https://dalildimashq.com/storage/stories/3.mp4',
          service: StoryService(id: 1, name: 'الاسد'),
        ),
      ],
    );

    StoryPosterCache.instance.save(
      3,
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
        'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      ),
    );
    await tester.pumpAndSettle();

    final cover = find.descendant(
      of: find.byType(StoryStrip),
      matching: find.byType(Image),
    );
    expect(cover, findsOneWidget);
    expect(
      tester.widget<Image>(cover).image,
      isA<MemoryImage>(),
      reason: 'the saved frame is drawn where the picture would be',
    );
  });

  testWidgets('pulling the feed reads the stories again', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    // Whatever the strip was asked for on the way in.
    verify(() => getIt<GetStoryFeed>().call(captureAny()));

    // The next page the strip is answered with names a story it has not shown.
    when(() => getIt<GetStoryFeed>().call(any())).thenAnswer(
      (_) async => const Success(
        StoryFeed(
          stories: [
            Story(
              id: 77,
              type: StoryType.image,
              imageUrl: 'https://dalildimashq.com/storage/stories/77.png',
              caption: 'عرض جديد اليوم',
              service: StoryService(id: 1, name: 'الاسد'),
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pump();
    await tester.pumpAndSettle();

    // The pull asks once more, in the language on screen, and the strip takes
    // the story that came with it: the section with new data is the one that
    // rebuilds.
    final asked = verify(
      () => getIt<GetStoryFeed>().call(captureAny()),
    ).captured.cast<StoryFeedParams>();
    expect(asked, hasLength(1));
    expect(asked.single.locale, 'en');
    expect(find.byKey(const ValueKey('story-card-77')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-card-5')), findsNothing);
  });

  testWidgets('a refresh leaves the sections that have no new rows', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      stories: _serviceStories,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    // The header button asks for the same whole page a pull does. A tall window
    // keeps every section laid out, so the rows watched here can only vanish for
    // a reason of their own.
    _showWholeFeed(tester);

    // Each listing answers with the rows the sections already show. The rails
    // need rows of their own: a section with nothing on it yet rightly shows its
    // placeholders, and those are a different section's answer, not a loss.
    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      return Success(ServicePage(services: _keptRows(params), hasMore: false));
    });
    await _refreshHome(tester);
    await tester.pumpAndSettle();

    final rows = find.byType(ServiceCard).evaluate().length;
    expect(rows, greaterThan(0));
    // The stories are read again on every trip, so what the strip asks for is
    // the proof that the refresh ran and was not a no-op.
    verify(() => getIt<GetStoryFeed>().call(any()));

    // Every listing is on its way and none of it has arrived.
    final onItsWay = Completer<void>();
    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      await onItsWay.future;
      return Success(ServicePage(services: _keptRows(params), hasMore: false));
    });

    await _refreshHome(tester);
    await tester.pump();
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    verify(() => getIt<GetStoryFeed>().call(any())).called(1);

    // A section is rebuilt when its own rows change, not because a refresh was
    // asked for, so nothing on screen blanks while the pages are away.
    expect(find.byType(ServiceCard), findsNWidgets(rows));
    expect(find.byKey(const ValueKey('story-card-5')), findsOneWidget);

    onItsWay.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    // The same rows came back, so the list is still the one it was.
    expect(find.byType(ServiceCard), findsNWidgets(rows));
    expect(find.byKey(const ValueKey('story-card-5')), findsOneWidget);
  });

  testWidgets(
    'the stories row holds placeholders, then an empty row holds nothing',
    (tester) async {
      // The strip on its own: the shimmer runs forever, so the app cannot be
      // pumped to settle while it is on screen.
      Future<void> pumpStrip(
        StoryFeedStatus status,
        List<Story> stories,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: StoryStrip(
                status: status,
                stories: stories,
                viewedIds: const {},
                onStoryTap: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
      }

      await pumpStrip(StoryFeedStatus.loading, const []);
      expect(find.byType(ShimmerBox), findsNWidgets(5));
      expect(find.text('Stories'), findsNothing);

      await pumpStrip(StoryFeedStatus.failure, const []);
      expect(find.byType(ShimmerBox), findsNothing);
      expect(find.text('Stories'), findsNothing);

      await pumpStrip(StoryFeedStatus.ready, const []);
      expect(find.text('Stories'), findsNothing);

      await pumpStrip(StoryFeedStatus.ready, _serviceStories);
      expect(find.text('Stories'), findsOneWidget);
      expect(find.byKey(const ValueKey('story-card-5')), findsOneWidget);
    },
  );

  testWidgets('a poll slide asks the question and weighs every answer', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    expect(viewer, findsOneWidget);
    for (final text in [
      'ما هو طبقك المفضل؟',
      'شاورما',
      'فلافل',
      '70%',
      '30%',
    ]) {
      expect(
        find.descendant(of: viewer, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
    expect(find.byType(ServiceStoriesPage), findsNothing);
  });

  testWidgets('a watched service story greys its ring', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);

    List<bool> ringViewed() => tester
        .widget<StoryRing>(find.byKey(const ValueKey('story-ring-5')))
        .viewed;

    // The service has three stories, so its ring has three arcs; none watched.
    expect(ringViewed(), [false, false, false]);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(_storyClose);
    await tester.pumpAndSettle();

    // Opening the set reads every story in it, so the service's ring turns
    // grey whole.
    expect(ringViewed(), [true, true, true]);
  });

  testWidgets('a signed-in reader is offered the answers, not the counts', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories, token: 't-900');

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    expect(
      find.descendant(of: viewer, matching: find.text('Tap an answer to vote')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: viewer,
        matching: find.byIcon(AppIcons.radio_button_unchecked_rounded),
      ),
      findsNWidgets(2),
    );
    // The tally stays hidden until the answer is given.
    expect(
      find.descendant(of: viewer, matching: find.text('70%')),
      findsNothing,
    );
    expect(
      find.descendant(of: viewer, matching: find.text('30%')),
      findsNothing,
    );

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('an answer is posted once and the slide redraws with the tally', (
    tester,
  ) async {
    final sent = <StoryPollVoteParams>[];
    await _pumpApp(tester, stories: _serviceStories, token: 't-900');
    when(() => getIt<VoteStoryPoll>().call(any())).thenAnswer((
      invocation,
    ) async {
      sent.add(invocation.positionalArguments.single as StoryPollVoteParams);
      return const Success('Vote recorded');
    });

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    await tester.tap(find.byKey(const ValueKey('story-poll-option-5')));
    await tester.pump();
    await tester.pump();

    expect(sent, hasLength(1));
    expect(sent.single.storyId, 5);
    expect(sent.single.optionId, 5);
    expect(sent.single.locale, 'en');

    // The reader's own answer is marked, and its share is the one that grew.
    expect(
      find.descendant(
        of: viewer,
        matching: find.byIcon(AppIcons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: viewer, matching: find.text('64%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: viewer, matching: find.text('36%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: viewer, matching: find.text('11')),
      findsOneWidget,
      reason: 'the total moved with the vote',
    );

    // A second answer on a poll already answered is not asked for.
    await tester.tap(find.byKey(const ValueKey('story-poll-option-4')));
    await tester.pump();
    expect(sent, hasLength(1));

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a vote the server refuses leaves the tally and says so', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories, token: 't-900');
    when(
      () => getIt<VoteStoryPoll>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    await tester.tap(find.byKey(const ValueKey('story-poll-option-5')));
    await tester.pump();
    await tester.pump();

    expect(
      find.descendant(of: viewer, matching: find.text('Tap an answer to vote')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: viewer,
        matching: find.byIcon(AppIcons.radio_button_unchecked_rounded),
      ),
      findsNWidgets(2),
      reason: 'no answer was taken, so nothing is marked',
    );
    expect(find.text('Your vote could not be recorded'), findsOneWidget);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('the viewer tells the server about a story once a visit', (
    tester,
  ) async {
    final seen = <int>[];
    await _pumpApp(tester, stories: _serviceStories, token: 't-900');
    when(() => getIt<RecordStoryView>().call(any())).thenAnswer((
      invocation,
    ) async {
      seen.add(
        (invocation.positionalArguments.single as StoryViewParams).storyId,
      );
      return const Success('View recorded');
    });

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // Opening the service's set reads all of it at once.
    expect(seen, [5, 3, 2]);

    // Looking at it a little longer does not say any of them twice.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(seen, [5, 3, 2], reason: 'a story is said once a visit');

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a reader who is not signed in says nothing about a story', (
    tester,
  ) async {
    var calls = 0;
    await _pumpApp(tester, stories: _serviceStories);
    when(() => getIt<RecordStoryView>().call(any())).thenAnswer((_) async {
      calls++;
      return const Success('View recorded');
    });

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(calls, 0);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a tap runs the whole set the service posted', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    _stubArchivePages([_serviceWholeSet]);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final asked = verify(() => getIt<GetServiceStoryFeed>().call(captureAny()))
        .captured
        .cast<ServiceStoryFeedParams>()
        .where((params) => params.perPage != 50)
        .single;
    expect(asked.serviceId, 1);
    expect(asked.locale, 'en');
    expect(asked.page, 1);

    // The story tapped is the one on screen.
    final viewer = find.byType(ServiceStoriesPage);
    expect(
      find.descendant(of: viewer, matching: find.text('ما هو طبقك المفضل؟')),
      findsOneWidget,
    );

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a tap follows every page the archive offers', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    _stubArchivePages([_serviceWholeSet, _serviceWholeSetNextPage]);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final pages = verify(() => getIt<GetServiceStoryFeed>().call(captureAny()))
        .captured
        .cast<ServiceStoryFeedParams>()
        .where((params) => params.perPage != 50)
        .map((params) => params.page);
    expect(pages, [1, 2]);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a tap stops gathering when the pages run long', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    // Every page offers another, so it is the walk that ends, not the server.
    when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params =
          invocation.positionalArguments.single as ServiceStoryFeedParams;
      return Success(
        StoryFeed(
          stories: [
            Story(
              id: 100 + params.page,
              type: StoryType.image,
              caption: 'عرض جديد اليوم',
              service: const StoryService(id: 1, name: 'الاسد'),
            ),
          ],
          hasMore: true,
          nextPage: params.page + 1,
        ),
      );
    });

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final pages = verify(() => getIt<GetServiceStoryFeed>().call(captureAny()))
        .captured
        .cast<ServiceStoryFeedParams>()
        .where((params) => params.perPage != 50)
        .map((params) => params.page);
    expect(pages, [1, 2, 3]);
    expect(find.byType(ServiceStoriesPage), findsOneWidget);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('an archive that will not answer leaves the strip to play', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);
    when(
      () => getIt<GetServiceStoryFeed>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure('HTTP 500')));

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    expect(viewer, findsOneWidget);
    expect(find.byType(ServiceStoryListPage), findsNothing);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'a tap opens where the reader pointed even if the archive moved',
    (tester) async {
      await _pumpApp(tester, stories: _serviceStories);
      // The archive dropped the story the strip still shows; the reader's own
      // pick stays at the head of the set.
      _stubArchivePages([
        [_serviceArchive[1], _serviceArchive[2]],
      ]);

      await tester.tap(find.byKey(const ValueKey('story-card-5')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final viewer = find.byType(ServiceStoriesPage);
      expect(
        find.descendant(of: viewer, matching: find.text('ما هو طبقك المفضل؟')),
        findsOneWidget,
      );

      await tester.tap(_storyClose);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a second tap while the first waits opens one viewer', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);
    final onItsWay = Completer<Result<StoryFeed>>();
    when(
      () => getIt<GetServiceStoryFeed>().call(any()),
    ).thenAnswer((_) => onItsWay.future);

    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('story-card-5')));
    await tester.pump();

    onItsWay.complete(
      Success(StoryFeed(stories: _serviceWholeSet, hasMore: false)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final viewer = find.byType(ServiceStoriesPage);
    expect(viewer, findsOneWidget);
    // The story first asked for is the one on screen.
    expect(
      find.descendant(of: viewer, matching: find.text('ما هو طبقك المفضل؟')),
      findsOneWidget,
    );

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('a story that names no service asks for no archive', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      stories: const [
        Story(id: 9, type: StoryType.image, imageUrl: 'https://x/y.png'),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('story-card-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    verifyNever(() => getIt<GetServiceStoryFeed>().call(any()));
    expect(find.byType(ServiceStoriesPage), findsOneWidget);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('the service on a story opens the archive behind it', (
    tester,
  ) async {
    final asked = <ServiceStoryFeedParams>[];
    await _pumpApp(tester, stories: _serviceStories);
    await _openServiceViewer(tester);

    // The archive is asked for from the viewer's service row, where the reader
    // is standing on one of the service's stories.
    when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer((
      invocation,
    ) async {
      asked.add(
        invocation.positionalArguments.single as ServiceStoryFeedParams,
      );
      return Success(StoryFeed(stories: _serviceArchive, hasMore: false));
    });

    await tester.tap(find.text('الاسد').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(asked.single.serviceId, 1);
    expect(asked.single.locale, 'en');
    expect(asked.single.page, 1);

    final list = find.byType(ServiceStoryListPage);
    expect(list, findsOneWidget);
    // The archive is named for the service the reader was watching.
    expect(
      find.descendant(of: list, matching: find.text('الاسد')),
      findsOneWidget,
    );
    for (final story in _serviceArchive) {
      expect(
        find.byKey(ValueKey('service-story-row-${story.id}')),
        findsOneWidget,
      );
    }
    // Newest first, each row saying what it is and how long it stays.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('service-story-row-6'))).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const ValueKey('service-story-row-4'))).dy,
      ),
    );
    expect(
      find.descendant(of: list, matching: find.text('Gone in 23 h')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: list, matching: find.text('Poll')),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: list, matching: find.text('Video')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: list, matching: find.text('Photo')),
      findsOneWidget,
    );
  });

  testWidgets('the archive holds placeholders while its page is on the way', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);
    await _openServiceViewer(tester);

    final onItsWay = Completer<Result<StoryFeed>>();
    when(
      () => getIt<GetServiceStoryFeed>().call(any()),
    ).thenAnswer((_) => onItsWay.future);

    await tester.tap(find.text('الاسد').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The shimmer runs forever, so the page is settled by hand.
    final list = find.byType(ServiceStoryListPage);
    expect(
      find.descendant(of: list, matching: find.byType(ShimmerBox)),
      findsNWidgets(5),
    );
    expect(find.byKey(const ValueKey('service-story-row-6')), findsNothing);

    onItsWay.complete(
      Success(StoryFeed(stories: _serviceArchive, hasMore: false)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.descendant(of: list, matching: find.byType(ShimmerBox)),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('service-story-row-6')), findsOneWidget);
  });

  testWidgets('a story in the archive opens the viewer at that story', (
    tester,
  ) async {
    await _pumpApp(tester, stories: _serviceStories);
    await _openServiceViewer(tester);
    when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer(
      (_) async => Success(StoryFeed(stories: _serviceArchive, hasMore: false)),
    );

    await tester.tap(find.text('الاسد').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('service-story-row-4')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));

    // The question of the story tapped, not the one the strip started with.
    final viewer = find.byType(ServiceStoriesPage);
    expect(
      find.descendant(of: viewer, matching: find.text('متى تزورنا؟')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: viewer, matching: find.text('ما هو طبقك المفضل؟')),
      findsNothing,
    );
  });

  testWidgets('the archive offers the page that follows', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    await _openServiceViewer(tester);
    _stubArchivePages([
      [_serviceArchive[0]],
      _serviceWholeSetNextPage,
    ]);

    await tester.tap(find.text('الاسد').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final list = find.byType(ServiceStoryListPage);
    expect(find.byKey(const ValueKey('service-stories-more')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-story-row-2')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('service-stories-more')));
    await tester.pump();
    await tester.pump();

    final second =
        verify(
              () => getIt<GetServiceStoryFeed>().call(captureAny()),
            ).captured.last
            as ServiceStoryFeedParams;
    expect(second.page, 2);
    // The older story joins the list instead of replacing it.
    expect(find.byKey(const ValueKey('service-story-row-6')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-story-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-stories-more')), findsNothing);
    expect(
      find.descendant(of: list, matching: find.text('Gone in 8 h')),
      findsOneWidget,
    );
  });

  testWidgets('a service with nothing on its stories says so', (tester) async {
    await _pumpApp(tester, stories: _serviceStories);
    when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer(
      (_) async => Success(StoryFeed(stories: const [], hasMore: false)),
    );

    await _openServiceArchive(tester);

    final list = find.byType(ServiceStoryListPage);
    expect(
      find.descendant(
        of: list,
        matching: find.text('This service has no stories right now'),
      ),
      findsOneWidget,
    );
    for (final story in _serviceArchive) {
      expect(
        find.byKey(ValueKey('service-story-row-${story.id}')),
        findsNothing,
      );
    }
  });

  testWidgets('an archive that will not load is retried from the page', (
    tester,
  ) async {
    var calls = 0;
    await _pumpApp(tester, stories: _serviceStories);
    await _openServiceViewer(tester);
    when(() => getIt<GetServiceStoryFeed>().call(any())).thenAnswer((_) async {
      calls++;
      return calls == 1
          ? const FailureResult(ServerFailure('HTTP 500'))
          : Success(StoryFeed(stories: _serviceArchive, hasMore: false));
    });

    await tester.tap(find.text('الاسد').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final list = find.byType(ServiceStoryListPage);
    expect(
      find.descendant(
        of: list,
        matching: find.text('Something went wrong while loading places'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('service-story-row-6')), findsNothing);

    await tester.tap(find.descendant(of: list, matching: find.text('Retry')));
    await tester.pump();
    await tester.pump();

    expect(calls, 2);
    expect(find.byKey(const ValueKey('service-story-row-6')), findsOneWidget);
    expect(
      find.descendant(of: list, matching: find.text('Retry')),
      findsNothing,
    );
  });

  testWidgets('a story of a service nobody names is not an entry point', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      stories: const [
        Story(id: 9, type: StoryType.image, imageUrl: 'https://x/y.png'),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('story-card-9')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Nothing to open: the story does not say who posted it.
    expect(find.byKey(const ValueKey('story-open-service-1')), findsNothing);
    expect(
      find.byKey(const ValueKey('story-open-service-all-1')),
      findsNothing,
    );
    expect(find.byType(ServiceStoryListPage), findsNothing);

    await tester.tap(_storyClose);
    await tester.pumpAndSettle();
  });

  testWidgets('lists the nearest services under the search field', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    await _stubFeed(tester);

    final cards = find.byType(ServiceCard);
    expect(cards, findsNWidgets(2));
    expect(
      find.descendant(of: cards, matching: find.text('Nawfara Cafe')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: cards, matching: find.text('400 m')),
      findsOneWidget,
    );

    final request = _lastServicePageRequestOf(ServiceScope.nearby);
    expect(request.userLat, 33.51);
    expect(request.userLng, 36.29);
    // A listing with no page after it does not offer to load one.
    expect(find.byKey(const ValueKey('feed-load-more')), findsNothing);
  });

  testWidgets('the load more row appends the next nearby page', (tester) async {
    await _pumpApp(tester);
    // The row sits under the two cards of the first page, so it needs a window
    // tall enough for the feed to build it.
    _showWholeFeed(tester);
    await _stubFeed(
      tester,
      secondPage: const [
        ServiceSummary(
          id: 7,
          name: 'Al Sham Pharmacy',
          categoryName: 'Pharmacies',
        ),
      ],
    );

    expect(find.byType(ServiceCard), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('feed-load-more')));
    await tester.pumpAndSettle();

    expect(find.byType(ServiceCard), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(ServiceCard),
        matching: find.text('Al Sham Pharmacy'),
      ),
      findsOneWidget,
    );
    expect(_lastServicePageRequestOf(ServiceScope.nearby).page, 2);
    expect(find.byKey(const ValueKey('feed-load-more')), findsNothing);
  });

  testWidgets('scrolling to the end loads the next nearby page', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _stubFeed(
      tester,
      firstPage: [
        for (var i = 1; i <= 12; i++) ServiceSummary(id: i, name: 'Service $i'),
      ],
      secondPage: const [
        ServiceSummary(
          id: 7,
          name: 'Al Sham Pharmacy',
          categoryName: 'Pharmacies',
        ),
      ],
    );

    // Reaching the end asks for page 2 without a tap.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ServiceCard),
        matching: find.text('Al Sham Pharmacy'),
      ),
      findsOneWidget,
    );
    expect(_lastServicePageRequestOf(ServiceScope.nearby).page, 2);
  });

  testWidgets('a feed that failed asks to retry and fills when it works', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    await _stubFeed(tester, failure: const ServerFailure());

    expect(
      find.text('Something went wrong while loading services'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('feed-retry')), findsOneWidget);

    await _stubFeed(tester);

    expect(find.byType(ServiceCard), findsNWidgets(2));
    expect(
      find.text('Something went wrong while loading services'),
      findsNothing,
    );
  });

  testWidgets('an empty listing says the city has nothing yet', (tester) async {
    await _pumpApp(tester);
    await _stubFeed(tester, firstPage: const []);

    expect(find.text('No services here yet'), findsOneWidget);
  });

  testWidgets('search waits for a pause in typing before filtering', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    await _stubFeed(tester);
    expect(find.byType(ServiceCard), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'Nawfara');
    await tester.pump();
    expect(find.byType(ServiceCard), findsNWidgets(2));

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceCard), findsOneWidget);
  });

  testWidgets('typing narrows the feed by category and region too', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    await _stubFeed(tester);
    final cards = find.byType(ServiceCard);

    await tester.enterText(find.byType(TextField), 'baker');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(cards, findsOneWidget);
    expect(
      find.descendant(of: cards, matching: find.text('Al Baraka Bakery')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Barzeh');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(cards, findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nothing here');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(cards, findsNothing);
    expect(find.text('Nothing matched that search'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('search-clear-feed')));
    await tester.pumpAndSettle();
    expect(cards, findsNWidgets(2));
  });

  testWidgets('shows random categories and opens the full list', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    when(() => getIt<GetRandomCategories>().call(any())).thenAnswer(
      (_) async => const Success<List<ExploreCategory>>([
        ExploreCategory(
          id: 1,
          name: 'Restaurants',
          tagline: 'Discover the most delicious dishes',
        ),
      ]),
    );
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [
            ExploreCategory(
              id: 1,
              name: 'Restaurants',
              tagline: 'Discover the most delicious dishes',
            ),
            ExploreCategory(
              id: 2,
              name: 'Cafés',
              tagline: 'Fresh coffee around the corner',
            ),
          ],
          hasMore: true,
          nextPage: 2,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('Main categories'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CategoryRail),
        matching: find.text('Restaurants'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('categories-see-all')));
    await tester.pumpAndSettle();

    final page = find.byType(CategoriesPage);
    expect(page, findsOneWidget);
    expect(
      find.descendant(
        of: page,
        matching: find.text('Fresh coffee around the corner'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('Load more')),
      findsOneWidget,
    );
  });

  testWidgets('shows random regions and opens the full list', (tester) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    when(() => getIt<GetRandomRegions>().call(any())).thenAnswer(
      (_) async => const Success<List<Region>>([
        Region(
          id: 1,
          name: 'Mazzeh',
          welcomePhrase: 'Welcome to Mazzeh',
          servicesCount: 4,
        ),
      ]),
    );
    when(() => getIt<GetRegionPage>().call(any())).thenAnswer(
      (_) async => const Success(
        RegionPage(
          regions: [
            Region(
              id: 1,
              name: 'Mazzeh',
              welcomePhrase: 'Welcome to Mazzeh',
              servicesCount: 4,
            ),
            Region(id: 2, name: 'Dummer', welcomePhrase: 'Welcome to Dummer'),
          ],
          hasMore: true,
          nextPage: 2,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('Explore regions'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RegionRail),
        matching: find.text('Mazzeh'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(RegionRail),
        matching: find.text('See all'),
      ),
    );
    await tester.pumpAndSettle();

    final page = find.byType(RegionsPage);
    expect(page, findsOneWidget);
    expect(
      find.descendant(of: page, matching: find.text('Dummer')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('Load more')),
      findsOneWidget,
    );
  });

  testWidgets('opens the services of a category', (tester) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    when(() => getIt<GetRandomCategories>().call(any())).thenAnswer(
      (_) async => const Success<List<ExploreCategory>>([
        ExploreCategory(id: 1, name: 'Shawarma Streets'),
      ]),
    );
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Shawarma Streets')],
          hasMore: false,
        ),
      ),
    );
    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 2,
              name: 'Imran',
              regionName: 'Mazzeh',
              address: 'Damascus',
              rating: 4.5,
              reviewsCount: 7,
              distanceText: '400 m',
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    // The home pills only narrow the list under the search field; the whole
    // section, with the page of its services, is one press further away.
    await tester.tap(find.byKey(const ValueKey('categories-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.text('Shawarma Streets'),
      ),
    );
    await tester.pumpAndSettle();

    final page = find.byType(ServicesPage);
    expect(page, findsOneWidget);
    expect(
      find.descendant(of: page, matching: find.text('Imran')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('Mazzeh')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('400 m')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('(7)')),
      findsOneWidget,
    );

    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.category);
    expect(params.scopeId, 1);
    expect(params.userLat, 33.51);
    expect(params.userLng, 36.29);
  });

  testWidgets('a category page searches inside that category', (tester) async {
    await _pumpApp(tester);

    when(() => getIt<GetRandomCategories>().call(any())).thenAnswer(
      (_) async => const Success<List<ExploreCategory>>([
        ExploreCategory(id: 1, name: 'Shawarma Streets'),
      ]),
    );
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Shawarma Streets')],
          hasMore: false,
        ),
      ),
    );
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('categories-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.text('Shawarma Streets'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('services-search-field')),
      'cafe',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    final query = _lastSearchRequest();
    expect(query.text, 'cafe');
    expect(query.categoryId, 1, reason: 'the page keeps its own category');
    expect(query.regionId, isNull);
    expect(find.text('Al Asad'), findsOneWidget);
  });

  testWidgets('a category opens in a circle from the card', (tester) async {
    await _pumpApp(tester);

    when(() => getIt<GetRandomCategories>().call(any())).thenAnswer(
      (_) async => const Success<List<ExploreCategory>>([
        ExploreCategory(id: 1, name: 'Shawarma Streets'),
      ]),
    );
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Shawarma Streets')],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('categories-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.text('Shawarma Streets'),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is ClipPath && widget.clipper is RadialRevealClipper,
      ),
      findsOneWidget,
      reason: 'the new page is revealed as a growing disc',
    );

    await tester.pumpAndSettle();
    expect(find.byType(ServicesPage), findsOneWidget);
  });

  testWidgets('a service picture flies into its profile cover', (tester) async {
    registerFallbackValue(
      const ServiceDetailParams(slug: 'nawfara', locale: 'en'),
    );
    registerFallbackValue(const ServiceImagesParams(slug: 'nawfara'));
    registerFallbackValue(
      const ServiceProductsParams(slug: 'nawfara', locale: 'en'),
    );
    registerFallbackValue(
      const ServiceProductCategoriesParams(slug: 'nawfara', locale: 'en'),
    );
    registerFallbackValue(
      const ServiceReviewsParams(slug: 'nawfara', locale: 'en'),
    );
    registerFallbackValue(
      const NearbyServicesParams(slug: 'nawfara', locale: 'en'),
    );

    // The profile page's own reads have no bearing on the transition, so they
    // answer with a failure rather than reaching a client.
    getIt.registerSingleton<GetServiceDetail>(_MockGetServiceDetail());
    getIt.registerSingleton<GetServiceImages>(_MockGetServiceImages());
    getIt.registerSingleton<GetServiceProductCategories>(
      _MockGetServiceProductCategories(),
    );
    getIt.registerSingleton<GetServiceProducts>(_MockGetServiceProducts());
    getIt.registerSingleton<GetServiceReviews>(_MockGetServiceReviews());
    getIt.registerSingleton<GetNearbyServices>(_MockGetNearbyServices());
    getIt.registerSingleton<CreateServiceReview>(_MockCreateServiceReview());
    getIt.registerSingleton<UpdateServiceReview>(_MockUpdateServiceReview());
    getIt.registerSingleton<DeleteServiceReview>(_MockDeleteServiceReview());
    getIt.registerSingleton<GetServiceChatConversations>(
      _MockGetServiceChatConversations(),
    );
    getIt.registerSingleton<StartServiceChat>(_MockStartServiceChat());

    when(
      () => getIt<GetServiceDetail>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    when(
      () => getIt<GetServiceImages>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    when(
      () => getIt<GetServiceProductCategories>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    when(
      () => getIt<GetServiceProducts>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    when(
      () => getIt<GetServiceReviews>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    when(
      () => getIt<GetNearbyServices>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _pumpApp(tester);
    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 2,
              name: 'Nawfara Cafe',
              slug: 'nawfara',
              imageUrl: 'https://images.test/nawfara.jpg',
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    // The rails now stand taller than the fold, so the feed is scrolled into
    // reach before the list builds its first card.
    for (
      var step = 0;
      step < 8 && find.byType(ServiceCard).evaluate().isEmpty;
      step++
    ) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pumpAndSettle();
    }

    final card = find.byType(ServiceCard).first;
    final tag = tester.widget<ServiceCard>(card).heroTag;
    expect(tag, isNotNull);
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is Hero && widget.tag == tag,
        ),
      ),
      findsOneWidget,
      reason: 'the card holds the picture that will fly',
    );

    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pump();
    await tester.pump();

    expect(
      find.byWidgetPredicate((widget) => widget is Hero && widget.tag == tag),
      findsWidgets,
      reason: 'the profile cover takes the picture the card handed over',
    );

    await tester.pumpAndSettle();

    final cover = find.byType(ServiceHeroPlaceholder);
    expect(cover, findsOneWidget);
    expect(
      find.descendant(
        of: cover,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is NetworkImage &&
              (widget.image as NetworkImage).url ==
                  'https://images.test/nawfara.jpg',
        ),
      ),
      findsOneWidget,
      reason: 'the cover shows the listing picture at once',
    );
  });

  testWidgets('pulling a page down asks the backend again', (tester) async {
    await _pumpApp(tester);
    var reads = 0;
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer((_) async {
      reads++;
      return const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Cafés')],
          hasMore: false,
        ),
      );
    });

    await tester.tap(find.byKey(const ValueKey('nav-categories')).last);
    await tester.pumpAndSettle();
    expect(reads, 1);

    final indicator = tester.widget<RefreshIndicator>(
      find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.byType(RefreshIndicator),
      ),
    );
    await indicator.onRefresh();
    await tester.pumpAndSettle();

    expect(reads, 2);
  });

  testWidgets('one service in two kept-alive tabs still has one hero', (
    tester,
  ) async {
    // The favorites branch and the feed are both alive in the shell; the same
    // service in both must not hand Flutter two heroes with one tag.
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 2,
              name: 'Nawfara Cafe',
              slug: 'nawfara',
              isFavorited: true,
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('nav-favorites')).last);
    await tester.pumpAndSettle();
    expect(find.byType(ServiceCard), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('nav-home')).last);
    await tester.pumpAndSettle();
    await _refreshHome(tester);
    await tester.pumpAndSettle();

    // Opening another page makes Flutter gather the heroes of the route
    // underneath, which is where duplicate tags would throw.
    await tester.tap(find.byKey(const ValueKey('feed-filters')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a category pill fills the list with that category', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    _showWholeFeed(tester);
    _stubCategories(const [
      ExploreCategory(id: 1, name: 'Cafés'),
      ExploreCategory(id: 2, name: 'Bakeries'),
    ]);
    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      return switch (params.scope) {
        ServiceScope.category => const Success(
          ServicePage(
            services: [ServiceSummary(id: 77, name: 'Sweets Corner')],
            hasMore: false,
          ),
        ),
        ServiceScope.nearby => const Success(
          ServicePage(services: _feedServices, hasMore: false),
        ),
        _ => const Success(ServicePage(services: [], hasMore: false)),
      };
    });

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    // Only the list under the pills changes; the rails above keep their own.
    final cards = find.byType(ServiceCard);
    expect(
      find.descendant(of: cards, matching: find.text('Nawfara Cafe')),
      findsOneWidget,
    );

    // The rail scrolls horizontally; drag it to reveal the off-screen tile.
    await tester.drag(
      find.byKey(const ValueKey('category-pill-all')),
      const Offset(-240, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-pill-2')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: cards, matching: find.text('Sweets Corner')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: cards, matching: find.text('Nawfara Cafe')),
      findsNothing,
    );

    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.category);
    expect(params.scopeId, 2);
    expect(params.userLat, 33.51);
  });

  testWidgets('the all pill hands the list back to everything nearby', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubCategories(const [ExploreCategory(id: 1, name: 'Cafés')]);
    await _stubFeed(tester);

    await tester.tap(find.byKey(const ValueKey('category-pill-1')));
    await tester.pumpAndSettle();
    expect(find.text('No services here yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('category-pill-all')));
    await tester.pumpAndSettle();

    expect(find.text('No services here yet'), findsNothing);
    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.nearby);
    expect(params.scopeId, isNull);
  });

  testWidgets('the same pill pressed again lifts its filter', (tester) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubCategories(const [ExploreCategory(id: 1, name: 'Cafés')]);
    await _stubFeed(tester);

    await tester.tap(find.byKey(const ValueKey('category-pill-1')));
    await tester.pumpAndSettle();
    expect(_lastServicePageRequest().scope, ServiceScope.category);

    await tester.tap(find.byKey(const ValueKey('category-pill-1')));
    await tester.pumpAndSettle();

    expect(_lastServicePageRequest().scope, ServiceScope.nearby);
    expect(_pillIsChosen(tester, 'category-pill-all'), isTrue);
  });

  testWidgets('only the pressed pill is drawn as chosen', (tester) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubCategories(const [
      ExploreCategory(id: 1, name: 'Cafés'),
      ExploreCategory(id: 2, name: 'Bakeries'),
    ]);
    await _stubFeed(tester);

    expect(_pillIsChosen(tester, 'category-pill-all'), isTrue);
    expect(_pillIsChosen(tester, 'category-pill-1'), isFalse);

    await tester.tap(find.byKey(const ValueKey('category-pill-1')));
    await tester.pumpAndSettle();

    expect(_pillIsChosen(tester, 'category-pill-all'), isFalse);
    expect(_pillIsChosen(tester, 'category-pill-1'), isTrue);
    expect(find.byType(CategoryRail), findsOneWidget);
  });

  testWidgets('a pill that left the showcase falls back to all', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubCategories(const [
      ExploreCategory(id: 1, name: 'Cafés'),
      ExploreCategory(id: 2, name: 'Bakeries'),
    ]);
    await _stubFeed(tester);

    // The rail scrolls horizontally; drag it to reveal the off-screen tile.
    await tester.drag(
      find.byKey(const ValueKey('category-pill-all')),
      const Offset(-240, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-pill-2')));
    await tester.pumpAndSettle();

    _stubCategories(const [ExploreCategory(id: 3, name: 'Pharmacies')]);
    await _refreshHome(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('category-pill-2')), findsNothing);
    expect(find.byKey(const ValueKey('category-pill-3')), findsOneWidget);
    expect(_pillIsChosen(tester, 'category-pill-all'), isTrue);
    expect(_lastServicePageRequest().scope, ServiceScope.nearby);
  });

  testWidgets('the header city button narrows the list to one region', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    _showWholeFeed(tester);
    _stubRegionFeed();

    await tester.tap(find.byKey(const ValueKey('header-city')));
    await tester.pumpAndSettle();
    await tester.tap(_sheetOption('المزة'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('المزة')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ServiceCard),
        matching: find.text('Mazzeh Grill'),
      ),
      findsOneWidget,
    );

    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.region);
    expect(params.scopeId, 1);
    expect(params.userLat, 33.51);
  });

  testWidgets('the same region picked again gives the list back', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubRegionFeed();

    await tester.tap(find.byKey(const ValueKey('header-city')));
    await tester.pumpAndSettle();
    await tester.tap(_sheetOption('ابن العماد'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('header-city')));
    await tester.pumpAndSettle();
    await tester.tap(_sheetOption('ابن العماد'));
    await tester.pumpAndSettle();

    // One press narrows the list to the region, the next takes it away again.
    final requests = _servicePageRequests.toList();
    expect(requests[requests.length - 2].scope, ServiceScope.region);
    expect(requests.last.scope, ServiceScope.nearby);
    expect(requests.last.scopeId, isNull);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Damascus')),
      findsOneWidget,
    );
  });

  testWidgets('a region and a category never narrow the list together', (
    tester,
  ) async {
    await _pumpApp(tester);
    _showWholeFeed(tester);
    _stubCategories(const [ExploreCategory(id: 1, name: 'Cafés')]);
    _stubRegionFeed();
    await _refreshHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category-pill-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('header-city')));
    await tester.pumpAndSettle();
    await tester.tap(_sheetOption('المزة'));
    await tester.pumpAndSettle();

    final requests = _servicePageRequests.toList();
    expect(requests[requests.length - 2].scope, ServiceScope.category);
    expect(requests[requests.length - 2].scopeId, 1);
    expect(requests.last.scope, ServiceScope.region);
    expect(requests.last.scopeId, 1);
    expect(
      tester.widget<CategoryRail>(find.byType(CategoryRail)).selectedId,
      isNull,
    );
  });

  testWidgets('the bell opens the notifications page', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('header-notifications')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('Nothing new right now'), findsOneWidget);
  });

  testWidgets('a landing push refreshes the list and a tap opens the inbox', (
    tester,
  ) async {
    await _pumpApp(tester);

    final callbacks = verify(
      () => getIt<PushInbox>().start(
        onMessage: captureAny(named: 'onMessage'),
        onOpened: captureAny(named: 'onOpened'),
      ),
    ).captured;
    final onMessage = callbacks[0] as void Function(IncomingPush);
    final onOpened = callbacks[1] as void Function();

    // A data-only delivery has nothing to draw, so it refreshes the list.
    onMessage(const IncomingPush(id: 'push-1', title: '', body: ''));
    await tester.pumpAndSettle();
    // Once for the startup read, once for the push that just landed.
    verify(() => getIt<GetNotifications>().call(any())).called(2);

    onOpened();
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);

    // A second tap while the inbox is open must not stack another copy.
    onOpened();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('header-notifications')), findsOneWidget);
  });

  testWidgets('a push with content shows inside the app', (tester) async {
    await _pumpApp(tester);

    final callbacks = verify(
      () => getIt<PushInbox>().start(
        onMessage: captureAny(named: 'onMessage'),
        onOpened: captureAny(named: 'onOpened'),
      ),
    ).captured;
    final onMessage = callbacks[0] as void Function(IncomingPush);

    onMessage(
      const IncomingPush(id: 'push-2', title: 'New place', body: 'Nearby'),
    );
    await tester.pumpAndSettle();

    // The banner is drawn by the app itself, so a muted system notification
    // still surfaces the delivery.
    expect(find.text('New place'), findsOneWidget);
    expect(find.text('Nearby'), findsOneWidget);
  });

  testWidgets('the button beside the field opens the filtered search', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('feed-filters')));
    await tester.pumpAndSettle();

    expect(find.byType(ServicesSearchPage), findsOneWidget);
  });

  testWidgets('the bar under the feed holds the five destinations', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byType(AppBottomBar), findsOneWidget);
    // The active destination (home) rides in the elevated badge, the other
    // four sit in the row.
    expect(find.byKey(const ValueKey('active-nav-home')), findsOneWidget);
    for (final key in [
      'nav-categories',
      'nav-assistant',
      'nav-favorites',
      'nav-account',
    ]) {
      expect(find.byKey(ValueKey(key)), findsWidgets);
    }
  });

  testWidgets('a details page drops the bar while a browsing page keeps it', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('header-notifications')));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomBar), findsOneWidget);

    await _openBackendSearch(tester, 'cafe');
    expect(find.byType(ServicesSearchPage), findsOneWidget);
    expect(find.byType(AppBottomBar), findsOneWidget);
  });

  testWidgets('the mark in the middle of the bar opens the AI assistant', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-assistant')).last);
    await tester.pumpAndSettle();

    expect(find.byType(ConversationsPage), findsOneWidget);
  });

  testWidgets('the assistant asks a stranger to sign in', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-assistant')).last);
    await tester.pumpAndSettle();

    expect(find.text('Sign in to chat with the assistant.'), findsOneWidget);
    expect(find.byKey(const ValueKey('conversations-new')), findsNothing);
    verifyNever(() => getIt<GetConversations>().call(any()));

    await tester.tap(find.byKey(const ValueKey('conversations-login')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('signing in from the assistant loads the chats', (tester) async {
    await _pumpApp(tester);
    when(() => getIt<AuthRepository>().login(any())).thenAnswer((_) async {
      await getIt<TokenRepository>().saveToken('t-700');
      return const Success<AuthOutcome>(
        AuthSessionOutcome(AuthSession(user: _imran, token: 't-700')),
      );
    });
    when(() => getIt<GetConversations>().call(any())).thenAnswer(
      (_) async => const Success<List<Conversation>>([
        Conversation(id: 4, title: 'Old Damascus', messagesCount: 2),
      ]),
    );

    await tester.tap(find.byKey(const ValueKey('nav-assistant')).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conversations-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-field')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Old Damascus'), findsOneWidget);
    expect(find.byKey(const ValueKey('conversations-new')), findsOneWidget);
  });

  testWidgets('the bar walks to the sections it names', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-categories')).last);
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-favorites')).last);
    await tester.pumpAndSettle();
    expect(find.byType(ServicesPage), findsOneWidget);
    expect(_lastServicePageRequest().scope, ServiceScope.favorites);
  });

  testWidgets('the account button asks a stranger to sign in', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-account')).last);
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('the sign-in screen gives up the bottom bar', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-account')).last);
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
  });

  testWidgets('signing in from the account button opens the account', (
    tester,
  ) async {
    await _pumpApp(tester);
    when(() => getIt<AuthRepository>().login(any())).thenAnswer((_) async {
      await getIt<TokenRepository>().saveToken('t-700');
      return const Success<AuthOutcome>(
        AuthSessionOutcome(AuthSession(user: _imran, token: 't-700')),
      );
    });

    await tester.tap(find.byKey(const ValueKey('nav-account')).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('login-field')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('the account button opens the profile of a signed-in user', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);

    await tester.tap(find.byKey(const ValueKey('nav-account')).last);
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('opens the services of a region', (tester) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    when(() => getIt<GetRandomRegions>().call(any())).thenAnswer(
      (_) async =>
          const Success<List<Region>>([Region(id: 4, name: 'Barzeh Hills')]),
    );
    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 1,
              name: 'Al Asad',
              categoryName: 'Restaurants',
              address: 'Damascus',
              rating: 0,
              reviewsCount: 0,
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Barzeh Hills'));
    await tester.pumpAndSettle();

    final page = find.byType(ServicesPage);
    expect(page, findsOneWidget);
    expect(
      find.descendant(of: page, matching: find.text('Al Asad')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('Restaurants')),
      findsOneWidget,
    );

    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.region);
    expect(params.scopeId, 4);
  });

  testWidgets('shows the top-rated rail on the home feed', (tester) async {
    await _pumpApp(tester, token: 't-900');

    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 5,
              name: 'Al Asad',
              slug: 'al-asad',
              categoryName: 'Restaurants',
              regionName: 'Mazzeh',
              rating: 4.9,
              reviewsCount: 12,
              distanceText: '400 m',
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    final rail = find.byType(TopRatedRail);
    expect(rail, findsOneWidget);
    expect(find.text('Top rated services'), findsOneWidget);
    expect(
      find.descendant(of: rail, matching: find.text('Al Asad')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('Mazzeh · Restaurants')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('4.9')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('400 m')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: rail,
        matching: find.byKey(const ValueKey('favorite-5')),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => getIt<FavoritesRepository>().add('al-asad')).called(1);
    expect(find.text('Added to favorites'), findsOneWidget);

    final request = _lastServicePageRequestOf(ServiceScope.topRated);
    expect(request.authenticated, isTrue);
    expect(request.userLat, isNull);
  });

  testWidgets('shows the nearest rail with the distances it sorted by', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      return params.scope == ServiceScope.nearby
          ? const Success(
              ServicePage(
                services: [
                  ServiceSummary(
                    id: 7,
                    name: 'Al Baraka',
                    categoryName: 'Bakery',
                    regionName: 'Barzeh',
                    distanceText: '0 m',
                  ),
                ],
                hasMore: false,
                mode: ServiceListingMode.nearby,
              ),
            )
          : const Success(ServicePage(services: [], hasMore: false));
    });

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    final rail = find.byType(NearbyRail);
    expect(rail, findsOneWidget);
    expect(find.text('Nearest to you'), findsOneWidget);
    expect(
      find.descendant(of: rail, matching: find.text('Al Baraka')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('0 m')),
      findsOneWidget,
    );

    final request = _lastServicePageRequestOf(ServiceScope.nearby);
    expect(request.userLat, 33.51);
    expect(request.userLng, 36.29);
  });

  testWidgets('the rail says what it shows when no location was sent', (
    tester,
  ) async {
    await _pumpApp(tester);

    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      return params.scope == ServiceScope.nearby
          ? const Success(
              ServicePage(
                services: [ServiceSummary(id: 8, name: 'Random Row')],
                hasMore: false,
                mode: ServiceListingMode.random,
              ),
            )
          : const Success(ServicePage(services: [], hasMore: false));
    });

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('Picked for you'), findsOneWidget);
    expect(find.text('Nearest to you'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(NearbyRail),
        matching: find.text('Random Row'),
      ),
      findsOneWidget,
    );
    expect(_lastServicePageRequestOf(ServiceScope.nearby).userLat, isNull);
  });

  testWidgets('a nearby listing that will not load leaves the feed alone', (
    tester,
  ) async {
    await _pumpApp(tester);

    when(() => getIt<GetServicePage>().call(any())).thenAnswer((
      invocation,
    ) async {
      final params = invocation.positionalArguments.single as ServicePageParams;
      return params.scope == ServiceScope.nearby
          ? const FailureResult(ServerFailure())
          : const Success(
              ServicePage(
                services: [ServiceSummary(id: 9, name: 'Al Asad')],
                hasMore: false,
              ),
            );
    });

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    // A rail with nothing to show collapses, and the finder skips the subtree
    // of a zero-sized box, so the feed never reserves a gap for the failure.
    expect(find.byType(NearbyRail), findsNothing);
    expect(find.text('Nearest to you'), findsNothing);
    expect(find.text('Picked for you'), findsNothing);
    // The top-rated rail still carries its own list.
    expect(find.text('Al Asad'), findsOneWidget);
  });

  testWidgets('asks the signed-in top-ten endpoint once a token exists', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900');
    await tester.pumpAndSettle();

    final request = _lastServicePageRequestOf(ServiceScope.topRated);
    expect(request.scope, ServiceScope.topRated);
    expect(request.authenticated, isTrue);
  });

  testWidgets('opens favorites from the drawer and drops a removed heart', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900');

    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 2,
              name: 'Imran',
              slug: 'amran-1',
              categoryName: 'Restaurants',
              isFavorited: true,
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-favorites')));
    await tester.pumpAndSettle();

    final page = find.byType(ServicesPage);
    expect(page, findsOneWidget);
    expect(
      find.descendant(
        of: page,
        matching: find.byIcon(AppIcons.favorite_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('favorite-2')));
    await tester.pumpAndSettle();

    verify(() => getIt<FavoritesRepository>().remove('amran-1')).called(1);
    expect(find.text('Removed from favorites'), findsOneWidget);
    expect(find.text('Imran'), findsNothing);
    expect(
      find.text(
        'No favorites yet — tap the heart on a service to keep it here.',
      ),
      findsOneWidget,
    );

    final params = _lastServicePageRequest();
    expect(params.scope, ServiceScope.favorites);
    expect(params.scopeId, isNull);
  });

  testWidgets('adds a favorite from a category listing', (tester) async {
    await _pumpApp(tester, token: 't-900');

    when(() => getIt<GetRandomCategories>().call(any())).thenAnswer(
      (_) async => const Success<List<ExploreCategory>>([
        ExploreCategory(id: 1, name: 'Shawarma Streets'),
      ]),
    );
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Shawarma Streets')],
          hasMore: false,
        ),
      ),
    );
    when(() => getIt<GetServicePage>().call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [
            ServiceSummary(
              id: 9,
              name: 'Imran',
              slug: 'amran-9',
              regionName: 'Mazzeh',
            ),
          ],
          hasMore: false,
        ),
      ),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('categories-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CategoriesPage),
        matching: find.text('Shawarma Streets'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('favorite-9')));
    await tester.pumpAndSettle();

    verify(() => getIt<FavoritesRepository>().add('amran-9')).called(1);
    expect(find.text('Added to favorites'), findsOneWidget);
    expect(find.byIcon(AppIcons.favorite_rounded), findsOneWidget);
  });

  testWidgets('favorites ask to sign in when no account exists', (
    tester,
  ) async {
    await _pumpApp(tester);

    when(
      () => getIt<GetServicePage>().call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-favorites')));
    await tester.pumpAndSettle();

    expect(
      find.text('Favorites need an account. Sign in and try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('the home field hands its words to the services search', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([
      const ServiceSummary(
        id: 5,
        name: 'Al Asad',
        categoryName: 'Restaurants',
        rating: 4.9,
        reviewsCount: 12,
      ),
    ]);

    await _openBackendSearch(tester, 'الاسد');

    expect(find.byType(ServicesSearchPage), findsOneWidget);
    expect(find.text('Al Asad'), findsOneWidget);
    expect(find.text('Restaurants'), findsOneWidget);

    final query = _lastSearchRequest();
    expect(query.text, 'الاسد');
    expect(query.locale, 'en');
    expect(query.authenticated, isFalse);
    expect(query.categoryId, isNull);
  });

  testWidgets('a signed-in search asks the endpoint that knows favorites', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _openBackendSearch(tester, 'الاسد');

    final query = _lastSearchRequest();
    expect(query.authenticated, isTrue);
    expect(find.text('Al Asad'), findsOneWidget);
  });

  testWidgets('the location the user allowed travels without an order', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      location: const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _openBackendSearch(tester, 'الاسد');

    final query = _lastSearchRequest();
    expect(query.userLat, 33.51);
    expect(query.userLng, 36.29);
    expect(query.sort, isNull);
  });

  testWidgets('a category chosen in the sheet narrows the words on screen', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);
    when(() => getIt<GetCategoryPage>().call(any())).thenAnswer(
      (_) async => const Success(
        CategoryPage(
          categories: [ExploreCategory(id: 1, name: 'Restaurants')],
          hasMore: false,
        ),
      ),
    );

    await _openBackendSearch(tester, 'الاسد');
    await _chooseFromSheet(
      tester,
      tileKey: 'filter-category',
      search: 'res',
      option: 'Restaurants',
    );

    final query = _lastSearchRequest();
    expect(query.text, 'الاسد');
    expect(query.categoryId, 1);
    expect(find.text('Restaurants'), findsWidgets);
  });

  testWidgets('a region chosen in its sheet narrows the words too', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);
    when(() => getIt<GetRegionPage>().call(any())).thenAnswer(
      (_) async => const Success(
        RegionPage(regions: [Region(id: 4, name: 'Barzeh')], hasMore: false),
      ),
    );

    await _openBackendSearch(tester, 'الاسد');
    await _chooseFromSheet(
      tester,
      tileKey: 'filter-region',
      search: 'bar',
      option: 'Barzeh',
    );

    final query = _lastSearchRequest();
    expect(query.regionId, 4);
    expect(query.categoryId, isNull);
  });

  testWidgets('the order and the minimum rating reach the endpoint', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _openBackendSearch(tester, 'الاسد');

    await _chooseFromMenu(tester, 'filter-sort', 'Nearest');
    await _chooseFromMenu(tester, 'filter-rating', '4.0+');

    final query = _lastSearchRequest();
    expect(query.sort, ServiceSort.distance);
    expect(query.minRating, 4);
  });

  testWidgets('clearing the filters leaves the words and searches again', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _openBackendSearch(tester, 'الاسد');
    await _chooseFromMenu(tester, 'filter-sort', 'Top rated');

    expect(find.byKey(const ValueKey('search-clear-filters')), findsOneWidget);
    final clear = find.byKey(const ValueKey('search-clear-filters'));
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();

    final query = _lastSearchRequest();
    expect(query.text, 'الاسد');
    expect(query.sort, isNull);
    expect(query.minRating, isNull);
    expect(find.byKey(const ValueKey('search-clear-filters')), findsNothing);
  });

  testWidgets('a search that matched nothing says so without a retry', (
    tester,
  ) async {
    await _pumpApp(tester);

    await _openBackendSearch(tester, 'الاسد');

    expect(find.text('Nothing matched that search'), findsOneWidget);
    expect(find.byKey(const ValueKey('search-retry')), findsNothing);
  });

  testWidgets('a failed search is retried from the message', (tester) async {
    await _pumpApp(tester);
    _stubSearchFailure();

    await _openBackendSearch(tester, 'الاسد');

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );

    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);
    await tester.tap(find.byKey(const ValueKey('search-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Al Asad'), findsOneWidget);
    expect(_searchLog.length, 2);
  });

  testWidgets('typing pauses before the next request', (tester) async {
    await _pumpApp(tester);
    _stubSearchResults([const ServiceSummary(id: 5, name: 'Al Asad')]);

    await _openBackendSearch(tester, 'ال');
    expect(_searchLog.length, 1);

    await tester.enterText(find.byKey(const ValueKey('search-field')), 'الاسد');
    await tester.pump();
    expect(_searchLog.length, 1);

    await tester.pump(const Duration(milliseconds: 320));
    await tester.pumpAndSettle();
    expect(_searchLog.length, 2);
    expect(_lastSearchRequest().text, 'الاسد');
  });

  testWidgets('the next page lands below what is already on screen', (
    tester,
  ) async {
    await _pumpApp(tester);
    _stubSearchResults([
      const ServiceSummary(id: 5, name: 'Al Asad'),
    ], nextPage: 2);

    await _openBackendSearch(tester, 'الاسد');

    _stubSearchResults([const ServiceSummary(id: 6, name: 'Al Asad Two')]);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(find.text('Al Asad'), findsOneWidget);
    expect(find.text('Al Asad Two'), findsOneWidget);
    expect(_searchLog.length, 2);
    expect(_lastSearchRequest().page, 2);
  });

  testWidgets('the drawer offers login and register while signed out', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-login')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-register')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-account')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('password-field')), findsOneWidget);
  });

  testWidgets('an empty login form never reaches the endpoint', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsWidgets);
    verifyNever(() => getIt<AuthRepository>().login(any()));
  });

  testWidgets('the login form only marks fields after the first submit', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('the login password can be revealed and hidden', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    TextField passwordField() => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const ValueKey('password-field')),
        matching: find.byType(TextField),
      ),
    );
    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byIcon(AppIcons.visibility_off_rounded));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);

    await tester.tap(find.byIcon(AppIcons.visibility_rounded));
    await tester.pump();
    expect(passwordField().obscureText, isTrue);
  });

  testWidgets('signing in stores the token and greets the account', (
    tester,
  ) async {
    await _pumpApp(tester);
    when(() => getIt<AuthRepository>().login(any())).thenAnswer((_) async {
      await getIt<TokenRepository>().saveToken('t-700');
      return const Success<AuthOutcome>(
        AuthSessionOutcome(AuthSession(user: _imran, token: 't-700')),
      );
    });

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-field')),
      ' 0944444444 ',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<AuthRepository>().login(
        const Credentials(login: '0944444444', password: 'secret1'),
      ),
    ).called(1);
    expect(find.byType(LoginPage), findsNothing);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Imran Alsalame'), findsOneWidget);
    expect(find.text('0944444444'), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-logout')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-login')), findsNothing);
  });

  testWidgets('a rejected login keeps the form and shows why', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-field')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'wrong-one',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('These credentials do not match our records.'),
      findsOneWidget,
    );
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('a login applies the language the account asked for', (
    tester,
  ) async {
    await _pumpApp(tester);
    when(() => getIt<AuthRepository>().login(any())).thenAnswer(
      (_) async => const Success<AuthOutcome>(
        AuthSessionOutcome(
          AuthSession(
            user: AuthUser(
              id: 12,
              fullName: 'Imran Alsalame',
              mobile: '0944444444',
              locale: 'ar',
            ),
            token: 't-700',
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-field')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    verify(() => getIt<LocaleRepository>().saveLocaleCode('ar')).called(1);
  });

  testWidgets('signing out from the drawer forgets the account', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Imran Alsalame'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drawer-logout')));
    await tester.pumpAndSettle();

    verify(() => getIt<AuthRepository>().signOut()).called(1);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-login')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-account')), findsNothing);
  });

  testWidgets('the login form hands over to the register form', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-login')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-register')));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.byKey(const ValueKey('register-full-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('register-gender')), findsOneWidget);
  });

  testWidgets('a register that has to match twice stops before the API', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-register')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Imran Alsalame',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-mobile')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'secret1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm')),
      'secret2',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pumpAndSettle();

    expect(find.text('The two passwords do not match'), findsOneWidget);
    verifyNever(() => getIt<AuthRepository>().register(any()));
  });

  testWidgets('a register without a chosen gender asks for one', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-register')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Imran Alsalame',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-mobile')),
      '0944444444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'secret1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Choose your gender'), findsOneWidget);
    verifyNever(() => getIt<AuthRepository>().register(any()));
  });

  testWidgets('creating an account sends the choice and signs the user in', (
    tester,
  ) async {
    await _pumpApp(tester);
    when(() => getIt<AuthRepository>().register(any())).thenAnswer((_) async {
      await getIt<TokenRepository>().saveToken('t-800');
      return const Success<AuthOutcome>(
        AuthSessionOutcome(AuthSession(user: _imran, token: 't-800')),
      );
    });

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-register')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register-full-name')),
      'Imran Alsalame',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-mobile')),
      '0944444444',
    );
    expect(find.text('0944444444'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('register-password')),
      'secret1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm')),
      'secret1',
    );
    await tester.tap(find.text('Female'));
    await tester.tap(find.byKey(const ValueKey('register-submit')));
    await tester.pumpAndSettle();

    final registration =
        verify(
              () => getIt<AuthRepository>().register(captureAny()),
            ).captured.single
            as Registration;
    expect(registration.fullName, 'Imran Alsalame');
    expect(registration.mobile, '963944444444');
    expect(registration.gender, AuthGender.female);
    expect(registration.email, isNull);
    expect(registration.address, isNull);
    expect(registration.locale, 'en');

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-account')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-register')), findsNothing);
  });

  testWidgets('the register page offers the vendor application', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-register')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-vendor-join')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorJoinPage), findsOneWidget);
    expect(find.byKey(const ValueKey('join-full-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('join-region-tile')), findsOneWidget);
    expect(find.byKey(const ValueKey('join-category-tile')), findsOneWidget);
  });

  testWidgets('the signed-out drawer offers the vendor application', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-vendor-join')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('drawer-vendor-join')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorJoinPage), findsOneWidget);
  });

  testWidgets('the application fills its region from the searched list', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openVendorJoin(tester);

    await _chooseFromSheet(
      tester,
      tileKey: 'join-region-tile',
      search: 'مزة',
      option: 'المزة',
    );

    verify(
      () => getIt<VendorPickerRepository>().regions(
        locale: any(named: 'locale'),
        query: 'مزة',
      ),
    ).called(1);
    expect(find.text('المزة'), findsOneWidget);
  });

  testWidgets('an application without a chosen region stops at the form', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openVendorJoin(tester);
    await _fillJoinAccount(tester);
    await _pickJoinGender(tester);
    await _scrollAndEnter(tester, 'join-name-ar', 'الاسد');
    await _scrollAndEnter(tester, 'join-name-en', 'Asad');

    await _scrollAndTap(tester, 'join-submit');

    expect(find.text('Choose the region your service is in'), findsOneWidget);
    verifyNever(() => getIt<AuthRepository>().joinRequest(any()));
  });

  testWidgets('a sent application signs the applicant straight in', (
    tester,
  ) async {
    await _pumpApp(tester);

    when(() => getIt<AuthRepository>().joinRequest(any())).thenAnswer((
      _,
    ) async {
      await getIt<TokenRepository>().saveToken('t-900');
      return const Success<AuthOutcome>(
        AuthSessionOutcome(AuthSession(user: _imran, token: 't-900')),
      );
    });

    await _openVendorJoin(tester);
    await _fillJoinAccount(tester);
    await _pickJoinGender(tester);
    await _scrollAndEnter(tester, 'join-name-ar', 'الاسد');
    await _scrollAndEnter(tester, 'join-name-en', 'Asad');
    await _chooseFromSheet(
      tester,
      tileKey: 'join-region-tile',
      search: 'مزة',
      option: 'المزة',
    );
    await _chooseFromSheet(
      tester,
      tileKey: 'join-category-tile',
      search: 'مطاعم',
      option: 'مطاعم',
    );

    await _scrollAndTap(tester, 'join-submit');

    final application =
        verify(
              () => getIt<AuthRepository>().joinRequest(captureAny()),
            ).captured.single
            as JoinRequest;
    expect(application.fullName, 'Imran Alsalame');
    expect(application.gender, AuthGender.female);
    expect(application.regionId, 1);
    expect(application.categoryId, 4);
    expect(application.nameAr, 'الاسد');
    expect(application.email, isNull);
    expect(application.mainImage, isNull);

    expect(find.text('Request sent — an admin will review it'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-account')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-vendor-join')), findsNothing);
  });

  testWidgets('shows a location permission message when denied', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(
      find.text(
        'We use your location to find places around you. Please enable it in system settings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('picks up location access granted while the app was away', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('Open settings'), findsOneWidget);

    when(() => getIt<HasLocationAccess>()()).thenAnswer((_) async => true);
    when(() => getIt<GetCurrentLocation>().call(any())).thenAnswer(
      (_) async =>
          const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Open settings'), findsNothing);
    expect(find.text('No services here yet'), findsOneWidget);
    expect(_lastServicePageRequestOf(ServiceScope.nearby).userLat, 33.51);
  });

  testWidgets('refresh retries location while access is blocked', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('Open settings'), findsOneWidget);

    when(() => getIt<GetCurrentLocation>().call(any())).thenAnswer(
      (_) async =>
          const Success(UserLocation(latitude: 33.51, longitude: 36.29)),
    );

    await _refreshHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('Open settings'), findsNothing);
    expect(find.text('No services here yet'), findsOneWidget);
  });

  testWidgets('the account tile opens the profile with the stored fields', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);
    await _openProfileDetails(tester);

    expect(find.byType(ProfilePage), findsOneWidget);
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('profile-name')))
          .controller
          .text,
      'Imran Alsalame',
    );
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('profile-address')))
          .controller
          .text,
      'Straight Street',
    );
    expect(
      tester
          .widget<SegmentedButton<AuthGender>>(
            find.byKey(const ValueKey('profile-gender')),
          )
          .selected,
      {AuthGender.male},
    );
    verify(() => getIt<ProfileRepository>().load('en')).called(1);
  });

  testWidgets('editing the name saves the fields the endpoint edits', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);
    await _openProfileDetails(tester);

    await tester.enterText(
      find.byKey(const ValueKey('profile-name')),
      'Imran Hoteish',
    );
    await _scrollAndTap(tester, 'profile-save');
    await tester.pumpAndSettle();

    final edit =
        verify(
              () => getIt<ProfileRepository>().update(
                edit: captureAny(named: 'edit'),
                locale: 'en',
              ),
            ).captured.single
            as ProfileEdit;
    expect(edit.fullName, 'Imran Hoteish');
    expect(edit.gender, AuthGender.male);
    expect(edit.address, 'Straight Street');
    expect(find.text('Profile updated successfully'), findsOneWidget);
  });

  testWidgets('a rejected save shows the sentence the backend wrote', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(
      () => getIt<ProfileRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure('The full name field is required.'),
      ),
    );

    await _openProfile(tester);
    await _openProfileDetails(tester);
    await tester.enterText(find.byKey(const ValueKey('profile-name')), '');
    await _scrollAndTap(tester, 'profile-save');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Required'), findsOneWidget);
    verifyNever(
      () => getIt<ProfileRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('a name the server rejects still leaves the form to fix', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(
      () => getIt<ProfileRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure('The full name has already been taken.'),
      ),
    );

    await _openProfile(tester);
    await _openProfileDetails(tester);
    await tester.enterText(
      find.byKey(const ValueKey('profile-name')),
      'Someone Else',
    );
    await _scrollAndTap(tester, 'profile-save');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('The full name has already been taken.'), findsOneWidget);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('the remove-photo button appears only with a picture', (
    tester,
  ) async {
    const withPicture = AuthUser(
      id: 12,
      fullName: 'Imran Alsalame',
      mobile: '0944444444',
      address: 'Straight Street',
      avatar: 'https://dalildimashq.com/storage/avatars/99.jpg',
    );
    var reads = 0;
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(() => getIt<ProfileRepository>().load(any())).thenAnswer((_) async {
      reads++;
      return Success(reads == 1 ? withPicture : _profile);
    });

    await _openProfile(tester);
    expect(find.byKey(const ValueKey('profile-remove-photo')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-remove-photo')));
    await tester.pumpAndSettle();

    verify(() => getIt<ProfileRepository>().removeAvatar()).called(1);
    expect(find.byKey(const ValueKey('profile-remove-photo')), findsNothing);
    verify(() => getIt<ProfileRepository>().load('en')).called(2);
  });

  testWidgets('change photo uploads what the gallery handed back', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(() => getIt<AvatarPicker>().pick()).thenAnswer((_) async => _picked);

    await _openProfile(tester);
    await tester.tap(find.byKey(const ValueKey('profile-change-photo')));
    await tester.pumpAndSettle();

    verify(
      () =>
          getIt<ProfileRepository>().uploadAvatar(file: _picked, locale: 'en'),
    ).called(1);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('backing out of the gallery uploads nothing', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);

    await _openProfile(tester);
    await tester.tap(find.byKey(const ValueKey('profile-change-photo')));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<ProfileRepository>().uploadAvatar(
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('the password page refuses a mismatch before the endpoint', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-password-tile')));
    await tester.pumpAndSettle();

    expect(find.byType(ChangePasswordPage), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('current-password-field')),
      'secret1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('new-password-field')),
      'secret2',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password-field')),
      'secret3',
    );
    await tester.tap(find.byKey(const ValueKey('password-submit')));
    await tester.pumpAndSettle();

    expect(find.text('The two passwords do not match'), findsOneWidget);
    verifyNever(() => getIt<ProfileRepository>().changePassword(any()));
  });

  testWidgets('a wrong current password is shown as the backend wrote it', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(() => getIt<ProfileRepository>().changePassword(any())).thenAnswer(
      (_) async =>
          const FailureResult(ServerFailure('Current password is incorrect')),
    );

    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-password-tile')));
    await tester.pumpAndSettle();
    await _fillPasswords(tester);
    await tester.tap(find.byKey(const ValueKey('password-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Current password is incorrect'), findsOneWidget);
    expect(find.byType(ChangePasswordPage), findsOneWidget);
  });

  testWidgets('a changed password reports the success and leaves', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);

    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-password-tile')));
    await tester.pumpAndSettle();
    await _fillPasswords(tester);
    await tester.tap(find.byKey(const ValueKey('password-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Password changed successfully'), findsOneWidget);
    expect(find.byType(ChangePasswordPage), findsNothing);
  });

  testWidgets('deleting waits for the password before it asks', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-delete-tile')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'This removes your account for good. Enter your password to confirm.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('delete-account-confirm')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const ValueKey('delete-account-password')),
      '12345678',
    );
    await tester.pump();

    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('delete-account-confirm')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('canceling leaves the account alone', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-delete-tile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('delete-account-cancel')));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
    verifyNever(() => getIt<ProfileRepository>().deleteAccount(any()));
  });

  testWidgets('a vendor still holding services keeps its account', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(() => getIt<ProfileRepository>().deleteAccount(any())).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure(
          'Cannot delete vendor account with services. Contact admin first.',
        ),
      ),
    );

    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-delete-tile')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('delete-account-password')),
      '12345678',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('delete-account-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text(
        'Cannot delete vendor account with services. Contact admin first.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('delete-account-confirm')),
      findsOneWidget,
    );
    verifyNever(() => getIt<AuthRepository>().signOut());
  });

  testWidgets('confirming the deletion signs this device out', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);

    await _openProfile(tester);
    await _openProfileSettings(tester);
    await tester.tap(find.byKey(const ValueKey('profile-delete-tile')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('delete-account-password')),
      '12345678',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('delete-account-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<ProfileRepository>().deleteAccount('12345678'),
    ).called(1);
    expect(find.text('Account deleted'), findsOneWidget);
    expect(find.byType(ProfilePage), findsNothing);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-login')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-account')), findsNothing);
  });

  testWidgets('logging out from the profile clears the session', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await _openProfile(tester);

    await _scrollAndTap(tester, 'profile-logout-tile');
    await tester.pumpAndSettle();

    expect(find.text('Are you sure you want to log out?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('logout-confirm')));
    await tester.pumpAndSettle();

    verify(() => getIt<AuthRepository>().signOut()).called(1);
    expect(find.byType(ProfilePage), findsNothing);

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-login')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-account')), findsNothing);
  });

  testWidgets('a profile that will not load offers a retry', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(
      () => getIt<ProfileRepository>().load(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _openProfile(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('profile-save')), findsNothing);
  });

  testWidgets('the drawer keeps the service row from a plain account', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('drawer-account')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer-vendor')), findsNothing);
  });

  testWidgets('a vendor account gets the service row and its fields', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    expect(find.byType(VendorServicePage), findsOneWidget);
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('vendor-name-ar')))
          .controller
          .text,
      'الاسد',
    );
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('vendor-maps-url')))
          .controller
          .text,
      'https://maps.app.goo.gl/g22L9Fc5YDcy7FCC7',
    );
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
          .controller
          .text,
      '33.0',
    );
    expect(find.text('المزة · مطاعم'), findsOneWidget);
    verify(() => getIt<VendorRepository>().load('en')).called(1);
  });

  testWidgets('saving the form sends the nine fields the endpoint edits', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await tester.enterText(
      find.byKey(const ValueKey('vendor-name-en')),
      'Asad',
    );
    await _scrollAndTap(tester, 'vendor-save');
    await tester.pumpAndSettle();

    final edit =
        verify(
              () => getIt<VendorRepository>().update(
                edit: captureAny(named: 'edit'),
                locale: 'en',
              ),
            ).captured.single
            as VendorServiceEdit;
    expect(edit.nameAr, 'الاسد');
    expect(edit.nameEn, 'Asad');
    expect(edit.addressAr, 'دمشق');
    expect(edit.googleMapsUrl, 'https://maps.app.goo.gl/g22L9Fc5YDcy7FCC7');
    expect(edit.lat, 33.0);
    expect(edit.lng, isNull);
    expect(edit.descriptionEn, 'amran');
    expect(find.text('Service updated successfully'), findsOneWidget);
  });

  testWidgets('a rejected edit shows the sentence the backend wrote', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => const FailureResult(
        ServerFailure('The google maps url must be a valid URL.'),
      ),
    );

    await _openVendorService(tester);
    await _scrollAndTap(tester, 'vendor-save');
    await tester.pumpAndSettle();

    expect(
      find.text('The google maps url must be a valid URL.'),
      findsOneWidget,
    );
    expect(find.text('Service updated successfully'), findsNothing);
  });

  testWidgets('a coordinate outside the allowed range is caught here', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await tester.enterText(find.byKey(const ValueKey('vendor-lat')), '91');
    await _scrollAndTap(tester, 'vendor-save');
    await tester.pumpAndSettle();

    expect(find.text('Latitude must be between -90 and 90'), findsOneWidget);
    verifyNever(
      () => getIt<VendorRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('a maps link that is not a link is caught here', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await tester.enterText(
      find.byKey(const ValueKey('vendor-maps-url')),
      'maps.app.goo.gl',
    );
    await _scrollAndTap(tester, 'vendor-save');
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a link starting with http or https'),
      findsOneWidget,
    );
    verifyNever(
      () => getIt<VendorRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('an empty name is refused before the request', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await tester.enterText(find.byKey(const ValueKey('vendor-name-ar')), '');
    await _scrollAndTap(tester, 'vendor-save');
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsOneWidget);
    verifyNever(
      () => getIt<VendorRepository>().update(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('the vendor pins the service location on a map', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await _scrollAndTap(tester, 'vendor-pick-location');

    expect(find.byType(VendorLocationPickerPage), findsOneWidget);
    expect(find.byKey(const ValueKey('location-confirm')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('location-confirm')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorLocationPickerPage), findsNothing);
    final lat = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
        .controller
        .text;
    final lng = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lng')))
        .controller
        .text;
    expect(double.tryParse(lat), isNotNull);
    expect(double.tryParse(lng), isNotNull);
  });

  testWidgets('a pin on the map changes the coordinate fields', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    final beforeLat = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
        .controller
        .text;

    await _scrollAndTap(tester, 'vendor-pick-location');

    final map = find.byType(FlutterMap);
    expect(map, findsOneWidget);
    await tester.tapAt(tester.getCenter(map) + const Offset(80, -60));
    await tester.pump();

    final shown = tester
        .widget<Text>(find.byKey(const ValueKey('location-coordinates')))
        .data!;

    await tester.tap(find.byKey(const ValueKey('location-confirm')));
    await tester.pumpAndSettle();

    final afterLat = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
        .controller
        .text;
    final afterLng = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lng')))
        .controller
        .text;

    final shownLat = double.parse(shown.split(', ').first);
    expect(double.parse(afterLat), closeTo(shownLat, 0.0001));
    expect(double.parse(afterLng), isNot(0));
    expect(afterLat, isNot(beforeLat));

    final mapsUrl = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-maps-url')))
        .controller
        .text;
    expect(mapsUrl, contains('query=$afterLat,$afterLng'));
  });

  testWidgets('searching the map moves the pin to the found place', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<PlaceSearchService>().search('مطعم', language: 'en'),
    ).thenAnswer(
      (_) async => const [
        PlaceSearchResult(
          label: 'Restaurant, Damascus',
          point: LatLng(33.51, 36.29),
        ),
      ],
    );

    await _openVendorService(tester);
    await _scrollAndTap(tester, 'vendor-pick-location');

    await tester.enterText(
      find.byKey(const ValueKey('map-search-field')),
      'مطعم',
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    expect(find.text('Restaurant, Damascus'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('map-search-result-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('location-confirm')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
          .controller
          .text,
      '33.510000',
    );
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lng')))
          .controller
          .text,
      '36.290000',
    );
  });

  testWidgets('the map search fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<PlaceSearchService>().search(
        any(),
        language: any(named: 'language'),
      ),
    ).thenAnswer(
      (_) async => const [
        PlaceSearchResult(
          label: 'A very long restaurant name that wraps over two lines',
          point: LatLng(33.51, 36.29),
        ),
        PlaceSearchResult(label: 'Second place', point: LatLng(33.52, 36.28)),
        PlaceSearchResult(label: 'Third place', point: LatLng(33.53, 36.27)),
        PlaceSearchResult(label: 'Fourth place', point: LatLng(33.54, 36.26)),
        PlaceSearchResult(label: 'Fifth place', point: LatLng(33.55, 36.25)),
      ],
    );

    await _openVendorService(tester);
    await _scrollAndTap(tester, 'vendor-pick-location');

    await tester.enterText(
      find.byKey(const ValueKey('map-search-field')),
      'مطعم',
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    expect(find.byType(VendorLocationPickerPage), findsOneWidget);
    expect(find.text('Second place'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving the map with back keeps the pin', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    final beforeLat = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
        .controller
        .text;

    await _scrollAndTap(tester, 'vendor-pick-location');
    final map = find.byType(FlutterMap);
    await tester.tapAt(tester.getCenter(map) + const Offset(-70, 50));
    await tester.pump();

    final picker = tester.element(find.byType(VendorLocationPickerPage));
    Navigator.of(picker).maybePop();
    await tester.pumpAndSettle();

    expect(find.byType(VendorLocationPickerPage), findsNothing);
    final afterLat = tester
        .widget<AuthTextField>(find.byKey(const ValueKey('vendor-lat')))
        .controller
        .text;
    expect(afterLat, isNot(beforeLat));
  });

  testWidgets('a service without a maps link gets one', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await tester.enterText(find.byKey(const ValueKey('vendor-maps-url')), '');
    await tester.enterText(find.byKey(const ValueKey('vendor-lat')), '33.511');
    await tester.enterText(find.byKey(const ValueKey('vendor-lng')), '36.293');
    await _scrollAndTap(tester, 'vendor-save');

    final edit =
        verify(
              () => getIt<VendorRepository>().update(
                edit: captureAny(named: 'edit'),
                locale: any(named: 'locale'),
              ),
            ).captured.single
            as VendorServiceEdit;
    expect(
      edit.googleMapsUrl,
      'https://www.google.com/maps/search/?api=1&query=33.511,36.293',
    );
  });

  testWidgets('removing the cover picture re-reads the service', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    var reads = 0;
    when(() => getIt<VendorRepository>().load('en')).thenAnswer((_) async {
      reads++;
      return Success(reads == 1 ? _vendorService : _serviceWithoutImage);
    });

    await _openVendorService(tester);
    expect(find.byKey(const ValueKey('vendor-remove-image')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('vendor-remove-image')));
    await tester.pumpAndSettle();

    verify(getIt<VendorRepository>().removeMainImage).called(1);
    expect(reads, 2);
    expect(find.byKey(const ValueKey('vendor-remove-image')), findsNothing);
    expect(find.text('Remove cover photo'), findsNothing);
  });

  testWidgets('a refused removal shows what the backend said', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorRepository>().removeMainImage(),
    ).thenAnswer((_) async => const FailureResult(ServerFailure('No image')));

    await _openVendorService(tester);
    await tester.tap(find.byKey(const ValueKey('vendor-remove-image')));
    await tester.pumpAndSettle();

    expect(find.text('No image'), findsOneWidget);
    expect(find.byKey(const ValueKey('vendor-remove-image')), findsOneWidget);
  });

  testWidgets('the vendor password page keeps its own endpoint', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorService(tester);

    await _scrollAndTap(tester, 'vendor-password-tile');
    expect(find.byType(VendorPasswordPage), findsOneWidget);

    await _fillPasswords(tester);
    await tester.tap(find.byKey(const ValueKey('password-submit')));
    await tester.pumpAndSettle();

    final change =
        verify(
              () => getIt<VendorRepository>().changePassword(captureAny()),
            ).captured.single
            as PasswordChange;
    expect(change.currentPassword, 'secret1');
    expect(change.password, 'secret2');
    expect(find.text('Password changed successfully'), findsOneWidget);
    expect(find.byType(VendorPasswordPage), findsNothing);
    verifyNever(() => getIt<ProfileRepository>().changePassword(any()));
  });

  testWidgets('a service that will not load offers a retry', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorRepository>().load(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _openVendorService(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('vendor-save')), findsNothing);
  });

  testWidgets('a vendor account gets the contact lines grouped by type', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);

    expect(find.byType(VendorContactsPage), findsOneWidget);
    expect(find.text('هاتف'), findsOneWidget);
    expect(find.text('بريد إلكتروني'), findsOneWidget);
    expect(find.text('0999111222'), findsOneWidget);
    expect(find.text('0999111333'), findsOneWidget);
    expect(find.text('amran1@gmail.com'), findsOneWidget);
    // The group header counts its own rows, so the number is the server's.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Primary'), findsOneWidget);
  });

  testWidgets('adding a contact sends the type and the value it picked', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);
    await _openContactForm(tester);

    expect(find.byType(VendorContactFormPage), findsOneWidget);
    await _fillContactForm(tester, label: 'واتساب', value: '+9630933314349');

    final edit =
        verify(
              () => getIt<VendorContactRepository>().add(
                edit: captureAny(named: 'edit'),
                locale: any(named: 'locale'),
              ),
            ).captured.single
            as VendorContactEdit;
    expect(edit.type, 'whatsapp');
    expect(edit.value, '+9630933314349');
    expect(find.byType(VendorContactFormPage), findsNothing);
    expect(find.text('Contact saved'), findsOneWidget);
  });

  testWidgets('the type list the form offers comes from the endpoint', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);
    await _openContactForm(tester);
    await tester.tap(find.byKey(const ValueKey('contact-type-tile')));
    await tester.pumpAndSettle();

    verify(
      () =>
          getIt<VendorContactRepository>().types(locale: any(named: 'locale')),
    ).called(1);
    expect(find.widgetWithText(ListTile, 'هاتف'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'واتساب'), findsOneWidget);
  });

  testWidgets('a line without a value stops at the form', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);
    await _openContactForm(tester);
    await _chooseContactType(tester, 'واتساب');

    await tester.tap(find.byKey(const ValueKey('contact-save')));
    await tester.pumpAndSettle();

    expect(find.text('Enter the number, address or link'), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-value-field')), findsOneWidget);
    verifyNever(
      () => getIt<VendorContactRepository>().add(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('a line without a chosen type stops at the form', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);
    await _openContactForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('contact-value-field')),
      '+9630933314349',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('contact-save')));
    await tester.pumpAndSettle();

    expect(find.text('Choose the kind of contact'), findsOneWidget);
    verifyNever(
      () => getIt<VendorContactRepository>().add(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('editing opens on the line and writes back to its id', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);
    await _openContactForm(tester, editId: 6);

    expect(
      tester
          .widget<AuthTextField>(
            find.byKey(const ValueKey('contact-value-field')),
          )
          .controller
          .text,
      'amran1@gmail.com',
    );
    expect(find.byKey(const ValueKey('contact-type-tile')), findsOneWidget);
    expect(find.text('بريد إلكتروني'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('contact-save')));
    await tester.pumpAndSettle();

    final edit =
        verify(
              () => getIt<VendorContactRepository>().update(
                id: 6,
                edit: captureAny(named: 'edit'),
                locale: any(named: 'locale'),
              ),
            ).captured.single
            as VendorContactEdit;
    expect(edit.type, 'email');
    expect(edit.value, 'amran1@gmail.com');
  });

  testWidgets('deleting asks first, then names the line it removes', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);

    await tester.tap(find.byKey(const ValueKey('contact-delete-3')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this contact?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('contact-delete-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorContactRepository>().remove(
        id: 3,
        locale: any(named: 'locale'),
      ),
    ).called(1);
  });

  testWidgets('canceling the question leaves the line where it is', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);

    await tester.tap(find.byKey(const ValueKey('contact-delete-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<VendorContactRepository>().remove(
        id: any(named: 'id'),
        locale: any(named: 'locale'),
      ),
    );
    expect(find.text('0999111333'), findsOneWidget);
  });

  testWidgets('the star moves to the line the vendor taps', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);

    await tester.tap(find.byKey(const ValueKey('contact-primary-3')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorContactRepository>().setPrimary(
        id: 3,
        locale: any(named: 'locale'),
      ),
    ).called(1);
  });

  testWidgets('the line that is already primary has no star to tap', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorContacts(tester);

    final button = tester.widget<IconButton>(
      find.byKey(const ValueKey('contact-primary-2')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a refused write shows the sentence the backend wrote', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorContactRepository>().add(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => const FailureResult(ServerFailure('The value is invalid.')),
    );
    await _openVendorContacts(tester);
    await _openContactForm(tester);
    await _fillContactForm(tester, label: 'واتساب', value: '+9630933314349');

    expect(find.text('The value is invalid.'), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-value-field')), findsOneWidget);
  });

  testWidgets('a contact list that will not load offers a retry', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorContactRepository>().contacts(
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _openVendorContacts(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('contact-add')), findsNothing);

    when(
      () => getIt<VendorContactRepository>().contacts(
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success(_contactGroups));
    await tester.tap(find.byKey(const ValueKey('contacts-retry')));
    await tester.pumpAndSettle();

    expect(find.text('amran1@gmail.com'), findsOneWidget);
  });

  testWidgets('a vendor with no contacts is told the list is empty', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorContactRepository>().contacts(
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success(<ContactGroup>[]));

    await _openVendorContacts(tester);

    expect(find.text('No contacts yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-add')), findsOneWidget);
  });

  testWidgets('the gallery shows each photo against the limit it was given', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorImages(tester);

    expect(find.byType(VendorImagesPage), findsOneWidget);
    expect(find.byKey(const ValueKey('image-tile-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('image-tile-2')), findsOneWidget);
    expect(find.text('2 of 20'), findsOneWidget);
    // Only the picture an admin has not seen yet is badged.
    expect(find.text('Waiting for approval'), findsOneWidget);
    verify(
      () => getIt<VendorImageRepository>().gallery(locale: 'en'),
    ).called(1);
  });

  testWidgets('adding picks a photo, posts it and reads the limit back', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<AvatarPicker>().pick(),
    ).thenAnswer((_) async => _pickedPhoto);

    await _openVendorImages(tester);
    await tester.tap(find.byKey(const ValueKey('image-add')));
    await tester.pumpAndSettle();

    verify(
      () =>
          getIt<VendorImageRepository>().add(file: _pickedPhoto, locale: 'en'),
    ).called(1);
    // The reply names only the one picture it stored, so the page shows the
    // gallery it re-reads instead of the echo.
    verify(
      () => getIt<VendorImageRepository>().gallery(locale: 'en'),
    ).called(2);
  });

  testWidgets('a canceled chooser sends no photo', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorImages(tester);

    await tester.tap(find.byKey(const ValueKey('image-add')));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<VendorImageRepository>().add(
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );
    expect(find.text('2 of 20'), findsOneWidget);
  });

  testWidgets('a full gallery closes the add button and says so', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () =>
          getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
    ).thenAnswer((_) async => const Success(_vendorImagesFull));

    await _openVendorImages(tester);

    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('No room for another photo'), findsOneWidget);
    expect(
      tester
          .widget<FloatingActionButton>(find.byKey(const ValueKey('image-add')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('deleting one photo asks first, then names the picture', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorImages(tester);

    await tester.tap(find.byKey(const ValueKey('image-delete-1')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this photo?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('image-delete-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorImageRepository>().remove(id: 1, locale: 'en'),
    ).called(1);
    verify(
      () => getIt<VendorImageRepository>().gallery(locale: 'en'),
    ).called(2);
  });

  testWidgets('canceling the question leaves the photo where it is', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorImages(tester);

    await tester.tap(find.byKey(const ValueKey('image-delete-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<VendorImageRepository>().remove(
        id: any(named: 'id'),
        locale: any(named: 'locale'),
      ),
    );
    expect(find.byKey(const ValueKey('image-tile-2')), findsOneWidget);
  });

  testWidgets('deleting the set reports how many pictures went away', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorImages(tester);
    when(
      () =>
          getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
    ).thenAnswer((_) async => const Success(_vendorImagesEmpty));

    await tester.tap(find.byKey(const ValueKey('images-delete-all')));
    await tester.pumpAndSettle();
    expect(find.text('Delete every photo of this service?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('images-clear-confirm')));
    await tester.pumpAndSettle();

    verify(() => getIt<VendorImageRepository>().clear(locale: 'en')).called(1);
    expect(find.text('Removed 2 photos'), findsOneWidget);
    expect(find.text('No photos yet'), findsOneWidget);
    // Nothing left to delete, so the button is gone with them.
    expect(find.byKey(const ValueKey('images-delete-all')), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a service with no photos is told the set is empty', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () =>
          getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
    ).thenAnswer((_) async => const Success(_vendorImagesEmpty));

    await _openVendorImages(tester);

    expect(find.text('No photos yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('image-add')), findsOneWidget);
    expect(find.byKey(const ValueKey('images-delete-all')), findsNothing);
  });

  testWidgets('a gallery that will not load offers a retry', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () =>
          getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _openVendorImages(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('image-add')), findsNothing);
    expect(find.byKey(const ValueKey('images-delete-all')), findsNothing);

    when(
      () =>
          getIt<VendorImageRepository>().gallery(locale: any(named: 'locale')),
    ).thenAnswer((_) async => const Success(_vendorImages));
    await tester.tap(find.byKey(const ValueKey('images-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('image-tile-1')), findsOneWidget);
  });

  testWidgets('a refused upload shows the sentence the backend wrote', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<AvatarPicker>().pick(),
    ).thenAnswer((_) async => _pickedPhoto);
    when(
      () => getIt<VendorImageRepository>().add(
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async =>
          const FailureResult(ServerFailure('The image must be an image.')),
    );

    await _openVendorImages(tester);
    await tester.tap(find.byKey(const ValueKey('image-add')));
    await tester.pumpAndSettle();

    expect(find.text('The image must be an image.'), findsOneWidget);
    // A write that was refused reads nothing back, so the set stays as shown.
    verify(
      () => getIt<VendorImageRepository>().gallery(locale: 'en'),
    ).called(1);
    expect(find.text('2 of 20'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the products list shows each row with its price and flags', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);

    expect(find.byType(VendorProductsPage), findsOneWidget);
    // The field sits above the list, since narrowing it is the first thing a
    // vendor does on the page.
    expect(find.byKey(const ValueKey('products-search-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('product-row-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('product-row-7')), findsOneWidget);
    // The row keeps the language the app is showing, not the one it was stored in.
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('قهوة'), findsNothing);
    expect(find.text('1,200 SYP'), findsOneWidget);
    expect(find.text('مقاهي · Quantity: 4'), findsOneWidget);
    // Only the product an admin has not seen, or that the vendor hid, is badged.
    expect(find.text('Waiting for approval'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);
    expect(find.text('Not available'), findsNothing);
    verify(() => getIt<VendorProductRepository>().products(any())).called(1);
  });

  testWidgets('a product with no English half is still named', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(() => getIt<VendorProductRepository>().products(any())).thenAnswer(
      (_) async => const Success(
        VendorProductPage(products: [_juiceProduct], hasMore: false),
      ),
    );

    await _openVendorProducts(tester);

    expect(find.text('عصير'), findsOneWidget);
    // An approved product carries no waiting badge, only the one the vendor
    // hid it with.
    expect(find.text('Waiting for approval'), findsNothing);
    expect(find.text('Hidden'), findsOneWidget);
  });

  testWidgets('the words typed go out as q once typing pauses', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    final reads = _productRequests.length;

    await tester.enterText(
      find.byKey(const ValueKey('products-search-field')),
      'قهوة',
    );
    // Still typing, so nothing has been asked for yet.
    expect(_productRequests, hasLength(reads));

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(_lastProductRequest().text, 'قهوة');
  });

  testWidgets('emptying the field asks for the whole list again', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.enterText(
      find.byKey(const ValueKey('products-search-field')),
      'coffee',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('products-search-clear')));
    await tester.pumpAndSettle();

    expect(_lastProductRequest().text, '');
    expect(find.text('Nothing matched that search'), findsNothing);
  });

  testWidgets('choosing a category narrows the list by its id', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);

    await _chooseFromSheet(
      tester,
      tileKey: 'filter-product-category',
      search: 'مق',
      option: 'مقاهي',
    );

    expect(_lastProductRequest().categoryId, 4);
    // The chip keeps the name so the vendor can see what is on.
    expect(find.text('مقاهي'), findsWidgets);
    expect(
      find.byKey(const ValueKey('products-clear-filters')),
      findsOneWidget,
    );
  });

  testWidgets('the status menu sends the approval state the endpoint spells', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);

    await _chooseFromMenu(tester, 'filter-product-status', 'Pending');

    expect(_lastProductRequest().status, VendorProductStatus.pending);

    await _chooseFromMenu(tester, 'filter-product-status', 'Any status');

    expect(_lastProductRequest().status, isNull);
  });

  testWidgets('clearing the filters drops the words and the state together', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await _chooseFromMenu(tester, 'filter-product-status', 'Approved');
    await tester.enterText(
      find.byKey(const ValueKey('products-search-field')),
      'قهوة',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final clear = find.byKey(const ValueKey('products-clear-filters'));
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();

    expect(_lastProductRequest(), const VendorProductQuery(locale: 'en'));
    // With nothing on, the button that clears it is gone.
    expect(clear, findsNothing);
  });

  testWidgets('load more asks for the next page and appends to the rows', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _stubProductPages(
      tester,
      firstPage: _vendorProducts,
      secondPage: const VendorProductPage(
        products: [_coffeeProduct],
        hasMore: false,
        count: 21,
      ),
    );

    await _openVendorProducts(tester);

    final more = find.byKey(const ValueKey('products-load-more'));
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(_lastProductRequest().page, 2);
    expect(find.byKey(const ValueKey('product-row-3')), findsNWidgets(2));
    expect(more, findsNothing);
  });

  testWidgets('a shop with nothing to sell is told the list is empty', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorProductRepository>().products(any()),
    ).thenAnswer((_) async => const Success(_vendorProductsEmpty));

    await _openVendorProducts(tester);

    expect(find.text('No products yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('product-add')), findsOneWidget);
  });

  testWidgets('a listing that will not load offers a retry', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorProductRepository>().products(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await _openVendorProducts(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('product-add')), findsNothing);

    when(() => getIt<VendorProductRepository>().products(any())).thenAnswer((
      invocation,
    ) async {
      _productRequests.add(
        invocation.positionalArguments.single as VendorProductQuery,
      );
      return const Success(_vendorProducts);
    });
    await tester.tap(find.byKey(const ValueKey('products-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('product-row-3')), findsOneWidget);
  });

  testWidgets('the add form opens without the two flags the endpoint refuses', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);

    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorProductFormPage), findsOneWidget);
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('product-name-ar')))
          .controller
          .text,
      isEmpty,
    );
    expect(find.byKey(const ValueKey('product-active')), findsNothing);
    expect(find.byKey(const ValueKey('product-available')), findsNothing);
    expect(find.byKey(const ValueKey('product-delete')), findsNothing);
  });

  testWidgets('the add form will not send a product with no name or price', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, 'product-save');

    // Both the name and the price are the halves the endpoint requires.
    expect(find.text('Required'), findsNWidgets(2));
    expect(find.text('Enter a price from 0 to 9999999.99'), findsNothing);
    verifyNever(
      () => getIt<VendorProductRepository>().add(
        edit: any(named: 'edit'),
        image: any(named: 'image'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('the add form will not send a price the rules reject', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'product-name-ar', 'قهوة');
    await _scrollAndEnter(tester, 'product-price', '10000000');
    await _scrollAndEnter(tester, 'product-quantity', '1000000');
    await _scrollAndTap(tester, 'product-save');

    expect(find.text('Enter a price from 0 to 9999999.99'), findsOneWidget);
    expect(find.text('Enter a whole number up to 999999'), findsOneWidget);
  });

  testWidgets('a product with no category chosen is held back', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'product-name-ar', 'قهوة');
    await _scrollAndEnter(tester, 'product-price', '1200');
    await _scrollAndTap(tester, 'product-save');

    expect(
      find.text('Choose the category this product belongs to'),
      findsOneWidget,
    );
    verifyNever(
      () => getIt<VendorProductRepository>().add(
        edit: any(named: 'edit'),
        image: any(named: 'image'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('adding picks a category and a photo, posts them and closes', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<AvatarPicker>().pick(),
    ).thenAnswer((_) async => _pickedPng);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();

    await _chooseFromSheet(
      tester,
      tileKey: 'product-category-tile',
      search: 'مق',
      option: 'مقاهي',
    );
    await tester.tap(find.byKey(const ValueKey('product-pick-image')));
    await tester.pumpAndSettle();
    await _scrollAndEnter(tester, 'product-name-ar', 'قهوة');
    await _scrollAndEnter(tester, 'product-name-en', 'Coffee');
    await _scrollAndEnter(tester, 'product-price', '1200');
    await _scrollAndEnter(tester, 'product-quantity', '4');
    await _scrollAndTap(tester, 'product-save');

    verify(
      () => getIt<VendorProductRepository>().add(
        edit: const VendorProductEdit(
          categoryId: 4,
          nameAr: 'قهوة',
          nameEn: 'Coffee',
          price: 1200,
          quantity: 4,
        ),
        image: _pickedPng,
        locale: 'en',
      ),
    ).called(1);
    expect(find.text('Product saved'), findsOneWidget);
    expect(find.byType(VendorProductFormPage), findsNothing);
    // The list the form wrote through reads its first page back.
    verify(() => getIt<VendorProductRepository>().products(any())).called(2);
    expect(find.byKey(const ValueKey('product-row-3')), findsOneWidget);
  });

  testWidgets('editing opens filled and saves through the product id', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);

    await tester.tap(find.byKey(const ValueKey('product-row-3')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Edit product'),
      ),
      findsOneWidget,
    );
    // A whole price opens without a decimal the vendor then has to delete.
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('product-price')))
          .controller
          .text,
      '1200',
    );
    expect(
      tester
          .widget<AuthTextField>(
            find.byKey(const ValueKey('product-description-ar')),
          )
          .controller
          .text,
      isEmpty,
    );
    // Only the edit call takes the two flags.
    expect(find.byKey(const ValueKey('product-active')), findsOneWidget);
    expect(find.byKey(const ValueKey('product-available')), findsOneWidget);

    await _scrollAndEnter(tester, 'product-name-ar', 'قهوة تركي');
    await _scrollAndEnter(tester, 'product-price', '1500');
    await tester.tap(find.byKey(const ValueKey('product-active')));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, 'product-save');

    verify(
      () => getIt<VendorProductRepository>().update(
        id: 3,
        edit: const VendorProductEdit(
          categoryId: 4,
          nameAr: 'قهوة تركي',
          nameEn: 'Coffee',
          price: 1500,
          quantity: 4,
          isActive: false,
          isAvailable: true,
        ),
        image: null,
        locale: 'en',
      ),
    ).called(1);
    expect(find.byType(VendorProductFormPage), findsNothing);
  });

  testWidgets('deleting asks first, then names the product and closes', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-row-3')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('product-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this product?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('product-delete-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorProductRepository>().remove(id: 3, locale: 'en'),
    ).called(1);
    expect(find.text('Product deleted'), findsOneWidget);
    expect(find.byType(VendorProductFormPage), findsNothing);
    verify(() => getIt<VendorProductRepository>().products(any())).called(2);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('backing out of the question leaves the product alone', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-row-3')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('product-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<VendorProductRepository>().remove(
        id: any(named: 'id'),
        locale: any(named: 'locale'),
      ),
    );
    expect(find.byType(VendorProductFormPage), findsOneWidget);
  });

  testWidgets('a refused write shows the sentence the backend wrote', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorProductRepository>().add(
        edit: any(named: 'edit'),
        image: any(named: 'image'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async =>
          const FailureResult(ServerFailure('The price must be a number.')),
    );

    await _openVendorProducts(tester);
    await tester.tap(find.byKey(const ValueKey('product-add')));
    await tester.pumpAndSettle();
    await _chooseFromSheet(
      tester,
      tileKey: 'product-category-tile',
      search: '',
      option: 'مقاهي',
    );
    await _scrollAndEnter(tester, 'product-name-ar', 'قهوة');
    await _scrollAndEnter(tester, 'product-price', '1200');
    await _scrollAndTap(tester, 'product-save');

    expect(find.text('The price must be a number.'), findsOneWidget);
    // A write that was refused reads nothing back, so the form stays open with
    // what was typed still in it.
    expect(find.byType(VendorProductFormPage), findsOneWidget);
    verify(() => getIt<VendorProductRepository>().products(any())).called(1);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the amenities list shows each line with its other name', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);

    expect(find.byType(VendorAmenitiesPage), findsOneWidget);
    expect(find.byKey(const ValueKey('amenity-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('amenity-row-2')), findsOneWidget);
    // The row keeps the language the app is showing and puts the other half
    // underneath, so a vendor reads both names they wrote.
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('واي فاي'), findsOneWidget);
    // Only the line an admin has not seen is badged, and the badge rides on
    // the same line as the other name.
    expect(find.text('قاعة اجتماعات · Waiting for approval'), findsOneWidget);
    expect(find.text('2 of 20'), findsOneWidget);
    verify(
      () => getIt<VendorAmenityRepository>().gallery(locale: 'en'),
    ).called(1);
  });

  testWidgets('a line the vendor wrote in Arabic alone is still named', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _stubAmenityGallery(
      tester,
      const VendorAmenityGallery(
        amenities: [
          VendorAmenity(id: 5, nameAr: 'مواقف سيارات', isApproved: true),
        ],
        maxAllowed: 20,
        canAdd: true,
      ),
    );
    await _openVendorAmenities(tester);

    expect(find.text('مواقف سيارات'), findsOneWidget);
    // With no second name there is nothing to stack under the title.
    expect(find.byKey(const ValueKey('amenity-row-5')), findsOneWidget);
  });

  testWidgets(
    'a service that offered nothing says so, and has nothing to clear',
    (tester) async {
      await _pumpApp(tester, token: 't-900', account: _vendorImran);
      await _stubAmenityGallery(tester, _vendorAmenitiesEmpty);
      await _openVendorAmenities(tester);

      expect(find.text('No amenities yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('amenities-delete-all')), findsNothing);
      expect(find.byKey(const ValueKey('amenity-add')), findsOneWidget);
    },
  );

  testWidgets('no room for another amenity holds the add button', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _stubAmenityGallery(tester, _vendorAmenitiesFull);
    await _openVendorAmenities(tester);

    expect(find.text('No room for another amenity'), findsOneWidget);
    expect(
      tester
          .widget<FloatingActionButton>(
            find.byKey(const ValueKey('amenity-add')),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a gallery that will not load is read again on demand', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorAmenityRepository>().gallery(
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));
    await _openVendorAmenities(tester);

    expect(
      find.text('Something went wrong while loading places'),
      findsOneWidget,
    );

    await _stubAmenityGallery(tester, _vendorAmenities);
    await tester.tap(find.byKey(const ValueKey('amenities-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('amenity-row-1')), findsOneWidget);
  });

  testWidgets('the add form opens with nothing typed and no deleting', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorAmenityFormPage), findsOneWidget);
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('amenity-name-ar')))
          .controller
          .text,
      isEmpty,
    );
    expect(
      find.text('The amenity reaches customers once an admin approves it.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('amenity-delete')), findsNothing);
  });

  testWidgets('the add form will not send an amenity with no name', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, 'amenity-save');

    expect(find.text('Required'), findsOneWidget);
    verifyNever(
      () => getIt<VendorAmenityRepository>().add(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('adding writes both names and reads the limit back', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'amenity-name-ar', 'تكييف');
    await _scrollAndEnter(tester, 'amenity-name-en', 'Air Conditioning');
    await _scrollAndTap(tester, 'amenity-save');

    expect(find.text('Amenity saved'), findsOneWidget);
    expect(find.byType(VendorAmenityFormPage), findsNothing);
    verify(
      () => getIt<VendorAmenityRepository>().add(
        edit: const VendorAmenityEdit(
          nameAr: 'تكييف',
          nameEn: 'Air Conditioning',
        ),
        locale: 'en',
      ),
    ).called(1);
    // The write reply names one line; only the read says how full the set is.
    verify(
      () => getIt<VendorAmenityRepository>().gallery(locale: 'en'),
    ).called(2);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('writing the Arabic name fills the English one', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<TranslationService>().translate(
        text: 'واي فاي',
        from: 'ar',
        to: 'en',
      ),
    ).thenAnswer((_) async => 'Wi-Fi');

    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'amenity-name-ar', 'واي فاي');
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('amenity-name-en')))
          .controller
          .text,
      'Wi-Fi',
    );

    await _scrollAndTap(tester, 'amenity-save');

    final edit =
        verify(
              () => getIt<VendorAmenityRepository>().add(
                edit: captureAny(named: 'edit'),
                locale: any(named: 'locale'),
              ),
            ).captured.single
            as VendorAmenityEdit;
    expect(edit.nameAr, 'واي فاي');
    expect(edit.nameEn, 'Wi-Fi');
  });

  testWidgets('an English line the vendor wrote is never overwritten', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<TranslationService>().translate(
        text: any(named: 'text'),
        from: 'ar',
        to: 'en',
      ),
    ).thenAnswer((_) async => 'Automatic');

    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'amenity-name-ar', 'تكييف');
    await _scrollAndEnter(tester, 'amenity-name-en', 'Air Conditioning');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('amenity-name-en')))
          .controller
          .text,
      'Air Conditioning',
    );
    verifyNever(
      () => getIt<TranslationService>().translate(
        text: any(named: 'text'),
        from: 'ar',
        to: 'en',
      ),
    );
  });

  testWidgets('an amenity that already exists is answered in its own words', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorAmenityRepository>().add(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async =>
          const FailureResult(ServerFailure('This amenity already exists')),
    );
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-add')));
    await tester.pumpAndSettle();

    await _scrollAndEnter(tester, 'amenity-name-ar', 'واي فاي');
    await _scrollAndTap(tester, 'amenity-save');

    expect(find.text('This amenity already exists'), findsOneWidget);
    // A refused write reads nothing back, so the form keeps what was typed.
    expect(find.byType(VendorAmenityFormPage), findsOneWidget);
    verify(
      () => getIt<VendorAmenityRepository>().gallery(locale: 'en'),
    ).called(1);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the form edits the line the row named', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-row-1')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('amenity-name-ar')))
          .controller
          .text,
      'واي فاي',
    );
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('amenity-name-en')))
          .controller
          .text,
      'Wi-Fi',
    );
    expect(find.byKey(const ValueKey('amenity-delete')), findsOneWidget);

    await _scrollAndEnter(tester, 'amenity-name-en', 'Wireless');
    await _scrollAndTap(tester, 'amenity-save');

    verify(
      () => getIt<VendorAmenityRepository>().update(
        id: 1,
        edit: const VendorAmenityEdit(nameAr: 'واي فاي', nameEn: 'Wireless'),
        locale: 'en',
      ),
    ).called(1);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('deleting from the form asks first, then removes the line', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-row-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('amenity-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('amenity-delete-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorAmenityRepository>().remove(id: 1, locale: 'en'),
    ).called(1);
    expect(find.text('Amenity deleted'), findsOneWidget);
    expect(find.byType(VendorAmenityFormPage), findsNothing);
    verify(
      () => getIt<VendorAmenityRepository>().gallery(locale: 'en'),
    ).called(2);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('backing out of the question leaves the amenity alone', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);
    await tester.tap(find.byKey(const ValueKey('amenity-row-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('amenity-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () => getIt<VendorAmenityRepository>().remove(
        id: any(named: 'id'),
        locale: any(named: 'locale'),
      ),
    );
    expect(find.byType(VendorAmenityFormPage), findsOneWidget);
  });

  testWidgets('clearing the set counts what went away', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);

    await tester.tap(find.byKey(const ValueKey('amenities-delete-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('amenities-clear-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorAmenityRepository>().clear(locale: 'en'),
    ).called(1);
    expect(find.text('Removed 2 amenities'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('backing out of the clear question sends nothing', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorAmenities(tester);

    await tester.tap(find.byKey(const ValueKey('amenities-delete-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () =>
          getIt<VendorAmenityRepository>().clear(locale: any(named: 'locale')),
    );
    expect(find.byKey(const ValueKey('amenity-row-1')), findsOneWidget);
  });

  testWidgets('the vendor edits the week one day at a time', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);

    const week = VendorWorkingHours(
      isOpenNow: true,
      days: [
        VendorWorkingDay(
          id: 1,
          dayEn: 'Saturday',
          dayLabel: 'Saturday',
          openTime: '09:00:00',
          closeTime: '22:00:00',
        ),
        VendorWorkingDay(
          id: 7,
          dayEn: 'Friday',
          dayLabel: 'Friday',
          isClosed: true,
        ),
      ],
    );
    when(
      () => getIt<VendorWorkingHoursRepository>().load(
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success(week));
    when(
      () => getIt<VendorWorkingHoursRepository>().updateDay(
        id: any(named: 'id'),
        openTime: any(named: 'openTime'),
        closeTime: any(named: 'closeTime'),
        isClosed: any(named: 'isClosed'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => Success(week.days.first));
    when(
      () => getIt<VendorWorkingHoursRepository>().saveDays(
        days: any(named: 'days'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success(week));

    await _openVendorCard(tester, 'vendor-card-hours');

    expect(find.byType(VendorWorkingHoursPage), findsOneWidget);
    expect(find.text('Saturday'), findsOneWidget);
    expect(find.text('Friday'), findsOneWidget);
    expect(find.text('Open now'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);

    // Saving the week sends every day, a closed one without times.
    await tester.ensureVisible(find.byKey(const ValueKey('hours-save-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hours-save-all')));
    await tester.pumpAndSettle();

    final saved =
        verify(
              () => getIt<VendorWorkingHoursRepository>().saveDays(
                days: captureAny(named: 'days'),
                locale: 'en',
              ),
            ).captured.single
            as List<VendorWorkingDayEdit>;
    expect(saved.map((day) => day.dayEn), ['Saturday', 'Friday']);
    expect(saved.first.openTime, '09:00');
    expect(saved.first.closeTime, '22:00');
    expect(saved.last.isClosed, isTrue);

    // Opening the closed day writes that day alone, by its id.
    await tester.tap(find.byKey(const ValueKey('hours-day-7-toggle')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorWorkingHoursRepository>().updateDay(
        id: 7,
        openTime: '09:00',
        closeTime: '22:00',
        isClosed: false,
        locale: 'en',
      ),
    ).called(1);
  });

  testWidgets('the drawer hands a vendor the story form', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);

    expect(find.byType(VendorStoryFormPage), findsOneWidget);
    // The three types the endpoint takes, offered as chips.
    for (final label in const ['Photo', 'Video', 'Poll']) {
      expect(
        find.descendant(
          of: find.byType(VendorStoryFormPage),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.byKey(const ValueKey('story-pick-file')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(VendorStoryFormPage),
        matching: find.text('Publish story'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a photo story is refused until the picture is chosen', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-save');

    expect(find.text('Choose the photo this story shows'), findsOneWidget);
    verifyNever(
      () => getIt<VendorStoryRepository>().add(
        edit: any(named: 'edit'),
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a chosen photo posts the story and closes the form', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<StoryFilePicker>().pickImage(),
    ).thenAnswer((_) async => _pickedPng);
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-pick-file');
    // The picture is previewed before it is uploaded, so it has to decode.
    expect(
      find.descendant(
        of: find.byType(VendorStoryFormPage),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );

    await _scrollAndEnter(tester, 'story-caption-ar', 'قهوة');
    await _scrollAndTap(tester, 'story-save');

    verify(
      () => getIt<VendorStoryRepository>().add(
        edit: const VendorStoryEdit(
          type: VendorStoryType.image,
          captionAr: 'قهوة',
        ),
        file: _pickedPng,
        locale: 'en',
      ),
    ).called(1);
    expect(find.text('Story created, waiting for approval'), findsOneWidget);
    expect(find.byType(VendorStoryFormPage), findsNothing);
  });

  testWidgets('a clip is chosen through the video picker and named', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<StoryFilePicker>().pickVideo(),
    ).thenAnswer((_) async => _pickedClip);
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-type-video');
    await _scrollAndTap(tester, 'story-pick-file');
    expect(find.text('story.mp4'), findsOneWidget);

    await _scrollAndTap(tester, 'story-save');

    verify(
      () => getIt<VendorStoryRepository>().add(
        edit: const VendorStoryEdit(type: VendorStoryType.video),
        file: _pickedClip,
        locale: 'en',
      ),
    ).called(1);
    expect(find.byType(VendorStoryFormPage), findsNothing);
  });

  testWidgets('the file picked for one type is not sent with another', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<StoryFilePicker>().pickImage(),
    ).thenAnswer((_) async => _pickedPng);
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-pick-file');
    await _scrollAndTap(tester, 'story-type-video');

    // The picture was for a photo story, so the video type asks for its own.
    await _scrollAndTap(tester, 'story-save');
    expect(find.text('Choose the video this story shows'), findsOneWidget);
    verifyNever(
      () => getIt<VendorStoryRepository>().add(
        edit: any(named: 'edit'),
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('adding an event sends the fields it was given', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<VendorEventRepository>().create(
        edit: any(named: 'edit'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async => const Success<VendorEvent?>(null));

    await _openVendorCard(tester, 'vendor-card-events');
    await tester.tap(find.byKey(const ValueKey('events-add')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorEventFormPage), findsOneWidget);

    await _scrollAndEnter(tester, 'event-title-ar', 'حفلة موسيقية');
    await _scrollAndEnter(tester, 'event-price', '50000');
    await _scrollAndEnter(tester, 'event-feature-ar-0', 'موقف مجاني');
    await _scrollAndTap(tester, 'event-save');

    final edit =
        verify(
              () => getIt<VendorEventRepository>().create(
                edit: captureAny(named: 'edit'),
                locale: 'en',
              ),
            ).captured.single
            as VendorEventEdit;
    expect(edit.titleAr, 'حفلة موسيقية');
    expect(edit.price, 50000);
    expect(edit.isActive, isTrue);
    expect(edit.features.single.nameAr, 'موقف مجاني');
    expect(edit.endsAt.isAfter(edit.startsAt), isTrue);
    expect(find.text('Event created'), findsOneWidget);
    expect(find.byType(VendorEventFormPage), findsNothing);
  });

  testWidgets('the events page is a carousel with its actions', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);

    final event = VendorEvent(
      id: 3,
      title: 'Music Concert',
      startsAt: DateTime(2026, 12, 8, 18),
      endsAt: DateTime(2026, 12, 8, 22),
      price: 50000,
      status: 'approved',
      remainingBookingSlots: 50,
      features: const [
        VendorEventFeature(nameAr: 'موقف مجاني', nameEn: 'Free parking'),
      ],
    );
    when(
      () => getIt<VendorEventRepository>().list(
        status: any(named: 'status'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async =>
          Success(VendorEventPage(events: [event], hasMore: false, total: 1)),
    );

    await _openVendorCard(tester, 'vendor-card-events');

    expect(find.byKey(const ValueKey('event-card-3')), findsOneWidget);
    expect(find.text('Music Concert'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('event-card-3')),
        matching: find.text('Approved'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('event-edit-3')));
    await tester.pumpAndSettle();

    expect(find.byType(VendorEventFormPage), findsOneWidget);
    expect(
      tester
          .widget<AuthTextField>(find.byKey(const ValueKey('event-title-ar')))
          .controller
          .text,
      'Music Concert',
    );
  });

  testWidgets('deleting an event asks first and removes it', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    _stubEventList([_concertEvent()]);

    await _openVendorCard(tester, 'vendor-card-events');
    await tester.tap(find.byKey(const ValueKey('event-delete-3')));
    await tester.pumpAndSettle();

    expect(find.text('Delete this event?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('event-delete-confirm')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<VendorEventRepository>().delete(id: 3, locale: 'en'),
    ).called(1);
    expect(find.text('Event deleted'), findsOneWidget);
  });

  testWidgets('the bookings page lists who is coming', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    _stubEventList([_concertEvent()]);
    when(
      () => getIt<VendorEventRepository>().bookings(
        id: 3,
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => Success(
        VendorEventBookings(
          eventId: 3,
          eventTitle: 'Music Concert',
          bookings: [
            VendorEventBooking(
              id: 2,
              eventId: 3,
              guestName: 'ali',
              seats: 2,
              status: 'confirmed',
              createdAt: DateTime(2026, 12, 6, 19),
              guestEmail: 'a@example.com',
            ),
          ],
          hasMore: false,
          total: 1,
        ),
      ),
    );

    await _openVendorCard(tester, 'vendor-card-events');
    await tester.tap(find.byKey(const ValueKey('event-bookings-3')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('booking-2')), findsOneWidget);
    expect(find.text('ali'), findsOneWidget);
    expect(find.text('2 seats'), findsOneWidget);
  });

  testWidgets('home events are immediately below categories', (tester) async {
    await _pumpApp(tester);
    final scroll = tester.widget<CustomScrollView>(
      find.descendant(of: find.byType(HomePage), matching: find.byType(CustomScrollView)).first,
    );
    final slivers = scroll.slivers;
    bool wraps<T extends Widget>(Widget sliver) {
      if (sliver is! SliverToBoxAdapter) return false;
      final child = sliver.child;
      return child is FadeSlideIn && child.child is T;
    }
    final categoryIndex = slivers.indexWhere(wraps<CategoryRail>);
    final eventIndex = slivers.indexWhere(wraps<WeekEventsCarousel>);
    expect(categoryIndex, greaterThanOrEqualTo(0));
    expect(eventIndex, categoryIndex + 1);
  });

  testWidgets('the home carousel books an event', (tester) async {
    _stubbedHomeEvents = [
      WeekEvent(
        id: 3,
        title: 'Music Concert',
        startsAt: DateTime(2026, 12, 8, 18),
        endsAt: DateTime(2026, 12, 8, 22),
        price: 50000,
        remainingBookingSlots: 5,
        acceptsBookings: true,
        service: const WeekEventService(id: 1, name: 'العمران'),
      ),
    ];
    await _pumpApp(tester, token: 't-900', account: _imran);

    final book = find.byKey(const ValueKey('week-event-book-3'));
    for (var step = 0; step < 8 && book.evaluate().isEmpty; step++) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('week-event-3')), findsOneWidget);
    expect(find.text('Music Concert'), findsOneWidget);

    when(
      () => getIt<EventRepository>().book(
        eventId: 3,
        seats: 2,
        notes: any(named: 'notes'),
        locale: 'en',
      ),
    ).thenAnswer(
      (_) async => Success(
        UserEventBooking(
          id: 1,
          eventId: 3,
          eventTitle: 'Music Concert',
          seats: 2,
          status: 'confirmed',
          createdAt: DateTime(2026, 12, 6),
        ),
      ),
    );

    await tester.tap(book);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('event-seats-more')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('event-confirm-booking')));
    await tester.pumpAndSettle();

    verify(
      () => getIt<EventRepository>().book(
        eventId: 3,
        seats: 2,
        notes: null,
        locale: 'en',
      ),
    ).called(1);
    expect(find.text('Your booking is confirmed'), findsOneWidget);
  });

  testWidgets('the home event pager swipes between cards', (tester) async {
    WeekEvent event(int id, String title) => WeekEvent(
      id: id,
      title: title,
      startsAt: DateTime(2026, 12, 8, 18),
      endsAt: DateTime(2026, 12, 8, 22),
      remainingBookingSlots: 5,
      acceptsBookings: true,
    );
    _stubbedHomeEvents = [event(3, 'Music Concert'), event(4, 'Theatre')];
    await _pumpApp(tester, token: 't-900', account: _imran);

    final pager = find.byKey(const ValueKey('week-events-pager'));
    for (var step = 0; step < 8 && pager.evaluate().isEmpty; step++) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('1 / 2'), findsOneWidget);

    await tester.drag(pager, const Offset(-350, 0));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Theatre'), findsOneWidget);
  });

  testWidgets('booking an event asks a guest to sign in', (tester) async {
    _stubbedHomeEvents = [
      WeekEvent(
        id: 3,
        title: 'Music Concert',
        startsAt: DateTime(2026, 12, 8, 18),
        endsAt: DateTime(2026, 12, 8, 22),
        remainingBookingSlots: 5,
        acceptsBookings: true,
      ),
    ];
    await _pumpApp(tester);

    final book = find.byKey(const ValueKey('week-event-book-3'));
    for (var step = 0; step < 8 && book.evaluate().isEmpty; step++) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(book);
    await tester.pumpAndSettle();

    expect(
      find.text('Event bookings need an account. Sign in and try again.'),
      findsOneWidget,
    );
    verifyNever(
      () => getIt<EventRepository>().book(
        eventId: any(named: 'eventId'),
        seats: any(named: 'seats'),
        notes: any(named: 'notes'),
        locale: any(named: 'locale'),
      ),
    );
  });

  testWidgets('the drawer opens my event bookings', (tester) async {
    await _pumpApp(tester, token: 't-900', account: _imran);
    when(
      () => getIt<EventRepository>().myBookings(
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async => Success(
        UserEventBookingPage(
          bookings: [
            UserEventBooking(
              id: 1,
              eventId: 3,
              eventTitle: 'Music Concert',
              seats: 2,
              status: 'confirmed',
              createdAt: DateTime(2026, 12, 6),
              eventStartsAt: DateTime(2026, 12, 8, 18),
              serviceName: 'العمران',
            ),
          ],
          hasMore: false,
          total: 1,
        ),
      ),
    );

    await tester.tap(find.byIcon(AppIcons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, 'drawer-event-bookings');

    expect(find.byKey(const ValueKey('my-booking-1')), findsOneWidget);
    expect(find.text('Music Concert'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('a poll sends its question and the options that were written', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-type-poll');
    // The story is the question, so no file is wanted.
    expect(find.byKey(const ValueKey('story-pick-file')), findsNothing);

    await _scrollAndEnter(tester, 'story-question-ar', 'أي نوع تفضل؟');
    await _scrollAndEnter(tester, 'story-option-ar-0', 'ساخن');
    await _scrollAndEnter(tester, 'story-option-ar-1', 'بارد');
    await _scrollAndTap(tester, 'story-option-add');
    expect(find.byKey(const ValueKey('story-option-ar-2')), findsOneWidget);

    // The third row was left blank, so it is not offered as a choice.
    await _scrollAndTap(tester, 'story-save');

    verify(
      () => getIt<VendorStoryRepository>().add(
        edit: const VendorStoryEdit(
          type: VendorStoryType.poll,
          poll: VendorStoryPollEdit(
            questionAr: 'أي نوع تفضل؟',
            options: [
              VendorStoryOptionEdit(optionAr: 'ساخن'),
              VendorStoryOptionEdit(optionAr: 'بارد'),
            ],
          ),
        ),
        file: null,
        locale: 'en',
      ),
    ).called(1);
    expect(find.byType(VendorStoryFormPage), findsNothing);
  });

  testWidgets('a row taken back leaves the choices that remain', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);
    await _scrollAndTap(tester, 'story-type-poll');
    await _scrollAndTap(tester, 'story-option-add');
    expect(find.byKey(const ValueKey('story-option-ar-2')), findsOneWidget);

    await _scrollAndTap(tester, 'story-option-remove-2');

    expect(find.byKey(const ValueKey('story-option-ar-2')), findsNothing);
    // Two rows is the fewest the endpoint takes, so they cannot go below it.
    expect(find.byKey(const ValueKey('story-option-remove-0')), findsNothing);
  });

  testWidgets('a poll with one written option says it needs two', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);
    await _scrollAndTap(tester, 'story-type-poll');

    await _scrollAndEnter(tester, 'story-question-ar', 'أي نوع تفضل؟');
    await _scrollAndEnter(tester, 'story-option-ar-0', 'ساخن');
    await _scrollAndTap(tester, 'story-save');

    expect(find.text('A poll needs at least two options'), findsOneWidget);
    verifyNever(
      () => getIt<VendorStoryRepository>().add(
        edit: any(named: 'edit'),
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a question left blank is caught before the call', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    await _openVendorStory(tester);
    await _scrollAndTap(tester, 'story-type-poll');

    await _scrollAndEnter(tester, 'story-option-ar-0', 'ساخن');
    await _scrollAndEnter(tester, 'story-option-ar-1', 'بارد');
    await _scrollAndTap(tester, 'story-save');

    expect(
      find.descendant(
        of: find.byType(VendorStoryFormPage),
        matching: find.text('Required'),
      ),
      findsOneWidget,
    );
    verifyNever(
      () => getIt<VendorStoryRepository>().add(
        edit: any(named: 'edit'),
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a refused post shows the sentence the backend used', (
    tester,
  ) async {
    await _pumpApp(tester, token: 't-900', account: _vendorImran);
    when(
      () => getIt<StoryFilePicker>().pickImage(),
    ).thenAnswer((_) async => _pickedPng);
    when(
      () => getIt<VendorStoryRepository>().add(
        edit: any(named: 'edit'),
        file: any(named: 'file'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer(
      (_) async =>
          const FailureResult(ServerFailure('The image field is required.')),
    );
    await _openVendorStory(tester);

    await _scrollAndTap(tester, 'story-pick-file');
    await _scrollAndTap(tester, 'story-save');

    expect(find.text('The image field is required.'), findsOneWidget);
    // The form keeps what was written so the vendor can fix it.
    expect(find.byType(VendorStoryFormPage), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
