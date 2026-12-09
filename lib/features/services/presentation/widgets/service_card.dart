import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/entities/service_summary.dart';
import '../open_service_profile.dart';
import '../service_distance.dart';

/// Row summarizing one service inside a category, region or favorites listing.
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, this.heroTag});

  final ServiceSummary service;

  /// The tag this card's picture flies under. A list passes a unique one per
  /// row, so a service listed twice cannot give one route two equal tags.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final imageUrl = service.imageUrl;
    final distance = serviceDistanceLabel(l10n, service);
    final rating = service.rating.toStringAsFixed(1);
    final grouping = service.regionName ?? service.categoryName;
    // Only lists that hand over a unique tag animate; a bare card does not
    // risk two equal tags in one route.
    final tag = heroTag;

    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primaryContainer],
        ),
      ),
      child: Center(
        child: Icon(
          AppIcons.storefront_rounded,
          size: 34,
          color: scheme.onPrimary.withValues(alpha: 0.9),
        ),
      ),
    );

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: scheme.surfaceContainerHigh,
        child: imageUrl == null
            ? placeholder
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
                // The card keeps its colour while the photo arrives, so the
                // picture the hero flies is never a blank square.
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : placeholder,
              ),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openServiceProfile(context, service, heroTag: tag),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    height: 92,
                    // The picture flies into the profile cover when the card is
                    // opened; the heart stays on the card.
                    child: tag == null ? photo : Hero(tag: tag, child: photo),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    // The heart owns the card's corner, so the words stop short
                    // of it instead of running underneath.
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: 36,
                        top: 2,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (grouping != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              grouping,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (service.rating > 0)
                                Semantics(
                                  label: l10n.ratingSummary(
                                    rating,
                                    service.reviewsCount,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF3A2E12)
                                          : const Color(0xFFFFF8E1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          AppIcons.star_rounded,
                                          size: 15,
                                          color: Color(0xFFF59E0B),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          rating,
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: isDark
                                                    ? const Color(0xFFFCD34D)
                                                    : const Color(0xFF92400E),
                                              ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '(${service.reviewsCount})',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: isDark
                                                    ? const Color(0xFFFBBF24)
                                                    : const Color(0xFFB45309),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (distance != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primary.withValues(
                                      alpha: 0.07,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        AppIcons.near_me_rounded,
                                        size: 13,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        distance,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (service.address != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  AppIcons.location_on_outlined,
                                  size: 14,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    service.address!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
            // The heart sits in the card's corner, clear of the photo.
            PositionedDirectional(
              top: 4,
              end: 2,
              child: FavoriteButton(
                service: service,
                color: scheme.outline,
                activeColor: const Color(0xFFFF5252),
                iconSize: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
