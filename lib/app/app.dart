import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/settings/domain/token_repository.dart';
import '../core/settings/presentation/locale_cubit.dart';
import '../core/settings/presentation/theme_cubit.dart';
import '../core/settings/presentation/token_cubit.dart';
import '../core/theme/app_theme.dart';
import '../di/injection.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/banners/domain/usecases/get_banners.dart';
import '../features/banners/presentation/cubit/banners_cubit.dart';
import '../features/categories/domain/usecases/get_random_categories.dart';
import '../features/categories/presentation/cubit/categories_cubit.dart';
import '../features/favorites/domain/repositories/favorites_repository.dart';
import '../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../features/location/domain/usecases/get_current_location.dart';
import '../features/location/domain/usecases/has_location_access.dart';
import '../features/location/presentation/location_cubit.dart';
import '../features/notifications/data/datasources/push_inbox.dart';
import '../features/notifications/data/datasources/push_token_source.dart';
import '../features/notifications/domain/entities/app_notification.dart';
import '../features/notifications/domain/usecases/get_notifications.dart';
import '../features/notifications/domain/usecases/mark_all_notifications_read.dart';
import '../features/notifications/domain/usecases/mark_notification_read.dart';
import '../features/notifications/domain/usecases/register_push_device.dart';
import '../features/notifications/domain/usecases/unregister_push_device.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/onboarding/domain/onboarding_repository.dart';
import '../features/places/presentation/cubit/stories_seen_cubit.dart';
import '../features/regions/domain/usecases/get_random_regions.dart';
import '../features/regions/presentation/cubit/regions_cubit.dart';
import '../features/services/domain/usecases/get_service_page.dart';
import '../features/services/presentation/cubit/nearby_cubit.dart';
import '../features/services/presentation/cubit/services_cubit.dart';
import '../features/services/presentation/cubit/top_rated_cubit.dart';
import '../features/stories/domain/usecases/get_story_feed.dart';
import '../features/stories/presentation/cubit/story_feed_cubit.dart';
import '../features/tutorial/presentation/tutorial_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';

/// Root widget: DI-provided blocs + router + localization.
class DaliAlshamApp extends StatefulWidget {
  const DaliAlshamApp({super.key});

  @override
  State<DaliAlshamApp> createState() => _DaliAlshamAppState();
}

