import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/widgets/radial_reveal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../services/domain/entities/service_scope.dart';
import '../../../services/presentation/pages/services_page.dart';
import '../../domain/entities/region.dart';

/// Rectangular region card matching the "المناطق" home design:
/// image background, top rating pill + heart button, and bottom location pin + name.
class RegionCard extends StatelessWidget {
  const RegionCard({super.key, required this.region});

  final Region region;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageUrl = region.imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(
            '/services',
            extra: ServicesRouteArgs(
              scope: ServiceScope.region,
              id: region.id,
              title: region.name,
              origin: revealOriginOf(context),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fallback gradient & icon when image is missing/loading
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [scheme.tertiary, scheme.primaryContainer],
                  ),
                ),
                child: Center(
                  child: Icon(
                    AppIcons.location_city_rounded,
                    size: 40,
                    color: scheme.onPrimary.withValues(alpha: 0.6),
                  ),
                ),
              ),
              if (imageUrl != null)
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const SizedBox.shrink(),
                ),

              // Bottom dark gradient for text readability
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xBD000000)],
                    stops: [0.42, 1.0],
                  ),
                ),
              ),

              // Bottom row: Location pin + Region name (Right-aligned in RTL)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      AppIcons.location_on_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        region.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
