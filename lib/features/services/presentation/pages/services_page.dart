import 'dart:async';

import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../location/presentation/location_cubit.dart';
import '../../domain/entities/service_scope.dart';
import '../../domain/usecases/get_service_page.dart';
import '../../domain/usecases/search_services.dart';
import '../cubit/services_cubit.dart';
import '../cubit/services_search_cubit.dart';
import '../widgets/services_result_list.dart';

/// Navigation payload for [ServicesPage].
class ServicesRouteArgs {
  const ServicesRouteArgs({
    required this.scope,
    required this.title,
    this.id,
    this.origin,
  });

  final ServiceScope scope;
  final String title;

  /// Category or region id; unused for [ServiceScope.favorites].
  final int? id;

  /// The middle of the card that was tapped, so the page grows out of it.
  final Offset? origin;
}

/// The services published inside one category, region or the user's favorites,
/// loaded page by page.
///
/// A category or region is one slice of the directory, so it carries its own
/// search field: the words typed there ask the search endpoint for that slice
/// only, and clearing them brings the plain listing back.
class ServicesPage extends StatefulWidget {
  const ServicesPage({
    super.key,
    required this.scope,
    required this.title,
    this.scopeId,
  });

  final ServiceScope scope;
  final String title;
  final int? scopeId;

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  static const _searchDebounce = Duration(milliseconds: 300);

  final _searchController = TextEditingController();
  Timer? _searchTimer;
  ServicesSearchCubit? _searchCubit;
  String _query = '';

  bool get _isFavorites => widget.scope == ServiceScope.favorites;

