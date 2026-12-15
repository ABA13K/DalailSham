import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/network/auth_interceptor.dart';
import '../core/maps/place_search_service.dart';
import '../core/settings/data/shared_preferences_locale_repository.dart';
import '../core/settings/data/shared_preferences_theme_repository.dart';
import '../core/settings/data/shared_preferences_token_repository.dart';
import '../core/settings/domain/locale_repository.dart';
import '../core/settings/domain/theme_repository.dart';
import '../core/settings/domain/token_repository.dart';
import '../core/translation/translation_service.dart';
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/data/services/otp_sms_sender.dart';
import '../features/auth/data/shared_preferences_account_repository.dart';
import '../features/auth/domain/repositories/account_repository.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/banners/data/datasources/banner_remote_datasource.dart';
import '../features/banners/data/repositories/banner_repository_impl.dart';
import '../features/banners/domain/repositories/banner_repository.dart';
import '../features/banners/domain/usecases/get_banners.dart';
import '../features/chat/data/local_chat_repository.dart';
import '../features/chat/domain/repositories/chat_repository.dart';
import '../features/conversations/data/datasources/conversations_remote_datasource.dart';
import '../features/conversations/data/repositories/conversations_repository_impl.dart';
import '../features/conversations/domain/repositories/conversations_repository.dart';
import '../features/conversations/domain/usecases/get_conversation_messages.dart';
import '../features/events/data/datasources/event_remote_datasource.dart';
import '../features/events/data/repositories/event_repository_impl.dart';
import '../features/events/domain/repositories/event_repository.dart';
import '../features/conversations/domain/usecases/get_conversations.dart';
import '../features/conversations/domain/usecases/send_conversation_message.dart';
import '../features/conversations/domain/usecases/start_conversation.dart';
import '../features/conversations/domain/usecases/delete_conversation.dart';
import '../features/service_chat/data/datasources/service_chat_remote_datasource.dart';
import '../features/service_chat/data/datasources/vendor_service_chat_remote_datasource.dart';
import '../features/service_chat/data/repositories/service_chat_repository_impl.dart';
import '../features/service_chat/data/repositories/vendor_service_chat_repository_impl.dart';
import '../features/service_chat/domain/repositories/service_chat_repository.dart';
import '../features/service_chat/domain/repositories/vendor_service_chat_repository.dart';
import '../features/service_chat/domain/usecases/get_service_chat_conversations.dart';
import '../features/service_chat/domain/usecases/get_service_chat_messages.dart';
import '../features/service_chat/domain/usecases/send_service_chat_message.dart';
import '../features/service_chat/domain/usecases/start_service_chat.dart';
import '../features/service_chat/domain/usecases/get_vendor_service_chat_conversations.dart';
import '../features/service_chat/domain/usecases/get_vendor_service_chat_messages.dart';
import '../features/service_chat/domain/usecases/send_vendor_service_chat_message.dart';
import '../features/categories/data/datasources/category_remote_datasource.dart';
import '../features/categories/data/repositories/category_repository_impl.dart';
import '../features/categories/domain/repositories/category_repository.dart';
import '../features/categories/domain/usecases/get_category_page.dart';
import '../features/categories/domain/usecases/get_random_categories.dart';
import '../features/favorites/data/datasources/favorites_remote_datasource.dart';
import '../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../features/favorites/domain/repositories/favorites_repository.dart';
import '../features/location/data/geolocator_location_repository.dart';
import '../features/location/domain/repositories/location_repository.dart';
import '../features/location/domain/usecases/get_current_location.dart';
import '../features/location/domain/usecases/has_location_access.dart';
import '../features/notifications/data/datasources/notifications_remote_datasource.dart';
import '../features/notifications/data/datasources/push_inbox.dart';
import '../features/notifications/data/datasources/push_token_source.dart';
import '../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../features/notifications/domain/repositories/notifications_repository.dart';
import '../features/notifications/domain/usecases/get_notifications.dart';
import '../features/notifications/domain/usecases/mark_all_notifications_read.dart';
import '../features/notifications/domain/usecases/mark_notification_read.dart';
import '../features/notifications/domain/usecases/register_push_device.dart';
import '../features/notifications/domain/usecases/unregister_push_device.dart';
import '../features/onboarding/data/shared_preferences_onboarding_repository.dart';
import '../features/onboarding/domain/onboarding_repository.dart';
import '../features/places/data/datasources/places_remote_datasource.dart';
import '../features/places/data/repositories/places_repository_impl.dart';
import '../features/places/data/shared_preferences_stories_seen_repository.dart';
import '../features/places/domain/repositories/places_repository.dart';
import '../features/places/domain/repositories/stories_seen_repository.dart';
import '../features/places/domain/usecases/get_nearby_places.dart';
import '../features/profile/data/datasources/profile_remote_datasource.dart';
import '../features/profile/data/gallery_avatar_picker.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/domain/repositories/avatar_picker.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import '../features/regions/data/datasources/region_remote_datasource.dart';
import '../features/regions/data/repositories/region_repository_impl.dart';
import '../features/regions/domain/repositories/region_repository.dart';
import '../features/regions/domain/usecases/get_random_regions.dart';
import '../features/regions/domain/usecases/get_region_page.dart';
import '../features/services/data/datasources/service_remote_datasource.dart';
import '../features/services/data/repositories/service_repository_impl.dart';
import '../features/services/domain/repositories/service_repository.dart';
import '../features/services/domain/usecases/get_nearby_services.dart';
import '../features/services/domain/usecases/get_service_page.dart';
import '../features/services/domain/usecases/search_services.dart';
import '../features/service_profile/data/datasources/service_profile_remote_datasource.dart';
import '../features/service_profile/data/repositories/service_profile_repository_impl.dart';
import '../features/service_profile/domain/repositories/service_profile_repository.dart';
import '../features/service_profile/domain/usecases/create_service_review.dart';
import '../features/service_profile/domain/usecases/delete_service_review.dart';
import '../features/service_profile/domain/usecases/get_service_detail.dart';
import '../features/service_profile/domain/usecases/get_service_images.dart';
import '../features/service_profile/domain/usecases/get_my_reviews.dart';
import '../features/service_profile/domain/usecases/get_service_product_categories.dart';
import '../features/service_profile/domain/usecases/get_service_products.dart';
import '../features/service_profile/domain/usecases/get_service_reviews.dart';
import '../features/service_profile/domain/usecases/update_service_review.dart';
import '../features/stories/data/datasources/story_remote_datasource.dart';
import '../features/stories/data/repositories/story_repository_impl.dart';
import '../features/stories/domain/repositories/story_repository.dart';
import '../features/stories/domain/usecases/get_service_story_feed.dart';
import '../features/stories/domain/usecases/get_story_feed.dart';
import '../features/stories/domain/usecases/record_story_view.dart';
import '../features/stories/domain/usecases/vote_story_poll.dart';
import '../features/tutorial/data/shared_preferences_tutorial_repository.dart';
import '../features/tutorial/domain/tutorial_repository.dart';
import '../features/vendor/data/datasources/vendor_amenity_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_working_hours_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_event_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_contact_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_image_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_picker_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_product_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_remote_datasource.dart';
import '../features/vendor/data/datasources/vendor_story_remote_datasource.dart';
import '../features/vendor/data/gallery_story_file_picker.dart';
import '../features/vendor/data/repositories/vendor_amenity_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_working_hours_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_event_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_contact_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_image_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_picker_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_product_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_repository_impl.dart';
import '../features/vendor/data/repositories/vendor_story_repository_impl.dart';
import '../features/vendor/domain/repositories/vendor_amenity_repository.dart';
import '../features/vendor/domain/repositories/vendor_working_hours_repository.dart';
import '../features/vendor/domain/repositories/vendor_event_repository.dart';
import '../features/vendor/domain/repositories/vendor_contact_repository.dart';
import '../features/vendor/domain/repositories/vendor_image_repository.dart';
import '../features/vendor/domain/repositories/vendor_picker_repository.dart';
import '../features/vendor/domain/repositories/vendor_product_repository.dart';
import '../features/vendor/domain/repositories/story_file_picker.dart';
import '../features/vendor/domain/repositories/vendor_repository.dart';
import '../features/vendor/domain/repositories/vendor_story_repository.dart';

