import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/animation/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../location/presentation/location_cubit.dart';
import '../../../service_chat/domain/entities/service_chat_conversation.dart';
import '../../../service_chat/domain/usecases/get_service_chat_conversations.dart';
import '../../../service_chat/domain/usecases/start_service_chat.dart';
import '../../../service_chat/presentation/pages/service_chat_page.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../../../services/domain/usecases/get_nearby_services.dart';
import '../../domain/entities/service_detail.dart';
import '../../domain/usecases/create_service_review.dart';
import '../../domain/usecases/delete_service_review.dart';
import '../../domain/usecases/get_service_detail.dart';
import '../../domain/usecases/get_service_images.dart';
import '../../domain/usecases/get_service_product_categories.dart';
import '../../domain/usecases/get_service_products.dart';
import '../../domain/usecases/get_service_reviews.dart';
import '../../domain/usecases/update_service_review.dart';
import '../cubit/service_menu_cubit.dart';
import '../cubit/service_nearby_cubit.dart';
import '../cubit/service_profile_cubit.dart';
import '../cubit/service_review_write_cubit.dart';
import '../cubit/service_reviews_cubit.dart';
import '../widgets/service_amenities_grid.dart';
import '../widgets/service_gallery_strip.dart';
import '../widgets/service_hero.dart';
import '../widgets/service_menu_section.dart';
import '../widgets/service_nearby_section.dart';
import '../widgets/service_profile_shared.dart';
import '../widgets/service_reviews_section.dart';

/// Everything one service publishes: its record, its pictures, its menu and
/// what readers said, read from the public or signed-in endpoints depending on
/// whether a token is stored.
class ServiceProfilePage extends StatelessWidget {
  const ServiceProfilePage({
    super.key,
    required this.slug,
    this.initialName,
    this.initialImageUrl,
    this.heroTag,
  });

  /// URL identifier of the service (`amran` in `/services/amran`).
  final String slug;

  /// Name the listing already knew, shown until the record arrives.
  final String? initialName;

  /// Picture the listing already had, so the cover is not bare while the
  /// record is on its way and the picture can fly in from the tapped card.
  final String? initialImageUrl;

  /// The tag the card's picture flies under; a profile opened from somewhere
  /// without a picture has none and simply appears.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final location = context.watch<LocationCubit>().state;
    final userLat = location is LocationReady ? location.latitude : null;
    final userLng = location is LocationReady ? location.longitude : null;
    final hasToken = context.select<TokenCubit, bool>(
      (cubit) => cubit.state != null,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ServiceProfileCubit(
                getIt<GetServiceDetail>(),
                getIt<GetServiceImages>(),
              )..load(
                slug: slug,
                locale: locale,
                authenticated: hasToken,
                userLat: userLat,
                userLng: userLng,
              ),
        ),
        BlocProvider(
          create: (_) => ServiceMenuCubit(
            getIt<GetServiceProductCategories>(),
            getIt<GetServiceProducts>(),
          )..load(slug: slug, locale: locale),
        ),
        BlocProvider(
          create: (_) =>
              ServiceReviewsCubit(getIt<GetServiceReviews>())
                ..load(slug: slug, locale: locale, authenticated: hasToken),
        ),
        BlocProvider(
          create: (_) => ServiceNearbyCubit(getIt<GetNearbyServices>())
            ..load(
              slug: slug,
              locale: locale,
              authenticated: hasToken,
              userLat: userLat,
              userLng: userLng,
            ),
        ),
        BlocProvider(
          create: (_) => ServiceReviewWriteCubit(
            getIt<CreateServiceReview>(),
            getIt<UpdateServiceReview>(),
            getIt<DeleteServiceReview>(),
          ),
        ),
      ],
      child: _ServiceProfileView(
        initialName: initialName,
        initialImageUrl: initialImageUrl,
        heroTag: heroTag,
      ),
    );
  }
}