  bool get _canSearch =>
      widget.scope == ServiceScope.category ||
      widget.scope == ServiceScope.region;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    _searchCubit?.close();
    super.dispose();
  }

  /// Created on the first search, so the plain listing never pays for it.
  ServicesSearchCubit _searching() {
    return _searchCubit ??= ServicesSearchCubit(
      getIt<SearchServices>(),
      categoryId: widget.scope == ServiceScope.category ? widget.scopeId : null,
      categoryName: widget.scope == ServiceScope.category ? widget.title : null,
      regionId: widget.scope == ServiceScope.region ? widget.scopeId : null,
      regionName: widget.scope == ServiceScope.region ? widget.title : null,
    );
  }

  Future<void> _searchNow() async {
    _searchTimer?.cancel();
    final text = _searchController.text.trim();
    if (text.isEmpty) return;
    final location = context.read<LocationCubit>().state;
    await _searching().search(
      text,
      locale: Localizations.localeOf(context).languageCode,
      authenticated: context.read<TokenCubit>().state != null,
      userLat: location is LocationReady ? location.latitude : null,
      userLng: location is LocationReady ? location.longitude : null,
    );
  }

  void _onSearchChanged(String value) {
    final text = value.trim();
    setState(() => _query = text);
    _searchTimer?.cancel();
    if (text.isEmpty) return;
    _searchTimer = Timer(_searchDebounce, () {
      if (mounted) _searchNow();
    });
  }

  void _clearSearch() {
    _searchTimer?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  /// Pulling the page down reloads whatever it is showing: the listing of this
  /// slice, or the search inside it.
  Future<void> _refresh(BuildContext context) {
    if (_query.isNotEmpty) return _searchNow();
    final location = context.read<LocationCubit>().state;
    return context.read<ServicesCubit>().load(
      scope: widget.scope,
      scopeId: widget.scopeId,
      locale: Localizations.localeOf(context).languageCode,
      authenticated: context.read<TokenCubit>().state != null,
      userLat: location is LocationReady ? location.latitude : null,
      userLng: location is LocationReady ? location.longitude : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final location = context.read<LocationCubit>().state;
    final userLat = location is LocationReady ? location.latitude : null;
    final userLng = location is LocationReady ? location.longitude : null;
    final isFavorites = _isFavorites;
    final hasToken = context.select<TokenCubit, bool>(
      (cubit) => cubit.state != null,
    );

    void fetch(ServicesCubit cubit) => cubit.load(
      scope: widget.scope,
      scopeId: widget.scopeId,
      locale: locale,
      authenticated: hasToken,
      userLat: userLat,
      userLng: userLng,
    );

    return BlocProvider(
      create: (_) {
        final cubit = ServicesCubit(getIt<GetServicePage>());
        fetch(cubit);
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: BlocListener<TokenCubit, String?>(
          // Signing in from the drawer replaces the gate, so the favorites the
          // user just came to read are fetched without another tap.
          listenWhen: (previous, current) => isFavorites && current != previous,
          listener: (context, token) => fetch(context.read<ServicesCubit>()),
          child: CenteredContent(
            child: Column(
              children: [
                if (_canSearch)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: TextField(
                      key: const ValueKey('services-search-field'),
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: _onSearchChanged,
                      onSubmitted: (_) => _searchNow(),
                      decoration: InputDecoration(
                        hintText: l10n.searchServicesHint,
                        prefixIcon: const Icon(AppIcons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                key: const ValueKey('services-search-clear'),
                                icon: const Icon(AppIcons.close_rounded),
                                onPressed: _clearSearch,
                              ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Builder(
                    builder: (context) => PullToRefresh(
                      onRefresh: () => _refresh(context),
                      child: _query.isEmpty
                          ? BlocBuilder<ServicesCubit, ServicesState>(
                            builder: (context, state) => switch (state.status) {
                              ServicesStatus.initial ||
                              ServicesStatus.loading => const ServicesShimmer(),
                              ServicesStatus.failure => FillViewport(
                                child: ServicesMessage(
                                  icon: isFavorites && !hasToken
                                      ? AppIcons.lock_outline_rounded
                                      : AppIcons.cloud_off_rounded,
                                  message: isFavorites && !hasToken
                                      ? l10n.favoritesNeedLogin
                                      : l10n.placesError,
                                  action: FilledButton.icon(
                                    onPressed: () => isFavorites && !hasToken
                                        ? context.push('/login')
                                        : fetch(context.read<ServicesCubit>()),
                                    icon: Icon(
                                      isFavorites && !hasToken
                                          ? AppIcons.login_rounded
                                          : AppIcons.refresh_rounded,
                                    ),
                                    label: Text(
                                      isFavorites && !hasToken
                                          ? l10n.signIn
                                          : l10n.retry,
                                    ),
                                  ),
                                ),
                              ),
                              ServicesStatus.ready => _ServicesBody(
                                state: state,
                                isFavorites: isFavorites,
                              ),
                            },
                          )
                        : _SearchResults(
                            cubit: _searchCubit,
                            onRetry: _searchNow,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The results of searching inside the page's own slice of the directory.
class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.cubit, required this.onRetry});

  final ServicesSearchCubit? cubit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final searching = cubit;
    // The debounce has not fired yet, so the first request is still on its way.
    if (searching == null) return const ServicesShimmer();

    return BlocProvider.value(
      value: searching,
      child: BlocBuilder<ServicesSearchCubit, ServicesSearchState>(
        builder: (context, state) => switch (state.status) {
          ServicesSearchStatus.initial ||
          ServicesSearchStatus.loading => const ServicesShimmer(),
          ServicesSearchStatus.failure => FillViewport(
            child: ServicesMessage(
              icon: AppIcons.cloud_off_rounded,
              message: l10n.placesError,
              action: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(AppIcons.refresh_rounded),
                label: Text(l10n.retry),
              ),
            ),
          ),
          ServicesSearchStatus.ready => state.results.isEmpty
              ? FillViewport(
                  child: ServicesMessage(
                    icon: AppIcons.search_off_rounded,
                    message: l10n.searchEmpty,
                    hint: l10n.searchEmptyHint,
                  ),
                )
              : ServicesResultList(
                  services: state.results,
                  hasMore: state.hasMore,
                  isLoadingMore: state.isLoadingMore,
                  onLoadMore: searching.loadMore,
                  heroSurface: 'scope-search',
                ),
        },
      ),
    );
  }
}

/// Either the list of services or the message that replaces an empty one.
///
/// Watching [FavoritesCubit] lets a service disappear from the favorites page
/// the moment its heart is turned off.
class _ServicesBody extends StatelessWidget {
  const _ServicesBody({required this.state, required this.isFavorites});

  final ServicesState state;
  final bool isFavorites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final services = isFavorites
        ? [
            for (final service in state.services)
              if (context.watch<FavoritesCubit>().isFavorited(service)) service,
          ]
        : state.services;

    if (services.isEmpty) {
      return FillViewport(
        child: ServicesMessage(
          icon: isFavorites
              ? AppIcons.favorite_border_rounded
              : AppIcons.storefront_outlined,
          message: isFavorites ? l10n.favoritesEmpty : l10n.servicesEmpty,
        ),
      );
    }
    return ServicesResultList(
      services: services,
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      onLoadMore: () => context.read<ServicesCubit>().loadMore(),
      // The favorites branch stays alive beside the feed branch, so its tags
      // must not repeat the feed's.
      heroSurface: isFavorites ? 'favorites' : 'list',
    );
  }
}