final getIt = GetIt.instance;

/// Registers all dependencies. Must run before `runApp`.
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Core
  getIt.registerLazySingleton<SharedPreferences>(() => prefs);
  getIt.registerLazySingleton<LocaleRepository>(
    () => SharedPreferencesLocaleRepository(getIt()),
  );
  getIt.registerLazySingleton<ThemeRepository>(
    () => SharedPreferencesThemeRepository(getIt()),
  );
  getIt.registerLazySingleton<TokenRepository>(
    () => SharedPreferencesTokenRepository(getIt()),
  );
  getIt.registerLazySingleton<CacheInterceptor>(
    () => CacheInterceptor(ttl: const Duration(seconds: 60)),
  );
  getIt.registerLazySingleton<Dio>(() {
    final dio = createDio();
    dio.interceptors.add(AuthInterceptor(getIt()));
    // Retry runs before cache on request (no-op) and after cache on error
    // (reverse order), so cache can clean up in-flight state before retry.
    dio.interceptors.add(RetryInterceptor(dio));
    dio.interceptors.add(getIt<CacheInterceptor>());
    return dio;
  });
  getIt.registerLazySingleton<OnboardingRepository>(
    () => SharedPreferencesOnboardingRepository(getIt()),
  );
  getIt.registerLazySingleton<TutorialRepository>(
    () => SharedPreferencesTutorialRepository(getIt()),
  );
  getIt.registerLazySingleton<TranslationService>(
    () => MyMemoryTranslationService(),
  );
  getIt.registerLazySingleton<PlaceSearchService>(
    () => NominatimPlaceSearchService(),
  );

  // Location feature
  getIt.registerLazySingleton<LocationRepository>(
    () => const GeolocatorLocationRepository(),
  );
  getIt.registerLazySingleton(() => GetCurrentLocation(getIt()));
  getIt.registerLazySingleton(() => HasLocationAccess(getIt()));

  // Categories feature
  getIt.registerLazySingleton<CategoryRemoteDataSource>(
    () => DalilCategoryRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetRandomCategories(getIt()));
  getIt.registerLazySingleton(() => GetCategoryPage(getIt()));

  // Regions feature
  getIt.registerLazySingleton<RegionRemoteDataSource>(
    () => DalilRegionRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<RegionRepository>(
    () => RegionRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetRandomRegions(getIt()));
  getIt.registerLazySingleton(() => GetRegionPage(getIt()));

  // Services feature (category and region listings)
  getIt.registerLazySingleton<ServiceRemoteDataSource>(
    () => DalilServiceRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<ServiceRepository>(
    () => ServiceRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetServicePage(getIt()));
  getIt.registerLazySingleton(() => SearchServices(getIt()));
  getIt.registerLazySingleton(() => GetNearbyServices(getIt()));

  // Service profile (one service's details, pictures, menu and opinions)
  getIt.registerLazySingleton<ServiceProfileRemoteDataSource>(
    () => DalilServiceProfileRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<ServiceProfileRepository>(
    () => ServiceProfileRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetServiceDetail(getIt()));
  getIt.registerLazySingleton(() => GetServiceImages(getIt()));
  getIt.registerLazySingleton(() => GetServiceProducts(getIt()));
  getIt.registerLazySingleton(() => GetServiceProductCategories(getIt()));
  getIt.registerLazySingleton(() => GetServiceReviews(getIt()));
  getIt.registerLazySingleton(() => GetMyReviews(getIt()));
  getIt.registerLazySingleton(() => CreateServiceReview(getIt()));
  getIt.registerLazySingleton(() => UpdateServiceReview(getIt()));
  getIt.registerLazySingleton(() => DeleteServiceReview(getIt()));

  // Favorites feature (bearer-token heart toggles)
  getIt.registerLazySingleton<FavoritesRemoteDataSource>(
    () => DalilFavoritesRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(getIt()),
  );

  // Notifications feature (FCM device registration, list and read receipts)
  getIt.registerLazySingleton<PushTokenSource>(
    () => FirebasePushTokenSource(getIt()),
  );
  getIt.registerLazySingleton<PushInbox>(
    () => FcmPushInbox(FlutterLocalNotificationsPlugin()),
  );
  getIt.registerLazySingleton<NotificationsRemoteDataSource>(
    () => DalilNotificationsRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => RegisterPushDevice(getIt()));
  getIt.registerLazySingleton(() => UnregisterPushDevice(getIt()));
  getIt.registerLazySingleton(() => GetNotifications(getIt()));
  getIt.registerLazySingleton(() => MarkNotificationRead(getIt()));
  getIt.registerLazySingleton(() => MarkAllNotificationsRead(getIt()));

  // Auth feature (login and register, plus the session they store)
  getIt.registerLazySingleton<AccountRepository>(
    () => SharedPreferencesAccountRepository(getIt()),
  );
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => DalilAuthRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<OtpSmsSender>(
    () => OtpSmsSender(Dio()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt(), getIt(), getIt(), getIt()),
  );

  // Profile feature (the signed-in account's own record)
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => DalilProfileRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<AvatarPicker>(() => GalleryAvatarPicker());
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(getIt(), getIt()),
  );

  // Vendor feature (the signed-in vendor's own service)
  getIt.registerLazySingleton<VendorRemoteDataSource>(
    () => DalilVendorRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorRepository>(
    () => VendorRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorPickerRemoteDataSource>(
    () => DalilVendorPickerRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorPickerRepository>(
    () => VendorPickerRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorContactRemoteDataSource>(
    () => DalilVendorContactRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorContactRepository>(
    () => VendorContactRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorImageRemoteDataSource>(
    () => DalilVendorImageRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorImageRepository>(
    () => VendorImageRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorProductRemoteDataSource>(
    () => DalilVendorProductRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorProductRepository>(
    () => VendorProductRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorAmenityRemoteDataSource>(
    () => DalilVendorAmenityRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorAmenityRepository>(
    () => VendorAmenityRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorWorkingHoursRemoteDataSource>(
    () => DalilVendorWorkingHoursRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorWorkingHoursRepository>(
    () => VendorWorkingHoursRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorEventRemoteDataSource>(
    () => DalilVendorEventRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorEventRepository>(
    () => VendorEventRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<EventRemoteDataSource>(
    () => DalilEventRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<EventRepository>(
    () => EventRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<VendorStoryRemoteDataSource>(
    () => DalilVendorStoryRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorStoryRepository>(
    () => VendorStoryRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<StoryFilePicker>(() => GalleryStoryFilePicker());

  // The stories every reader sees, listed to the home feed without a token.
  getIt.registerLazySingleton<StoryRemoteDataSource>(
    () => DalilStoryRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<StoryRepository>(
    () => StoryRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetStoryFeed(getIt()));
  // Everything one service posted, which is the archive behind its story.
  getIt.registerLazySingleton(() => GetServiceStoryFeed(getIt()));
  // What a signed-in reader does with a story: the view it watched and the
  // answer it gave to a poll. Both ride the bearer token.
  getIt.registerLazySingleton(() => RecordStoryView(getIt()));
  getIt.registerLazySingleton(() => VoteStoryPoll(getIt()));

  // Chat feature (empty local rooms until the backend ships chat endpoints)
  getIt.registerLazySingleton<ChatRepository>(() => LocalChatRepository());

  // Conversations feature (the AI chat assistant over /chat/conversations)
  getIt.registerLazySingleton<ConversationsRemoteDataSource>(
    () => DalilConversationsRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<ConversationsRepository>(
    () => ConversationsRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => StartConversation(getIt()));
  getIt.registerLazySingleton(() => GetConversations(getIt()));
  getIt.registerLazySingleton(() => GetConversationMessages(getIt()));
  getIt.registerLazySingleton(() => SendConversationMessage(getIt()));
  getIt.registerLazySingleton(() => DeleteConversation(getIt()));

  // Service chat feature (the signed-in reader's chats with vendors)
  getIt.registerLazySingleton<ServiceChatRemoteDataSource>(
    () => DalilServiceChatRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<ServiceChatRepository>(
    () => ServiceChatRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => StartServiceChat(getIt()));
  getIt.registerLazySingleton(() => GetServiceChatConversations(getIt()));
  getIt.registerLazySingleton(() => GetServiceChatMessages(getIt()));
  getIt.registerLazySingleton(() => SendServiceChatMessage(getIt()));

  // Vendor service chat (the signed-in vendor's side of the same rooms)
  getIt.registerLazySingleton<VendorServiceChatRemoteDataSource>(
    () => DalilVendorServiceChatRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<VendorServiceChatRepository>(
    () => VendorServiceChatRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetVendorServiceChatConversations(getIt()));
  getIt.registerLazySingleton(() => GetVendorServiceChatMessages(getIt()));
  getIt.registerLazySingleton(() => SendVendorServiceChatMessage(getIt()));

  // Banners feature
  getIt.registerLazySingleton<BannerRemoteDataSource>(
    () => DalilBannerRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<BannerRepository>(
    () => BannerRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => GetBanners(getIt()));

  // Places feature
  getIt.registerLazySingleton<PlacesRemoteDataSource>(
    () => OverpassPlacesRemoteDataSource(getIt()),
  );
  getIt.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<StoriesSeenRepository>(
    () => SharedPreferencesStoriesSeenRepository(getIt()),
  );
  getIt.registerLazySingleton(() => GetNearbyPlaces(getIt()));
}

Future<void> resetDependencies() => getIt.reset();
