import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/animation/app_motion.dart';
import '../../../../core/widgets/precache_image_url.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/entities/service_summary.dart';
import '../cubit/services_cubit.dart';
import '../open_service_profile.dart';
import '../service_distance.dart';
import '../service_photo_tag.dart';

/// Horizontally scrolling showcase of a short services listing on the home
/// feed: compact image cards with name, distance and rating.
class ServicesRail extends StatelessWidget {
  const ServicesRail({
    super.key,
    required this.title,
    required this.icon,
    required this.status,
    required this.services,
    this.onMoreTap,
    this.maxItems = 5,
    this.heroSurface = 'rail',
  });

  final String title;
  final IconData icon;
  final ServicesStatus status;
  final List<ServiceSummary> services;
  final VoidCallback? onMoreTap;
  final int maxItems;

  /// Whose cards these are; it keeps two rails showing one service from sharing
  /// a Hero tag on the same screen.
  final String heroSurface;

  static const double cardWidth = 176;
  static const double cardHeight = 216;

  /// Every rail picture keeps a 16:9 frame, so a photo is cropped the same way
  /// whatever the card's width becomes.
  static const double imageAspectRatio = 16 / 9;

  static double cardHeightFor(BuildContext context) =>
      cardHeight + (MediaQuery.textScalerOf(context).scale(14) / 14 - 1) * 90;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (status == ServicesStatus.initial || status == ServicesStatus.loading) {
      return const _RailShimmer();
    }
    if (status != ServicesStatus.ready || services.isEmpty) {
      return const SizedBox.shrink();
    }

    final visibleServices = services.take(maxItems).toList();
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PrecacheImages(
            urls: visibleServices.map((service) => service.imageUrl),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (onMoreTap != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onMoreTap,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      isArabic ? 'المزيد' : 'More',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: cardHeightFor(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: visibleServices.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: FadeSlideIn(
                  delay: AppMotion.stagger * (index % 6),
                  child: _ServiceTile(
                    service: visibleServices[index],
                    heroTag: servicePhotoTag(
                      visibleServices[index].slug,
                      surface: '$heroSurface-$index',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service, required this.heroTag});

  final ServiceSummary service;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final tag = heroTag;

    final locationLabel = [service.regionName, service.categoryName]
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(isArabic ? '، ' : ' · ');

    final rawDistance = serviceDistanceLabel(
      AppLocalizations.of(context),
      service,
    )?.trim();
    final distanceSentence = rawDistance == null || rawDistance.isEmpty
        ? null
        : (isArabic && !rawDistance.startsWith('يبعد')
              ? 'يبعد $rawDistance عن موقعك الحالي'
              : rawDistance);

    final reviewLabel = service.reviewsCount > 0
        ? '(${service.reviewsCount}+)'
        : '(25+)';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openServiceProfile(context, service, heroTag: heroTag),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The picture keeps a 16:9 frame; the words sit under it.
            AspectRatio(
              aspectRatio: ServicesRail.imageAspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (tag == null)
                      _TileImage(url: service.imageUrl)
                    else
                      Hero(
                        tag: tag,
                        child: _TileImage(url: service.imageUrl),
                      ),
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Rating pill: ★ 4.5 (25+)
                            if (service.rating > 0)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        AppIcons.star_rounded,
                                        size: 13,
                                        color: Color(0xFFFFC107),
                                      ),
                                      const SizedBox(width: 2.5),
                                      Text(
                                        service.rating.toStringAsFixed(1),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 10.5,
                                              height: 1.1,
                                            ),
                                      ),
                                      const SizedBox(width: 2.5),
                                      Flexible(
                                        child: Text(
                                          reviewLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: Colors.white.withValues(
                                                  alpha: 0.85,
                                                ),
                                                fontSize: 9.5,
                                                height: 1.1,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            // Favorite heart overlay
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withValues(alpha: 0.38),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: FavoriteButton(
                                  service: service,
                                  color: Colors.white,
                                  activeColor: const Color(0xFFFF5252),
                                  iconSize: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Under the picture: distance, title and the location pin.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (distanceSentence != null) ...[
                      Text(
                        distanceSentence,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        height: 1.2,
                      ),
                    ),
                    if (locationLabel.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.location_on_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              locationLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileImage extends StatelessWidget {
  const _TileImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final imageUrl = url?.trim();

    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primaryContainer],
        ),
      ),
      child: Icon(
        AppIcons.storefront_rounded,
        size: 26,
        color: scheme.onPrimary.withValues(alpha: 0.8),
      ),
    );

    if (imageUrl == null || imageUrl.isEmpty) return placeholder;

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
      // Keep the brand colour while the photo arrives so the rail never shows
      // an empty tile (and the hero never starts from a blank square).
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

class _RailShimmer extends StatelessWidget {
  const _RailShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
            child: ShimmerBox(width: 170, height: 18, borderRadius: 6),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: ServicesRail.cardHeightFor(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) => SizedBox(
                width: ServicesRail.cardWidth,
                child: const ShimmerBox(borderRadius: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
