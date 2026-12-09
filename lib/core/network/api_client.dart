import 'package:dio/dio.dart';

/// Central point for API configuration.
class ApiConstants {
  ApiConstants._();

  static const String overpassBaseUrl = 'https://overpass-api.de';
  static const String overpassPath = '/api/interpreter';

  static const String dalilBaseUrl = 'https://dalildimashq.com/api/v1';
  static const String randomCategoriesPath = '$dalilBaseUrl/categories/random';
  static const String categoriesPath = '$dalilBaseUrl/categories';

  static const String randomRegionsPath = '$dalilBaseUrl/regions/random';
  static const String regionsPath = '$dalilBaseUrl/regions';
  static const String bannersPath = '$dalilBaseUrl/banners';
  static const String favoritesServicesPath =
      '$dalilBaseUrl/favorites/services';
  static const String topRatedServicesPath = '$dalilBaseUrl/services/top-ten';
  static const String userTopRatedServicesPath =
      '$dalilBaseUrl/user/services/top-ten';

  // The services nearest to the location the app sends. Without one the same
  // path answers with ten picked at random, so both halves need a variant.
  static const String nearbyServicesPath = '$dalilBaseUrl/services/nearby';
  static const String userNearbyServicesPath =
      '$dalilBaseUrl/user/services/nearby';

  // Searching the published services. The signed-in variant is the only one
  // that can say which of the results the user already favorited.
  static const String servicesSearchPath = '$dalilBaseUrl/services/search';
  static const String userServicesSearchPath =
      '$dalilBaseUrl/user/services/search';

  // One service's own profile: the public reading and the bearer-token one
  // that can also say whether the reader favorited it.
  static String serviceDetailPath(String slug) =>
      '$dalilBaseUrl/services/${Uri.encodeComponent(slug)}';
  static String userServiceDetailPath(String slug) =>
      '$dalilBaseUrl/user/services/${Uri.encodeComponent(slug)}';

  // The pictures, the menu and the opinions under that service. The menu
  // answers whole or narrowed to one of its own categories.
  static String serviceImagesPath(String slug) =>
      '${serviceDetailPath(slug)}/images';
  static String serviceProductsPath(String slug) =>
      '${serviceDetailPath(slug)}/products';
  static String serviceProductCategoriesPath(String slug) =>
      '${serviceDetailPath(slug)}/categories';
  static String serviceCategoryProductsPath(String slug, String categorySlug) =>
      '${serviceProductCategoriesPath(slug)}/${Uri.encodeComponent(categorySlug)}/products';

  // The signed-in reviews live under the same `/user/services` prefix as the
  // signed-in details; only the public reading is under `/services`.
  static String serviceReviewsPath(String slug) =>
      '${serviceDetailPath(slug)}/reviews';
  static String userServiceReviewsPath(String slug) =>
      '$dalilBaseUrl/user/services/${Uri.encodeComponent(slug)}/reviews';

  // The places around one service, nearest first. The user's location travels
  // only when the app has one to send.
  static String serviceNearbyPath(String slug) =>
      '${serviceDetailPath(slug)}/nearby';
  static String userServiceNearbyPath(String slug) =>
      '${userServiceDetailPath(slug)}/nearby';

  // Everything the signed-in reader reviewed, newest first.
  static const String myReviewsPath = '$dalilBaseUrl/user/my-reviews';

  // One review, addressed by its own id so its author can rewrite or remove it.
  static String userReviewPath(int id) => '$dalilBaseUrl/user/reviews/$id';

  // The AI chat assistant: the conversations list and the messages inside one.
  static const String chatConversationsPath =
      '$dalilBaseUrl/chat/conversations';
  static String chatConversationMessagesPath(int id) =>
      '$chatConversationsPath/$id/messages';

  // The signed-in reader's chats with services (vendors), addressed by the
  // conversation the "start" call opens.
  static const String serviceChatStartPath =
      '$dalilBaseUrl/user/service-chat/start';
  static const String serviceChatConversationsPath =
      '$dalilBaseUrl/user/service-chat/conversations';
  static String serviceChatConversationMessagesPath(int id) =>
      '$serviceChatConversationsPath/$id/messages';
  static String serviceChatConversationSendPath(int id) =>
      '$serviceChatConversationsPath/$id/send';

