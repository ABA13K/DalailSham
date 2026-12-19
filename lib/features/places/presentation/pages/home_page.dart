import 'dart:async';

import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_drawer.dart';
import '../../../../core/animation/app_motion.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/option_sheet.dart';
import '../../../../core/widgets/precache_image_url.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../banners/presentation/cubit/banners_cubit.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/widgets/category_rail.dart';
import '../../../location/presentation/location_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../regions/domain/entities/region.dart';
import '../../../regions/presentation/cubit/regions_cubit.dart';
import '../../../regions/presentation/widgets/region_rail.dart';
import '../../../services/domain/entities/service_scope.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../../../services/presentation/cubit/nearby_cubit.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../../../services/presentation/cubit/top_rated_cubit.dart';
import '../../../services/presentation/service_photo_tag.dart';
import '../../../events/presentation/widgets/week_events_carousel.dart';
import '../../../services/presentation/widgets/nearby_rail.dart';
import '../../../services/presentation/widgets/service_card.dart';
import '../../../services/presentation/widgets/top_rated_rail.dart';
import '../../../stories/domain/entities/story.dart';
import '../../../stories/domain/entities/story_feed.dart';
import '../../../stories/domain/usecases/get_service_story_feed.dart';
import '../../../stories/presentation/cubit/story_feed_cubit.dart';
import '../../../stories/presentation/pages/service_stories_page.dart';
import '../../../stories/presentation/widgets/story_strip.dart';
import '../../../tutorial/presentation/feature_tour.dart';
import '../../../tutorial/presentation/tutorial_cubit.dart';
import '../../../vendor/domain/repositories/vendor_picker_repository.dart';
import '../cubit/stories_seen_cubit.dart';
import '../widgets/advertise_bar.dart';

