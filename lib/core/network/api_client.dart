import 'dart:async';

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
  static const String authForgotPasswordPath =
      '$dalilBaseUrl/auth/forgot-password';
  static const String authVerifyOtpPath = '$dalilBaseUrl/auth/verify-otp';
  static const String authResendOtpPath = '$dalilBaseUrl/auth/resend-otp';
  static const String authResetPasswordPath =
      '$dalilBaseUrl/auth/reset-password';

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
      sendTimeout: ApiConstants.receiveTimeout,
      headers: const {
        'User-Agent': ApiConstants.userAgent,
        'Accept': 'application/json',
      },
      responseType: ResponseType.json,
    ),
  );
  return dio;
}

/// Caches safe GET responses for a short window and deduplicates identical
/// in-flight GETs so the same data is not fetched twice at once.
///
/// This is intentionally conservative: only read endpoints that are safe to
/// reuse are cached, write requests invalidate dynamic cached data, and
/// responses are keyed by method + URI + authorization header.
class CacheInterceptor extends Interceptor {
  CacheInterceptor({
    this.ttl = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Default TTL for dynamic/read endpoints.
  final Duration ttl;
  final DateTime Function() _clock;
  final Map<String, _CacheEntry> _entries = <String, _CacheEntry>{};
  final Map<String, Future<Response<dynamic>>> _inflight =
      <String, Future<Response<dynamic>>>{};

  static const int _maxEntries = 200;

  // Reference data that rarely changes.
  static const _referenceSegments = <String>[
    '/categories',
    '/regions',
    '/banners',
    '/vendor/regions',
    '/vendor/categories',
    '/vendor/contacts/types',
  ];

  // Dynamic-but-safe-to-cache GETs.
  static const _dynamicSegments = <String>[
    '/services/top-ten',
    '/user/services/top-ten',
    '/services/nearby',
    '/user/services/nearby',
    '/stories',
    '/damascus-week-events',
    '/services/',
  ];

  static bool _isGet(RequestOptions options) =>
      options.method.toUpperCase() == 'GET';

  static bool _isCacheable(RequestOptions options) {
    if (!_isGet(options)) return false;
    final path = options.uri.path;
    // Search is query-heavy and should reflect the latest filters/results.
    if (path.contains('/services/search')) return false;
    // Chat/messages/notifications/favorites/my-reviews are user-live data.
    if (path.contains('/chat/')) return false;
    if (path.contains('/service-chat/')) return false;
    if (path.contains('/notifications')) return false;
    if (path.contains('/favorites')) return false;
    if (path.contains('/my-reviews')) return false;
    // Bookings/availability-like user actions should stay fresh.
    if (path.contains('/bookings')) return false;

    return _referenceSegments.any(path.contains) ||
        _dynamicSegments.any(path.contains);
  }

  static bool _isReferenceData(RequestOptions options) {
    final path = options.uri.path;
    // Category/region service listings are dynamic, not reference data.
    if (path.contains('/services')) return false;
    return _referenceSegments.any(path.contains);
  }

  Duration _ttlFor(RequestOptions options) {
    if (_isReferenceData(options)) {
      final path = options.uri.path;
      // Vendor pick lists/types change very rarely.
      if (path.contains('/vendor/')) return const Duration(minutes: 10);
      return ttl;
    }
    final path = options.uri.path;
    if (path.contains('/stories') || path.contains('/damascus-week-events')) {
      return ttl.inSeconds >= 45 ? ttl : const Duration(seconds: 45);
    }
    return ttl;
  }

  String _keyFor(RequestOptions options) {
    final auth = options.headers['Authorization']?.toString() ?? '';
    final locale = options.queryParameters['locale']?.toString() ?? '';
    return '${options.method.toUpperCase()} ${options.uri} auth=$auth locale=$locale';
  }

  Response<dynamic> _copyResponse(
    Response<dynamic> response,
    RequestOptions requestOptions,
  ) {
    return Response<dynamic>(
      data: response.data,
      headers: response.headers,
      requestOptions: requestOptions,
      isRedirect: response.isRedirect,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      redirects: response.redirects,
      extra: Map<String, dynamic>.from(response.extra),
    );
  }

  void _invalidateForWrite(RequestOptions options) {
    // A write can change any listing, so drop cached GETs. In-flight tracking
    // is also cleared so a stale response doesn't repopulate the cache.
    _entries.clear();
    _inflight.clear();
  }

  /// Clears cached responses (and in-flight tracking) so the next GETs hit the
  /// network. Used by pull-to-refresh flows.
  void clear() {
    _entries.clear();
    _inflight.clear();
  }

  void _prune() {
    if (_entries.length <= _maxEntries) return;
    final now = _clock();
    _entries.removeWhere((_, entry) {
      final age = now.difference(entry.createdAt);
      return age > const Duration(minutes: 10);
    });
    if (_entries.length <= _maxEntries) return;
    // Drop oldest entries first.
    final keys = _entries.keys.toList();
    final overflow = _entries.length - _maxEntries;
    for (var i = 0; i < overflow && i < keys.length; i++) {
      _entries.remove(keys[i]);
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isGet(options)) {
      _invalidateForWrite(options);
      handler.next(options);
      return;
    }
    if (!_isCacheable(options)) {
      handler.next(options);
      return;
    }

    final key = _keyFor(options);
    final entry = _entries[key];
    if (entry != null && _clock().difference(entry.createdAt) < _ttlFor(options)) {
      handler.resolve(_copyResponse(entry.response, options));
      return;
    }

    final inflight = _inflight[key];
    if (inflight != null) {
      try {
        final response = await inflight;
        handler.resolve(_copyResponse(response, options));
        return;
      } catch (_) {
        // The original request failed; fall through to make a fresh request.
      }
    }

    final completer = Completer<Response<dynamic>>();
    _inflight[key] = completer.future;
    options.extra['__cache_key'] = key;
    options.extra['__cache_completer'] = completer;
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final key = response.requestOptions.extra['__cache_key'];
    final completer = response.requestOptions.extra['__cache_completer']
        as Completer<Response<dynamic>>?;

    if (key is String) {
      final wasInflight = _inflight.remove(key) != null;
      // Only cache if this request was still tracked (not invalidated by a
      // mutation that happened while it was in flight).
      if (wasInflight &&
          _isCacheable(response.requestOptions) &&
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        _entries[key] = _CacheEntry(createdAt: _clock(), response: response);
        _prune();
      }
      if (completer != null && !completer.isCompleted) {
        completer.complete(response);
      }
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final key = err.requestOptions.extra['__cache_key'];
    final completer = err.requestOptions.extra['__cache_completer']
        as Completer<Response<dynamic>>?;

    if (key is String) {
      _inflight.remove(key);
      if (completer != null && !completer.isCompleted) {
        completer.completeError(err);
      }
    }

    handler.next(err);
  }
}

class _CacheEntry {
  const _CacheEntry({required this.createdAt, required this.response});

  final DateTime createdAt;
  final Response<dynamic> response;
}

/// Retries transient GET failures with a short backoff.
///
/// Only idempotent GET requests are retried. This smooths over flaky mobile
/// connections without risking duplicate writes.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.maxRetries = 1});

  final Dio _dio;
  final int maxRetries;

  static bool _isRetryable(DioException error) {
    if (error.requestOptions.method.toUpperCase() != 'GET') return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => switch (error.response?.statusCode) {
          502 || 503 || 504 => true,
          _ => false,
        },
      _ => false,
    };
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra['__retry_attempt'] as int?) ?? 0;
    if (!_isRetryable(err) || attempt >= maxRetries) {
      handler.next(err);
      return;
    }

    final options = err.requestOptions;
    options.extra['__retry_attempt'] = attempt + 1;

    // Small backoff before retrying.
    await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));

    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