class _DaliAlshamAppState extends State<DaliAlshamApp>
    with WidgetsBindingObserver {
  late final LocaleCubit _localeCubit = LocaleCubit(getIt())..load();
  late final ThemeCubit _themeCubit = ThemeCubit(getIt())..load();
  late final TokenCubit _tokenCubit = TokenCubit(getIt())..load();
  late final LocationCubit _locationCubit = LocationCubit(
    getIt<GetCurrentLocation>(),
    getIt<HasLocationAccess>(),
  );
  late final StoriesSeenCubit _storiesSeenCubit = StoriesSeenCubit(getIt())
    ..load();
  late final TutorialCubit _tutorialCubit = TutorialCubit(getIt())..load();
  late final NotificationsCubit _notificationsCubit = NotificationsCubit(
    getIt<RegisterPushDevice>(),
    getIt<UnregisterPushDevice>(),
    getIt<GetNotifications>(),
    getIt<MarkNotificationRead>(),
    getIt<MarkAllNotificationsRead>(),
    getIt<PushTokenSource>(),
    getIt<TokenRepository>(),
  )..bootstrap(locale: _localeCubit.state.languageCode);

  /// A tap that cold-started the app can arrive before the router exists.
  bool _pendingNotificationTap = false;

  /// Lets a push show a banner above whatever screen is open.
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      getIt<PushInbox>().start(
        onMessage: _onPush,
        onOpened: _onNotificationOpened,
      ),
    );
  }

  /// A push that lands while the app is open goes straight onto the page and
  /// into a banner, so it is visible even when system notifications are muted.
  void _onPush(IncomingPush push) {
    if (push.hasContent) {
      _notificationsCubit.receivePush(push);
      _showPushBanner(push);
      return;
    }
    // A data-only delivery still means the list moved on.
    unawaited(_notificationsCubit.refresh());
  }

  void _showPushBanner(IncomingPush push) {
    final messenger = _scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    final isArabic = _localeCubit.state.languageCode == 'ar';
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (push.title.isNotEmpty)
                Text(
                  push.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              if (push.body.isNotEmpty) Text(push.body),
            ],
          ),
          action: SnackBarAction(
            label: isArabic ? 'عرض' : 'View',
            onPressed: _openNotifications,
          ),
        ),
      );
  }

  /// A tapped push is usually newer than the page on screen, so read the list
  /// before showing it.
  void _onNotificationOpened() {
    unawaited(_notificationsCubit.refresh());
    _openNotifications();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pushes that landed while the app was in the background never reached
    // `onMessage`; catching up on resume keeps the bell and the page current.
    if (state == AppLifecycleState.resumed) {
      unawaited(_notificationsCubit.refresh());
    }
  }

  void _openNotifications() {
    final router = _router;
    if (router == null) {
      _pendingNotificationTap = true;
      return;
    }
    _pushNotifications(router);
  }

  void _pushNotifications(GoRouter router) {
    // state.uri includes pushed routes; the configuration's own uri only
    // reflects the declarative stack and would miss an open inbox.
    if (router.state.uri.path == '/notifications') return;
    router.push('/notifications');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _localeCubit.close();
    _themeCubit.close();
    _tokenCubit.close();
    _locationCubit.close();
    _storiesSeenCubit.close();
    _tutorialCubit.close();
    _notificationsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _localeCubit),
        BlocProvider.value(value: _themeCubit),
        BlocProvider.value(value: _tokenCubit),
        BlocProvider.value(value: _locationCubit),
        BlocProvider.value(value: _storiesSeenCubit),
        BlocProvider.value(value: _tutorialCubit),
        BlocProvider(
          create: (_) => CategoriesCubit(getIt<GetRandomCategories>()),
        ),
        BlocProvider(create: (_) => RegionsCubit(getIt<GetRandomRegions>())),
        BlocProvider(create: (_) => BannersCubit(getIt<GetBanners>())),
        BlocProvider(create: (_) => TopRatedCubit(getIt<GetServicePage>())),
        BlocProvider(create: (_) => NearbyCubit(getIt<GetServicePage>())),
        // The list under the home search field, read page by page.
        BlocProvider(create: (_) => ServicesCubit(getIt<GetServicePage>())),
        // The stories services posted, shown to everyone on the home strip.
        BlocProvider(create: (_) => StoryFeedCubit(getIt<GetStoryFeed>())),
        BlocProvider(
          create: (_) => FavoritesCubit(getIt<FavoritesRepository>()),
        ),
        BlocProvider(
          create: (context) =>
              AuthCubit(getIt<AuthRepository>(), context.read<TokenCubit>())
                ..load(),
        ),
        // This install's push deliveries; the home bell wears its unread count.
        BlocProvider.value(value: _notificationsCubit),
      ],
      child: BlocListener<TokenCubit, String?>(
        // Signing in or out switches the deliveries between the guest path and
        // the reader's own list, so the device is registered again under the
        // new bearer token and the list is read from that account's path.
        listenWhen: (previous, current) =>
            (previous == null) != (current == null),
        listener: (context, _) =>
            context.read<NotificationsCubit>().sessionChanged(
              locale: context.read<LocaleCubit>().state.languageCode,
            ),
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            final router = _router ??= createRouter(
              onboarding: getIt<OnboardingRepository>(),
            );
            if (_pendingNotificationTap) {
              _pendingNotificationTap = false;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _pushNotifications(router),
              );
            }
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) => MaterialApp.router(
                title: 'Dalil Dimashq',
                debugShowCheckedModeBanner: false,
                scaffoldMessengerKey: _scaffoldMessengerKey,
                theme: AppTheme.lightFor(locale.languageCode),
                darkTheme: AppTheme.darkFor(locale.languageCode),
                themeMode: themeMode,
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                routerConfig: router,
              ),
            );
          },
        ),
      ),
    );
  }

  GoRouter? _router;
}
