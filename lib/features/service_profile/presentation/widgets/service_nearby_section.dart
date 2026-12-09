import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/animation/app_motion.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../../../services/presentation/open_service_profile.dart';
import '../../../services/presentation/service_distance.dart';
import '../../../services/presentation/service_photo_tag.dart';
import '../cubit/service_nearby_cubit.dart';
import 'service_profile_shared.dart';

/// The services around this one, nearest first when the app knows where the
/// reader is. Each card puts the picture on one side, the facts on the other,
/// and carries the rating and the heart over the picture.
class ServiceNearbySection extends StatelessWidget {
  const ServiceNearbySection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ServiceNearbyCubit, ServiceNearbyState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServiceSectionHeader(
            icon: AppIcons.place_outlined,
            title: l10n.sectionNearby,
            trailing:
                state.status == ServiceNearbyStatus.ready &&
                    state.services.isNotEmpty
                ? Text(
                    l10n.servicesCount(state.services.length),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          switch (state.status) {
            ServiceNearbyStatus.initial ||
            ServiceNearbyStatus.loading => const _NearbyShimmer(),
            ServiceNearbyStatus.failure => ServiceSectionMessage(
              icon: AppIcons.cloud_off_rounded,
              message: l10n.nearbyError,
              action: FilledButton.tonalIcon(
                onPressed: () => context.read<ServiceNearbyCubit>().retry(),
                icon: const Icon(AppIcons.refresh_rounded),
                label: Text(l10n.retry),
              ),
            ),
            ServiceNearbyStatus.ready =>
              state.services.isEmpty
                  ? ServiceSectionMessage(
                      icon: AppIcons.place_outlined,
                      message: l10n.nearbyEmpty,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var index = 0;
                          index < state.services.length;
                          index++
                        ) ...[
                          FadeSlideIn(
                            delay: AppMotion.stagger * (index % 8),
                            child: _NearbyCard(
                              service: state.services[index],
                              heroTag: servicePhotoTag(
                                state.services[index].slug,
                                surface: 'profile-nearby-$index',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (state.hasMore)
                          ServiceLoadMoreButton(
                            isLoading: state.isLoadingMore,
                            onPressed: () =>
                                context.read<ServiceNearbyCubit>().loadMore(),
                          ),
                      ],
                    ),
          },
        ],
      ),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.service, required this.heroTag});

  final ServiceSummary service;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final distance = serviceDistanceLabel(l10n, service);
    final grouping = service.regionName ?? service.categoryName;
    final tag = heroTag;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openServiceProfile(context, service, heroTag: tag),
        child: SizedBox(
          height: 112,
          // First child of a Row sits on the leading edge, so the picture
          // lands on the trailing (right in Arabic) side of the card.
          child: Row(
            children: [
              SizedBox(
                width: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (tag == null)
                      ServicePhoto(
                        url: service.imageUrl,
                        icon: AppIcons.storefront_rounded,
                      )
                    else
                      Hero(
                        tag: tag,
                        child: ServicePhoto(
                          url: service.imageUrl,
                          icon: AppIcons.storefront_rounded,
                        ),
                      ),
                    PositionedDirectional(
                      top: 4,
                      start: 4,
                      child: _CardHeart(service: service),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (grouping != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          grouping,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (service.rating > 0) ...[
                            ServiceStars(rating: service.rating, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              service.rating.toStringAsFixed(1),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (distance != null) _DistanceBadge(label: distance),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The heart inside a small white disc, so it stays visible over any picture.
class _CardHeart extends StatelessWidget {
  const _CardHeart({required this.service});

  final ServiceSummary service;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: FittedBox(
        fit: BoxFit.contain,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: FavoriteButton(service: service),
        ),
      ),
    );
  }
}

class _DistanceBadge extends StatelessWidget {
  const _DistanceBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NearbyShimmer extends StatelessWidget {
  const _NearbyShimmer();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ShimmerBox(height: 112, borderRadius: 12),
        SizedBox(height: 10),
        ShimmerBox(height: 112, borderRadius: 12),
      ],
    );
  }
}