  // The signed-in vendor's side of the same rooms: no "start" call — the reader
  // opens them — and the vendor's own lines are tagged "vendor".
  static const String vendorServiceChatConversationsPath =
      '$dalilBaseUrl/vendor/service-chat/conversations';
  static String vendorServiceChatConversationMessagesPath(int id) =>
      '$vendorServiceChatConversationsPath/$id/messages';
  static String vendorServiceChatConversationSendPath(int id) =>
      '$vendorServiceChatConversationsPath/$id/send';

  // Push deliveries are addressed by the device's FCM token when nobody is
  // signed in; the bearer token addresses them under /user instead.
  static const String notificationsPath = '$dalilBaseUrl/notifications';
  static const String notificationRegisterDevicePath =
      '$notificationsPath/register-device';
  static const String notificationUnregisterDevicePath =
      '$notificationsPath/unregister-device';
  static String notificationReadPath(int recipientId) =>
      '$notificationsPath/$recipientId/read';
  static const String notificationReadAllPath = '$notificationsPath/read-all';

  // The same deliveries for a signed-in reader, read with the bearer token.
  static const String userNotificationsPath =
      '$dalilBaseUrl/user/notifications';
  static const String userNotificationUnregisterDevicePath =
      '$userNotificationsPath/unregister-device';
  static String userNotificationReadPath(int recipientId) =>
      '$userNotificationsPath/$recipientId/read';
  static const String userNotificationReadAllPath =
      '$userNotificationsPath/read-all';

  static const String authRegisterPath = '$dalilBaseUrl/auth/register';
  static const String authLoginPath = '$dalilBaseUrl/auth/login';

  static const String profilePath = '$dalilBaseUrl/user/profile';
  static const String profileAvatarPath = '$profilePath/avatar';
  static const String profilePasswordPath = '$profilePath/change-password';
  static const String profileAccountPath = '$profilePath/account';

  static const String vendorServicePath = '$dalilBaseUrl/vendor/service';
  static const String vendorMainImagePath = '$vendorServicePath/main-image';
  static const String vendorAccountPasswordPath =
      '$vendorServicePath/account/change-password';

  // The two pick lists the join form searches, and the application itself.
  static const String vendorRegionsPath = '$dalilBaseUrl/vendor/regions';
  static const String vendorCategoriesPath = '$dalilBaseUrl/vendor/categories';
  static const String vendorJoinRequestPath =
      '$dalilBaseUrl/vendor/join-request';

  // The vendor's own contact lines: the types on offer and the six calls that
  // read and write them.
  static const String vendorContactsPath = '$dalilBaseUrl/vendor/contacts';
  static const String vendorContactTypesPath = '$vendorContactsPath/types';
  static String vendorContactPath(int id) => '$vendorContactsPath/$id';
  static String vendorContactPrimaryPath(int id) =>
      '${vendorContactPath(id)}/set-primary';

  // The pictures under the vendor's service: one list, one upload, and two
  // deletions — a single picture or the whole set.
  static const String vendorImagesPath = '$dalilBaseUrl/vendor/images';
  static String vendorImagePath(int id) => '$vendorImagesPath/$id';

  // What the vendor sells: the categories products are filed under, and the
  // products themselves — listed, written and deleted by id.
  static const String vendorProductsPath = '$dalilBaseUrl/vendor/products';
  static const String vendorProductCategoriesPath =
      '$dalilBaseUrl/vendor/product-categories';
  static String vendorProductPath(int id) => '$vendorProductsPath/$id';

  // What the vendor offers besides its goods: the list carries the limit, and
  // one amenity is rewritten, removed by id or cleared all at once.
  static const String vendorAmenitiesPath = '$dalilBaseUrl/vendor/amenities';
  static String vendorAmenityPath(int id) => '$vendorAmenitiesPath/$id';