/// Feed of nearby services: resolves location, then loads and filters them.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const _searchDebounce = Duration(milliseconds: 300);
  static const _archivePageCap = 3;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _appBarKey = GlobalKey();
  final _storiesKey = GlobalKey();
  final _adsKey = GlobalKey();
  final _searchKey = GlobalKey();
  final _feedKey = GlobalKey();

  Timer? _searchTimer;
  Timer? _reloadDebounceTimer;
  String? _feedLocale;
  String _query = '';

  bool _showScrollTop = false;
  bool _storyOpening = false;
  int? _categoryId;
  int? _regionId;
  String? _regionName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onFeedScroll);

    final location = context.read<LocationCubit>().state;
    if (location is LocationInitial) {
      context.read<LocationCubit>().locate();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<LocationCubit>().retryIfAccessGranted();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == _feedLocale) return;
    _feedLocale = locale;

    context.read<CategoriesCubit>().load(locale);
    context.read<RegionsCubit>().load(locale);
    context.read<BannersCubit>().load(locale);
    context.read<StoryFeedCubit>().load(locale);
    _scheduleLoadServices();
  }

  /// Coalesces rapid bursts (such as locale + initial location resolution)
  /// into a single load pass so we don't fire duplicate requests back-to-back.
  void _scheduleLoadServices() {
    _reloadDebounceTimer?.cancel();
    _reloadDebounceTimer = Timer(const Duration(milliseconds: 60), () {
      if (!mounted) return;
      _loadServices();
    });
  }

  void _loadServices() {
    final location = context.read<LocationCubit>().state;
    final locale = Localizations.localeOf(context).languageCode;
    final authenticated = context.read<TokenCubit>().state != null;
    final userLat = location is LocationReady ? location.latitude : null;
    final userLng = location is LocationReady ? location.longitude : null;

    context.read<TopRatedCubit>().load(
      locale: locale,
      authenticated: authenticated,
      userLat: userLat,
      userLng: userLng,
    );
    context.read<NearbyCubit>().load(
      locale: locale,
      authenticated: authenticated,
      userLat: userLat,
      userLng: userLng,
    );
    _loadFeed();
  }

  void _loadFeed() {
    final location = context.read<LocationCubit>().state;
    final region = _regionId;
    final category = _categoryId;
    final scope = region != null
        ? ServiceScope.region
        : category != null
        ? ServiceScope.category
        : ServiceScope.nearby;

    context.read<ServicesCubit>().load(
      scope: scope,
      scopeId: region ?? category,
      locale: Localizations.localeOf(context).languageCode,
      authenticated: context.read<TokenCubit>().state != null,
      userLat: location is LocationReady ? location.latitude : null,
      userLng: location is LocationReady ? location.longitude : null,
    );
  }

  void _onFeedScroll() {
    if (!_scrollController.hasClients) return;
    final showTop = _scrollController.offset > 600;
    if (showTop != _showScrollTop) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || showTop == _showScrollTop) return;
        setState(() => _showScrollTop = showTop);
      });
    }
    if (_scrollController.position.extentAfter > 320) return;
    _loadMoreIfPossible();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  void _loadMoreIfPossible() {
    if (_query.isNotEmpty) return;
    final cubit = context.read<ServicesCubit>();
    final state = cubit.state;
    if (state.status != ServicesStatus.ready ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    cubit.loadMore();
  }

  Widget _storiesStrip() {
    return BlocBuilder<StoryFeedCubit, StoryFeedState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.stories != current.stories,
      builder: (context, feed) {
        return BlocBuilder<StoriesSeenCubit, Set<String>>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, viewedIds) => StoryStrip(
            status: feed.status,
            stories: feed.stories,
            viewedIds: viewedIds,
            onStoryTap: (index) =>
                _openStory(feed.stories[index], feed.stories),
          ),
        );
      },
    );
  }

  Future<void> _openStory(Story tapped, List<Story> fromFeed) async {
    if (_storyOpening) return;

    final service = tapped.service;
    if (service == null) {
      _showStories(fromFeed, tapped);
      return;
    }

    _storyOpening = true;
    try {
      final archive = await _wholeArchive(service.id);
      if (!mounted) return;
      if (archive.isEmpty) {
        _showStories(fromFeed, tapped);
        return;
      }
      _showStories(
        archive.any((story) => story.id == tapped.id)
            ? archive
            : [tapped, ...archive],
        tapped,
      );
    } finally {
      _storyOpening = false;
    }
  }

  Future<List<Story>> _wholeArchive(int serviceId) async {
    final locale = Localizations.localeOf(context).languageCode;
    final getServiceStories = getIt<GetServiceStoryFeed>();
    final gathered = <Story>[];
    final seenIds = <int>{};
    int? page = 1;

    for (var taken = 0; page != null && taken < _archivePageCap; taken++) {
      final result = await getServiceStories(
        ServiceStoryFeedParams(
          serviceId: serviceId,
          locale: locale,
          page: page,
        ),
      );
      final feed = result.fold<StoryFeed?>((_) => null, (feed) => feed);
      if (feed == null) break;

      for (final story in feed.stories) {
        if (seenIds.add(story.id)) gathered.add(story);
      }
      page = feed.hasMore ? (feed.nextPage ?? page + 1) : null;
    }
    return gathered;
  }

  void _showStories(List<Story> stories, Story tapped) {
    final index = stories.indexWhere((story) => story.id == tapped.id);
    context.push(
      '/service-stories',
      extra: ServiceStoriesArgs(
        stories: stories,
        initialIndex: index < 0 ? 0 : index,
      ),
    );
  }

  void _selectCategory(int? categoryId) {
    if (categoryId == _categoryId) return;
    setState(() {
      _categoryId = categoryId;
      if (categoryId != null) {
        _regionId = null;
        _regionName = null;
      }
    });
    _loadFeed();
  }

  void _scrollToFeed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final feedContext = _feedKey.currentContext;
      if (feedContext != null) {
        _revealFeed(feedContext);
        return;
      }
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final targetContext = _feedKey.currentContext;
        if (targetContext != null) _revealFeed(targetContext);
      });
    });
  }

  void _revealFeed(BuildContext targetContext) {
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _pickRegion() async {
    final l10n = AppLocalizations.of(context);
    final region = await showOptionSheet<Region>(
      context,
      title: l10n.chooseRegion,
      hintText: l10n.searchRegionsHint,
      label: (region) => region.name,
      load: _loadRegions,
    );
    if (!mounted || region == null) return;

    final lifted = region.id == _regionId;
    setState(() {
      _regionId = lifted ? null : region.id;
      _regionName = lifted ? null : region.name;
      if (!lifted) _categoryId = null;
    });
    _loadFeed();
  }

  Future<List<Region>> _loadRegions(String locale, String? query) async {
    final result = await getIt<VendorPickerRepository>().regions(
      locale: locale,
      query: query,
    );
    return result.fold((failure) => throw failure, (regions) => regions);
  }

  String _feedTitle(BuildContext context, AppLocalizations l10n) {
    final region = _regionId;
    if (region != null) return _regionName ?? l10n.homeTitle;
    final categoryId = _categoryId;
    if (categoryId == null) return l10n.homeTitle;

    final shown = context.watch<CategoriesCubit>().state;
    if (shown is CategoriesReady) {
      for (final category in shown.categories) {
        if (category.id == categoryId) return category.name;
      }
    }
    return l10n.homeTitle;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchTimer?.cancel();
    _reloadDebounceTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDebounce, () {
      if (!mounted) return;
      setState(() => _query = value.trim());
    });
  }

  void _submitSearch(String value) {
    _searchTimer?.cancel();
    final query = value.trim();
    if (query.isEmpty) return;
    context.push('/search', extra: query);
  }

  void _clearSearch() {
    _searchTimer?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _refresh() async {
    // Pull-to-refresh should bypass cached GETs so the user sees fresh data.
    if (getIt.isRegistered<CacheInterceptor>()) {
      getIt<CacheInterceptor>().clear();
    }

    final showcase = context.read<CategoriesCubit>();
    final categoriesRefresh = showcase.reload();
    context.read<RegionsCubit>().reload();
    context.read<BannersCubit>().reload();
    final storiesRefresh = context.read<StoryFeedCubit>().load(
      Localizations.localeOf(context).languageCode,
    );
    _loadServices();

    final location = context.read<LocationCubit>().state;
    switch (location) {
      case LocationInitial():
      case LocationFailureState():
        context.read<LocationCubit>().locate();
      case LocationLoading():
      case LocationReady():
        break;
    }

    await Future.wait([categoriesRefresh, storiesRefresh]);
    if (!mounted) return;

    final shown = showcase.state;
    final kept =
        shown is CategoriesReady &&
        shown.categories.any((category) => category.id == _categoryId);
    if (_categoryId != null && !kept) _selectCategory(null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;
    // In the app the drawer lives on the shell (so it covers the bottom bar);
    // a standalone home still owns one of its own.
    final shellDrawer = AppShellDrawer.maybeOf(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<LocationCubit, LocationState>(
          listener: (context, state) {
            if (state is LocationReady) {
              _scheduleLoadServices();
            }
          },
        ),
        BlocListener<TokenCubit, String?>(
          listener: (context, token) => _scheduleLoadServices(),
        ),
      ],
      child: BlocBuilder<TutorialCubit, bool?>(
        builder: (context, tutorialCompleted) => Stack(
          fit: StackFit.expand,
          children: [
            Scaffold(
              drawer: shellDrawer == null ? const AppDrawer() : null,
              appBar: AppBar(
                key: _appBarKey,
                leading: Builder(
                  builder: (context) => IconButton(
                    key: const ValueKey('header-menu'),
                    tooltip: l10n.navMenu,
                    icon: const Icon(AppIcons.menu),
                    onPressed: () {
                      if (shellDrawer != null) {
                        shellDrawer.openDrawer();
                      } else {
                        Scaffold.of(context).openDrawer();
                      }
                    },
                  ),
                ),
                title: InkWell(
                  key: const ValueKey('header-city'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: _pickRegion,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                _regionName ?? l10n.cityTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            const Icon(AppIcons.expand_more_rounded, size: 22),
                          ],
                        ),
                        Text(
                          l10n.appTagline,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    key: const ValueKey('header-notifications'),
                    tooltip: l10n.notificationsTitle,
                    icon: BlocBuilder<NotificationsCubit, NotificationsState>(
                      buildWhen: (previous, current) =>
                          previous.unread != current.unread,
                      builder: (context, state) => Badge(
                        isLabelVisible: state.unread > 0,
                        label: Text('${state.unread}'),
                        child: const Icon(AppIcons.notifications_none_rounded),
                      ),
                    ),
                    onPressed: () => context.push('/notifications'),
                  ),
                ],
              ),
              floatingActionButton: Padding(
                padding: EdgeInsets.only(bottom: bottomInset + 64),
                child: IgnorePointer(
                  ignoring: !_showScrollTop,
                  child: AnimatedScale(
                    scale: _showScrollTop ? 1 : 0,
                    duration: AppMotion.medium,
                    curve: AppMotion.pop,
                    child: AnimatedOpacity(
                      opacity: _showScrollTop ? 1 : 0,
                      duration: AppMotion.fast,
                      child: FloatingActionButton.small(
                        heroTag: 'home-scroll-top',
                        tooltip: l10n.scrollToTop,
                        onPressed: _scrollToTop,
                        child: const Icon(AppIcons.keyboard_arrow_up_rounded),
                      ),
                    ),
                  ),
                ),
              ),
              body: CenteredContent(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: _LocationNotice()),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          duration: AppMotion.medium,
                          offset: 14,
                          child: Padding(
                            key: _searchKey,
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    textInputAction: TextInputAction.search,
                                    decoration: InputDecoration(
                                      hintText: l10n.searchHint,
                                      prefixIcon: const Icon(
                                        AppIcons.search_rounded,
                                      ),
                                      suffixIcon: _searchController.text.isEmpty
                                          ? null
                                          : IconButton(
                                              key: const ValueKey(
                                                'search-clear-feed',
                                              ),
                                              icon: const Icon(
                                                AppIcons.clear_rounded,
                                              ),
                                              onPressed: _clearSearch,
                                            ),
                                    ),
                                    onChanged: _onSearchChanged,
                                    onSubmitted: _submitSearch,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Material(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(16),
                                  child: IconButton(
                                    key: const ValueKey('feed-filters'),
                                    tooltip: l10n.filtersTitle,
                                    icon: const Icon(
                                      AppIcons.filter_alt_rounded,
                                    ),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    onPressed: () => context.push('/search'),
                                    constraints: const BoxConstraints.tightFor(
                                      width: 52,
                                      height: 52,
                                    ),
                                    style: IconButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 50),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: AdvertiseBar(key: _adsKey),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 100),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: KeyedSubtree(
                            key: _storiesKey,
                            child: _storiesStrip(),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 150),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: CategoryRail(
                            selectedId: _categoryId,
                            onSelect: (id) {
                              _selectCategory(id);
                              _scrollToFeed();
                            },
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 200),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: const WeekEventsCarousel(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 240),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: const RegionRail(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 280),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: const TopRatedRail(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 320),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: const NearbyRail(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 360),
                          duration: AppMotion.medium,
                          offset: 14,
                          child: Padding(
                            key: _feedKey,
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _feedTitle(context, l10n),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _ServicesSliver(
                        query: _query,
                        onRetry: _loadServices,
                        bottomPadding: bottomInset + 84,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (tutorialCompleted == false)
              FeatureTour(
                steps: _tourSteps(l10n),
                onFinished: () => context.read<TutorialCubit>().complete(),
              ),
          ],
        ),
      ),
    );
  }

  List<TourStep> _tourSteps(AppLocalizations l10n) => [
    TourStep(
      targetKey: _storiesKey,
      title: l10n.tutorialStoriesTitle,
      body: l10n.tutorialStoriesBody,
    ),
    TourStep(
      targetKey: _adsKey,
      title: l10n.tutorialAdsTitle,
      body: l10n.tutorialAdsBody,
    ),
    TourStep(
      targetKey: _searchKey,
      title: l10n.tutorialSearchTitle,
      body: l10n.tutorialSearchBody,
    ),
    TourStep(
      targetKey: _appBarKey,
      title: l10n.tutorialMenuTitle,
      body: l10n.tutorialMenuBody,
    ),
  ];
}

class _LocationNotice extends StatelessWidget {
  const _LocationNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        if (state is! LocationFailureState) return const SizedBox.shrink();
        final message = switch (state.failure) {
          LocationPermissionFailure() => l10n.locationPermissionMessage,
          LocationServiceDisabledFailure() => l10n.locationServiceDisabled,
          _ => null,
        };
        if (message == null) return const SizedBox.shrink();

        final colors = Theme.of(context).colorScheme;
        return FadeSlideIn(
          duration: AppMotion.medium,
          offset: 10,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 10),
            decoration: BoxDecoration(
              color: colors.errorContainer.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.error.withValues(alpha: 0.12)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    AppIcons.location_off_rounded,
                    size: 20,
                    color: colors.onErrorContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onErrorContainer,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('location-settings'),
                  onPressed: Geolocator.openAppSettings,
                  child: Text(l10n.openSettings),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ServicesSliver extends StatelessWidget {
  const _ServicesSliver({
    required this.query,
    required this.onRetry,
    required this.bottomPadding,
  });

  final String query;
  final VoidCallback onRetry;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ServicesCubit, ServicesState>(
      builder: (context, state) {
        final visible = _matching(state.services, query);
        final cubit = context.read<ServicesCubit>();

        switch (state.status) {
          case ServicesStatus.initial:
          case ServicesStatus.loading:
            if (state.services.isEmpty) {
              return _FeedShimmer(bottomPadding: bottomPadding);
            }
            return _FeedList(
              services: visible,
              state: state,
              cubit: cubit,
              asksForMore: state.hasMore && query.isEmpty,
              bottomPadding: bottomPadding,
            );

          case ServicesStatus.failure:
            if (state.services.isNotEmpty) {
              return _FeedList(
                services: visible,
                state: state,
                cubit: cubit,
                asksForMore: state.hasMore && query.isEmpty,
                bottomPadding: bottomPadding,
              );
            }
            return SliverFillRemaining(
              hasScrollBody: false,
              child: FadeSlideIn(
                duration: AppMotion.medium,
                child: _EmptyState(
                  icon: AppIcons.error_outline_rounded,
                  message: l10n.servicesError,
                  action: FilledButton.icon(
                    key: const ValueKey('feed-retry'),
                    onPressed: onRetry,
                    icon: const Icon(AppIcons.refresh_rounded),
                    label: Text(l10n.retry),
                  ),
                ),
              ),
            );

          case ServicesStatus.ready:
            if (visible.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: FadeSlideIn(
                  duration: AppMotion.medium,
                  child: _EmptyState(
                    icon: query.isEmpty
                        ? AppIcons.storefront_outlined
                        : AppIcons.search_off_rounded,
                    message: query.isEmpty
                        ? l10n.servicesEmpty
                        : l10n.searchEmpty,
                  ),
                ),
              );
            }
            return _FeedList(
              services: visible,
              state: state,
              cubit: cubit,
              asksForMore: state.hasMore && query.isEmpty,
              bottomPadding: bottomPadding,
            );
        }
      },
    );
  }
}

List<ServiceSummary> _matching(List<ServiceSummary> services, String query) {
  if (query.isEmpty) return services;
  final needle = query.toLowerCase();
  return services
      .where(
        (service) =>
            service.name.toLowerCase().contains(needle) ||
            (service.categoryName?.toLowerCase().contains(needle) ?? false) ||
            (service.regionName?.toLowerCase().contains(needle) ?? false),
      )
      .toList();
}

class _FeedList extends StatelessWidget {
  const _FeedList({
    required this.services,
    required this.state,
    required this.cubit,
    required this.asksForMore,
    required this.bottomPadding,
  });

  final List<ServiceSummary> services;
  final ServicesState state;
  final ServicesCubit cubit;
  final bool asksForMore;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: PrecacheImages(
            urls: services.map((service) => service.imageUrl),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
          sliver: SliverList.builder(
            itemCount: services.length + (asksForMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= services.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: FilledButton.tonal(
                    key: const ValueKey('feed-load-more'),
                    onPressed: state.isLoadingMore
                        ? null
                        : () => cubit.loadMore(),
                    child: state.isLoadingMore
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.loadMore),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FadeSlideIn(
                  delay: AppMotion.stagger * (index % 8),
                  child: ServiceCard(
                    service: services[index],
                    // The row number keeps the tag unique even when the same
                    // service is listed twice in one feed.
                    heroTag: servicePhotoTag(
                      services[index].slug,
                      surface: 'feed-$index',
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FeedShimmer extends StatelessWidget {
  const _FeedShimmer({required this.bottomPadding});

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
      sliver: SliverList.separated(
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const _ServiceCardShimmer(),
      ),
    );
  }
}

class _ServiceCardShimmer extends StatelessWidget {
  const _ServiceCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(width: 92, height: 92, borderRadius: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShimmerBox(height: 16, borderRadius: 6),
                  const SizedBox(height: 8),
                  const FractionallySizedBox(
                    widthFactor: 0.55,
                    alignment: AlignmentDirectional.centerStart,
                    child: ShimmerBox(height: 13, borderRadius: 6),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      ShimmerBox(width: 64, height: 24, borderRadius: 8),
                      SizedBox(width: 8),
                      ShimmerBox(width: 72, height: 24, borderRadius: 8),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: scheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