class _ServiceProfileView extends StatelessWidget {
  const _ServiceProfileView({
    this.initialName,
    this.initialImageUrl,
    this.heroTag,
  });

  final String? initialName;
  final String? initialImageUrl;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    /// The cover bar, shared by the loading skeleton and the loaded record so
    /// the picture has somewhere to land on the very first frame.
    SliverAppBar cover({
      required String title,
      required Widget background,
      List<Widget> actions = const [],
    }) => SliverAppBar(
      pinned: true,
      expandedHeight: 340,
      backgroundColor: AppTheme.brandDeep,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: background,
      ),
    );

    return BlocBuilder<ServiceProfileCubit, ServiceProfileState>(
      builder: (context, state) {
        final detail = state.detail;
        final title = detail?.name ?? initialName ?? l10n.profileTitle;

        Future<void> refresh() => context.read<ServiceProfileCubit>().refresh();

        if (state.status == ServiceProfileStatus.failure) {
          // The cover stays even when the record does not arrive, so the
          // picture the reader tapped is still where they expect it.
          return Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: PullToRefresh(
              onRefresh: refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  cover(
                    title: title,
                    background: ServiceHeroPlaceholder(
                      imageUrl: initialImageUrl,
                      heroTag: heroTag,
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: CenteredContent(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.cloud_off_rounded,
                              size: 56,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(l10n.placesError, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: refresh,
                              icon: const Icon(AppIcons.refresh_rounded),
                              label: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (detail == null) {
          return Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: PullToRefresh(
              onRefresh: refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  cover(
                    title: title,
                    background: ServiceHeroPlaceholder(
                      imageUrl: initialImageUrl,
                      heroTag: heroTag,
                    ),
                  ),
                  const SliverToBoxAdapter(child: _ProfileShimmer()),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          body: PullToRefresh(
            onRefresh: refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                cover(
                  title: title,
                  actions: [
                    _HeroFavorite(target: _favoriteTargetOf(detail)),
                    const SizedBox(width: 4),
                  ],
                  background: ServiceHero(
                    detail: detail,
                    images: state.images,
                    heroTag: heroTag,
                    fallbackUrl: initialImageUrl,
                  ),
                ),
                // The white sheet rises over the bottom of the hero, so its
                // rounded top corners sit on the picture.
                SliverToBoxAdapter(
                  child: FadeSlideIn(
                    offset: 24,
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                        ),
                        child: CenteredContent(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                            child: _DetailBody(detail: detail),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _DetailTab {
  overview,
  phones,
  social,
  contact,
  photos,
  menu,
  nearby,
  reviews,
}

class _DetailBody extends StatefulWidget {
  const _DetailBody({required this.detail});

  final ServiceDetail detail;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  _DetailTab _tab = _DetailTab.overview;

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final nearby = context.watch<ServiceNearbyCubit>().state;
    // A tab only appears when the service has something to put in it.
    final hasOverview =
        detail.workingHours.isNotEmpty ||
        (detail.description?.trim().isNotEmpty ?? false) ||
        detail.amenities.isNotEmpty;
    final hasNearby =
        nearby.status != ServiceNearbyStatus.ready ||
        nearby.services.isNotEmpty;
    final tabs = <_DetailTab>[
      if (hasOverview) _DetailTab.overview,
      if (_ContactSection.hasLines(detail, _ContactKind.phones))
        _DetailTab.phones,
      if (_ContactSection.hasLines(detail, _ContactKind.social))
        _DetailTab.social,
      if (_ContactSection.hasLines(detail, _ContactKind.other))
        _DetailTab.contact,
      if (detail.imagesCount > 0) _DetailTab.photos,
      if (detail.productsCount > 0) _DetailTab.menu,
      if (hasNearby) _DetailTab.nearby,
      _DetailTab.reviews,
    ];
    final selected = tabs.contains(_tab) ? _tab : tabs.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeadingCard(detail: detail),
        const SizedBox(height: 16),
        _QuickActions(detail: detail),
        const SizedBox(height: 20),
        _SectionGrid(
          tabs: tabs,
          selected: selected,
          onSelected: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey(selected),
            child: _sectionBody(context, selected),
          ),
        ),
      ],
    );
  }

  Widget _sectionBody(BuildContext context, _DetailTab tab) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = widget.detail;

    return switch (tab) {
      _DetailTab.overview => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (detail.workingHours.isNotEmpty) ...[
            ServiceSectionHeader(
              icon: AppIcons.access_time_rounded,
              title: l10n.sectionHours,
            ),
            const SizedBox(height: 10),
            _HoursCard(days: detail.workingHours),
            const SizedBox(height: 24),
          ],
          if (detail.description != null) ...[
            ServiceSectionHeader(
              icon: AppIcons.info_outline_rounded,
              title: l10n.sectionAbout,
            ),
            const SizedBox(height: 8),
            Text(
              detail.description!,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 24),
          ],
          if (detail.amenities.isNotEmpty)
            ServiceAmenitiesGrid(amenities: detail.amenities),
        ],
      ),
      _DetailTab.phones => _ContactSection(
        kind: _ContactKind.phones,
        detail: detail,
      ),
      _DetailTab.social => _ContactSection(
        kind: _ContactKind.social,
        detail: detail,
      ),
      _DetailTab.contact => _ContactSection(
        kind: _ContactKind.other,
        detail: detail,
      ),
      _DetailTab.photos => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServiceSectionHeader(
            icon: AppIcons.photo_library_outlined,
            title: l10n.sectionPhotos,
            trailing: detail.imagesCount > 0
                ? Text(
                    l10n.photosCount(detail.imagesCount),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          const ServiceGalleryStrip(),
        ],
      ),
      _DetailTab.menu => const ServiceMenuSection(),
      _DetailTab.nearby => const ServiceNearbySection(),
      _DetailTab.reviews => ServiceReviewsSection(slug: detail.slug),
    };
  }
}

/// The grid of section tiles; picking one shows its content underneath.
class _SectionGrid extends StatelessWidget {
  const _SectionGrid({
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<_DetailTab> tabs;
  final _DetailTab selected;
  final ValueChanged<_DetailTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 3 : 2;
        const spacing = 8.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tab in tabs)
              SizedBox(
                width: width,
                height: 54,
                child: _SectionTile(
                  tab: tab,
                  selected: tab == selected,
                  onTap: () => onSelected(tab),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _DetailTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;

    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('service-tab-${tab.name}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(_icon(tab), size: 19, color: foreground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _label(l10n, tab),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _icon(_DetailTab tab) => switch (tab) {
    _DetailTab.overview => AppIcons.info_outline_rounded,
    _DetailTab.phones => AppIcons.call_rounded,
    _DetailTab.social => AppIcons.group_rounded,
    _DetailTab.contact => AppIcons.contact_phone_outlined,
    _DetailTab.photos => AppIcons.photo_library_outlined,
    _DetailTab.menu => AppIcons.restaurant_menu_rounded,
    _DetailTab.nearby => AppIcons.near_me_rounded,
    _DetailTab.reviews => AppIcons.star_rounded,
  };

  static String _label(AppLocalizations l10n, _DetailTab tab) => switch (tab) {
    _DetailTab.overview => l10n.tabOverview,
    _DetailTab.phones => l10n.sectionPhones,
    _DetailTab.social => l10n.sectionSocial,
    _DetailTab.contact => l10n.tabContact,
    _DetailTab.photos => l10n.sectionPhotos,
    _DetailTab.menu => l10n.sectionMenu,
    _DetailTab.nearby => l10n.sectionNearby,
    _DetailTab.reviews => l10n.sectionReviews,
  };
}

class _HeadingCard extends StatelessWidget {
  const _HeadingCard({required this.detail});

  final ServiceDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grouping = [
      detail.categoryName,
      detail.regionName,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' · ');
    final distance = detail.distanceText;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: ServicePhoto(
                      url: detail.mainImage,
                      icon: AppIcons.storefront_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (grouping.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          grouping,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (detail.rating > 0) ...[
                  ServiceStars(rating: detail.rating, size: 18),
                  Text(
                    detail.rating.toStringAsFixed(1),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.reviewsCount(detail.reviewsCount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (distance != null)
                  _Badge(
                    icon: AppIcons.near_me_rounded,
                    text: distance,
                    background: scheme.secondaryContainer,
                    foreground: scheme.onSecondaryContainer,
                  ),
                if (detail.isOpenNow != null)
                  _Badge(
                    icon: detail.isOpenNow!
                        ? AppIcons.schedule_rounded
                        : AppIcons.lock_clock_rounded,
                    text: detail.isOpenNow!
                        ? l10n.statusOpenNow
                        : l10n.statusClosed,
                    background: detail.isOpenNow!
                        ? const Color(0xFF1B8A5A).withValues(alpha: 0.12)
                        : scheme.errorContainer,
                    foreground: detail.isOpenNow!
                        ? const Color(0xFF1B8A5A)
                        : scheme.onErrorContainer,
                  ),
              ],
            ),
            if (detail.address != null) ...[
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('service-address-location'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => _openServiceLocation(context, detail),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        AppIcons.location_on_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          detail.address!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        AppIcons.directions_rounded,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (detail.visitsCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                l10n.visitsCount(detail.visitsCount),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The heart toggles by slug; the record carries everything else.
ServiceSummary _favoriteTargetOf(ServiceDetail detail) => ServiceSummary(
  id: detail.id,
  name: detail.name,
  slug: detail.slug,
  categoryName: detail.categoryName,
  regionName: detail.regionName,
  address: detail.address,
  rating: detail.rating,
  reviewsCount: detail.reviewsCount,
  isFavorited: detail.isFavorited,
  distanceText: detail.distanceText,
  imageUrl: detail.mainImage,
);

/// The favorite control over the hero, seated on a white disc so the heart
/// stays legible on any picture.
class _HeroFavorite extends StatelessWidget {
  const _HeroFavorite({required this.target});

  final ServiceSummary target;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: FavoriteButton(service: target),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.detail});

  final ServiceDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = detail.phone;
    final website = detail.website;
    final canOpenLocation =
        _serviceLocationUri(detail) != null ||
        _serviceLocationFallbackUri(detail) != null;

    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: AppIcons.support_agent_rounded,
            label: l10n.chatWithService,
            onTap: () => _startChat(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: AppIcons.call_rounded,
            label: l10n.call,
            onTap: phone == null
                ? null
                : () => _launch(context, Uri(scheme: 'tel', path: phone)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: AppIcons.directions_rounded,
            label: l10n.directions,
            onTap: canOpenLocation
                ? () => _openServiceLocation(context, detail)
                : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: AppIcons.public_rounded,
            label: l10n.visitWebsite,
            onTap: website == null
                ? null
                : () => _launch(context, _httpUri(website)),
          ),
        ),
      ],
    );
  }

  /// Opens (or re-opens) the chat room with this service and walks into it.
  Future<void> _startChat(BuildContext context) async {
    if (context.read<TokenCubit>().state == null) {
      context.push('/login');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final started = await getIt<StartServiceChat>()(
      StartServiceChatParams(serviceId: detail.id),
    );
    final startError = started.fold<Failure?>(
      (failure) => failure,
      (_) => null,
    );
    if (startError != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(startError.message)));
      return;
    }

    // "start" returns no room id, so read the list and find the one it opened.
    final page = await getIt<GetServiceChatConversations>()(
      const ServiceChatConversationsParams(page: 1),
    );
    final conversation = page.fold<ServiceChatConversation?>((_) => null, (
      result,
    ) {
      for (final room in result.conversations) {
        if (room.serviceId == detail.id) return room;
      }
      return null;
    });

    if (!context.mounted) return;
    if (conversation == null) {
      context.push('/service-chat');
      return;
    }
    context.push(
      '/service-chat/${conversation.id}',
      extra: ServiceChatRouteArgs(
        id: conversation.id,
        title: detail.name,
        slug: detail.slug,
      ),
    );
  }

}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final foreground = enabled
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45);

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: foreground),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which lines of a service's contacts a section shows.
enum _ContactKind { phones, social, other }

/// The service's contact lines, split into their own sections: the numbers
/// under "Phone numbers", the social links under "Social media", and the rest
/// (email, website, address) under "Contact & location".
class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.kind, required this.detail});

  final _ContactKind kind;
  final ServiceDetail detail;

  static const _order = [
    'phone',
    'whatsapp',
    'telegram',
    'instagram',
    'facebook',
    'email',
    'website',
  ];

  /// Platforms that belong under the social heading, whatever else arrives.
  static const _socialTypes = {
    'whatsapp',
    'telegram',
    'instagram',
    'facebook',
    'twitter',
    'x',
    'tiktok',
    'snapchat',
    'youtube',
    'linkedin',
  };

  /// Whether this section would show at least one line, so the page only
  /// offers a tab for a part the service actually filled.
  static bool hasLines(ServiceDetail detail, _ContactKind kind) {
    for (final group in detail.contacts) {
      if (!_belongsTo(group.type, kind)) continue;
      if (group.values.any((value) => value.value.trim().isNotEmpty)) {
        return true;
      }
    }
    return kind == _ContactKind.other &&
        (detail.address?.trim().isNotEmpty ?? false);
  }

  static bool _belongsTo(String type, _ContactKind kind) {
    final key = type.toLowerCase();
    return switch (kind) {
      _ContactKind.phones => key == 'phone',
      _ContactKind.social => _socialTypes.contains(key),
      _ContactKind.other => key != 'phone' && !_socialTypes.contains(key),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[];

    final groups =
        [...detail.contacts.where((group) => _belongsTo(group.type, kind))]
          ..sort((a, b) {
            final aRank = _order.indexOf(a.type);
            final bRank = _order.indexOf(b.type);
            final ai = aRank < 0 ? _order.length : aRank;
            final bi = bRank < 0 ? _order.length : bRank;
            return ai.compareTo(bi);
          });

    for (final group in groups) {
      for (final value in group.values) {
        final text = value.value.trim();
        if (text.isEmpty) continue;
        rows.add(
          _ContactRow(
            icon: _iconFor(group.type),
            label: group.label,
            value: text,
            onTap: () => _openContact(context, group.type, text),
          ),
        );
      }
    }

    if (kind == _ContactKind.other && detail.address != null) {
      final address = detail.address!.trim();
      if (address.isNotEmpty) {
        rows.add(
          _ContactRow(
            icon: AppIcons.location_on_outlined,
            label: l10n.labelAddress,
            value: address,
            onTap: () => _openServiceLocation(context, detail),
          ),
        );
      }
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    final (icon, title) = switch (kind) {
      _ContactKind.phones => (AppIcons.call_rounded, l10n.sectionPhones),
      _ContactKind.social => (AppIcons.group_rounded, l10n.sectionSocial),
      _ContactKind.other => (
        AppIcons.contact_phone_outlined,
        l10n.sectionContact,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServiceSectionHeader(icon: icon, title: title),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  static IconData _iconFor(String type) => switch (type) {
    'phone' => AppIcons.call_rounded,
    'email' => AppIcons.email_outlined,
    'website' => AppIcons.public_rounded,
    'instagram' => AppIcons.photo_camera_outlined,
    'facebook' => AppIcons.facebook_rounded,
    'telegram' => AppIcons.send_outlined,
    'whatsapp' => AppIcons.chat_bubble_outline_rounded,
    _ => AppIcons.link_rounded,
  };
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.chevron_right_rounded,
              size: 20,
              color: scheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursCard extends StatelessWidget {
  const _HoursCard({required this.days});

  final List<ServiceWorkingDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            for (var index = 0; index < days.length; index++) ...[
              if (index > 0)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        days[index].day,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _range(l10n, days[index]),
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: days[index].isClosed
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _range(AppLocalizations l10n, ServiceWorkingDay day) {
    if (day.isClosed) return l10n.statusClosed;
    final open = _shortTime(day.openTime);
    final close = _shortTime(day.closeTime);
    if (open == null || close == null) return l10n.valueUnknown;
    return '$open – $close';
  }

  static String? _shortTime(String? value) {
    if (value == null || value.isEmpty) return null;
    final parts = value.split(':');
    if (parts.length < 2) return value;
    return '${parts[0]}:${parts[1]}';
  }
}

class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          ShimmerBox(height: 200, borderRadius: 20),
          SizedBox(height: 16),
          ShimmerBox(height: 24, width: 180, borderRadius: 8),
          SizedBox(height: 10),
          ShimmerBox(height: 16, borderRadius: 6),
          SizedBox(height: 10),
          ShimmerBox(height: 16, width: 240, borderRadius: 6),
          SizedBox(height: 20),
          ShimmerBox(height: 64, borderRadius: 14),
          SizedBox(height: 20),
          ShimmerBox(height: 120, borderRadius: 16),
        ],
      ),
    );
  }
}

Uri? _serviceLocationUri(ServiceDetail detail) {
  final maps = detail.mapsUrl;
  if (maps != null && maps.trim().isNotEmpty) {
    final parsed = Uri.tryParse(maps.trim());
    if (parsed != null) return parsed;
  }
  final lat = detail.lat;
  final lng = detail.lng;
  if (lat == null || lng == null) return null;
  return Uri.parse('geo:$lat,$lng?q=${Uri.encodeComponent(detail.name)}');
}

Uri? _serviceLocationFallbackUri(ServiceDetail detail) {
  final lat = detail.lat;
  final lng = detail.lng;
  if (lat != null && lng != null) {
    return Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
  }
  final address = detail.address?.trim();
  if (address != null && address.isNotEmpty) {
    return Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
  }
  return null;
}

Future<void> _openServiceLocation(BuildContext context, ServiceDetail detail) {
  final uri =
      _serviceLocationUri(detail) ?? _serviceLocationFallbackUri(detail);
  if (uri == null) return Future<void>.value();
  final fallback = _serviceLocationUri(detail) != null
      ? _serviceLocationFallbackUri(detail)
      : null;
  return _launch(context, uri, fallback: fallback);
}

Future<void> _launch(BuildContext context, Uri uri, {Uri? fallback}) async {
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched && fallback != null) {
    try {
      launched = await launchUrl(
        fallback,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }
  }
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).unsupportedAction)),
    );
  }
}

void _openContact(BuildContext context, String type, String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return;

  final uri = switch (type) {
    'phone' => Uri(scheme: 'tel', path: trimmed),
    'email' => Uri(scheme: 'mailto', path: trimmed),
    'whatsapp' => Uri.parse(
      'https://wa.me/${trimmed.replaceAll(RegExp(r'[^0-9]'), '')}',
    ),
    'telegram' => _telegramUri(trimmed),
    _ => _httpUri(trimmed),
  };
  _launch(context, uri, fallback: _httpUri(trimmed));
}

Uri _telegramUri(String value) {
  if (_isHttp(value)) return Uri.parse(value);
  if (value.startsWith('@')) {
    return Uri.parse('https://t.me/${value.substring(1)}');
  }
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  return Uri.parse('https://t.me/+$digits');
}

Uri _httpUri(String value) {
  if (_isHttp(value)) return Uri.parse(value);
  return Uri.parse('https://$value');
}

bool _isHttp(String value) =>
    value.startsWith('http://') || value.startsWith('https://');