  static const String vendorWorkingHoursPath =
      '$dalilBaseUrl/vendor/working-hours';

  static const String vendorWorkingHoursApplyAllPath =
      '$vendorWorkingHoursPath/apply-all';
  static String vendorWorkingDayPath(int id) => '$vendorWorkingHoursPath/$id';

  static const String vendorWeekEventsPath =
      '$dalilBaseUrl/vendor/damascus-week-events';
  static String vendorWeekEventPath(int id) => '$vendorWeekEventsPath/$id';
  static String vendorWeekEventBookingsPath(int id) =>
      '${vendorWeekEventPath(id)}/bookings';

  static const String weekEventsPath = '$dalilBaseUrl/damascus-week-events';
  static String userWeekEventBookPath(int id) =>
      '$dalilBaseUrl/user/damascus-week-events/$id/book';
  static const String userWeekEventBookingsPath =
      '$dalilBaseUrl/user/damascus-week-event-bookings';

  // What the vendor posts as a story: one call, and the `type` it is sent
  // decides whether a picture, a clip or a poll rides with it.
  static const String vendorStoriesPath = '$dalilBaseUrl/vendor/stories';

  // What the readers see: the same stories, listed to anyone who asks, page by
  // page. No sign-in rides on this one.
  static const String storiesPath = '$dalilBaseUrl/stories';

  // Everything one service posted, newest first — the archive behind its story.
  static String storiesServicePath(int id) => '$storiesPath/service/$id';

  // What a signed-in reader does with one of those stories: say they watched
  // it, and answer its poll. Both are addressed by the story's own id.
  static const String userStoriesPath = '$dalilBaseUrl/user/stories';
  static String storyViewPath(int id) => '$userStoriesPath/$id/view';
  static String storyPollVotePath(int id) => '$userStoriesPath/$id/poll/vote';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String userAgent = 'DaliAlsham/1.0';
}

/// Creates the shared [Dio] instance used by all remote data sources.
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.overpassBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'User-Agent': ApiConstants.userAgent},
      responseType: ResponseType.json,
    ),
  );
  return dio;
}

/// Keeps the slow-changing listings in memory for a short window, so moving
/// between the tabs does not re-ask the backend for data it just returned.
/// Mutations clear the whole cache, and the fast-moving endpoints (chat,
/// reviews, notifications) are never cached.
class CacheInterceptor extends Interceptor {
  CacheInterceptor({
    this.ttl = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration ttl;
  final DateTime Function() _clock;
  final Map<String, _CacheEntry> _entries = {};

  static const _cacheableSegments = <String>[
    '/categories',
    '/regions',
    '/banners',
    '/services/top-ten',
    '/user/services/top-ten',
    '/services/nearby',
    '/user/services/nearby',
  ];

  bool _cacheable(RequestOptions options) {
    if (options.method != 'GET') return false;
    // A request that carries an Authorization header is the signed-in reading
    // of the same listing; key it separately so one account never reads another
    // account's cached payload.
    final path = options.uri.path;
    return _cacheableSegments.any(path.contains);
  }

  String _keyFor(RequestOptions options) {
    final token = options.headers['Authorization'] ?? '';
    return '${options.method} ${options.uri} $token';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method != 'GET') {
      // A write can change any listing, so the whole cache is dropped.
      _entries.clear();
      handler.next(options);
      return;
    }
    if (!_cacheable(options)) {
      handler.next(options);
      return;
    }

    final entry = _entries[_keyFor(options)];
    if (entry != null && _clock().difference(entry.createdAt) < ttl) {
      handler.resolve(entry.response);
      return;
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_cacheable(response.requestOptions)) {
      _entries[_keyFor(response.requestOptions)] = _CacheEntry(
        createdAt: _clock(),
        response: response,
      );
    }
    handler.next(response);
  }
}

class _CacheEntry {
  const _CacheEntry({required this.createdAt, required this.response});

  final DateTime createdAt;
  final Response<dynamic> response;
}
