import 'package:flutter/material.dart';

import '../../../../core/widgets/precache_image_url.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/service_summary.dart';
import '../service_photo_tag.dart';
import 'service_card.dart';

/// The scrolling results of a services listing, with the button that asks for
/// the page after them.
class ServicesResultList extends StatelessWidget {
  const ServicesResultList({
    super.key,
    required this.services,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    this.heroSurface = 'list',
  });

  final List<ServiceSummary> services;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  /// Names this list's hero tags, so two screens that stay alive together (the
  /// feed and the favorites, say) never give one route the same tag twice.
  final String heroSurface;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // The pictures of the whole page are warmed at once, so a card can be
        // opened the moment it is seen and its photo still flies without a
        // blank frame.
        SliverToBoxAdapter(
          child: PrecacheImages(urls: services.map((service) => service.imageUrl)),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l10n.servicesCount(services.length),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverList.builder(
            itemCount: services.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ServiceCard(
                service: services[index],
                // The row number is part of the tag, so the same service
                // appearing twice in one list still has unique tags.
                heroTag: servicePhotoTag(
                  services[index].slug,
                  surface: '$heroSurface-$index',
                ),
              ),
            ),
          ),
        ),
        if (hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: FilledButton.tonal(
                onPressed: isLoadingMore ? null : onLoadMore,
                child: isLoadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.loadMore),
              ),
            ),
          ),
      ],
    );
  }
}

/// The cards that stand in for results that have not arrived yet.
class ServicesShimmer extends StatelessWidget {
  const ServicesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const ShimmerBox(height: 84, borderRadius: 12),
    );
  }
}

/// A line of text that replaces the list, with the action that follows it.
class ServicesMessage extends StatelessWidget {
  const ServicesMessage({
    super.key,
    required this.icon,
    required this.message,
    this.hint,
    this.action,
  });

  final IconData icon;
  final String message;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (hint != null) ...[
              const SizedBox(height: 6),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
