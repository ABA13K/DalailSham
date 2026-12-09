import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/distance_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/place.dart';
import 'category_info.dart';
import 'company_profile.dart';
import 'place_logo_mark.dart';

/// Cover banner of a business profile: logo, name and the listing's own facts.
class PlaceProfileHero extends StatelessWidget {
  const PlaceProfileHero({
    super.key,
    required this.place,
    required this.status,
    required this.hasStory,
    required this.onAvatarTap,
  });

  final Place place;
  final OpeningStatus? status;
  final bool hasStory;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final gradient = CategoryInfo.gradient(place.category);
    final name = place.displayNameFor(localeCode);
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();
    final distance = place.distanceMeters;

    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          PositionedDirectional(
            top: -24,
            end: -28,
            child: Icon(
              CategoryInfo.icon(place.category),
              size: 220,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          PositionedDirectional(
            bottom: -30,
            start: -24,
            child: Icon(
              CategoryInfo.icon(place.category),
              size: 130,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          // A soft bottom scrim keeps the name and chips readable on any photo
          // or gradient.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0x1A000000),
                    Color(0x66000000),
                  ],
                  stops: [0.35, 0.62, 1.0],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              20,
              kToolbarHeight + MediaQuery.paddingOf(context).top + 8,
              20,
              24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: const ValueKey('profile-avatar'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onAvatarTap,
                  child: Semantics(
                    button: true,
                    label: l10n.profilePhoto,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: hasStory ? 0.95 : 0.45,
                          ),
                          width: hasStory ? 2.5 : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: PlaceLogoMark(
                        initial: initial,
                        gradient: gradient,
                        icon: CategoryInfo.icon(place.category),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _ProfileChip(
                      icon: CategoryInfo.icon(place.category),
                      label: CategoryInfo.label(l10n, place.category),
                    ),
                    if (status != null) _StatusChip(status: status!),
                    if (distance != null)
                      _ProfileChip(
                        icon: AppIcons.near_me_rounded,
                        label: formatDistance(l10n, distance),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final OpeningStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (label, dotColor, bgColor) = switch (status) {
      OpeningStatus.open => (
        l10n.statusOpenNow,
        const Color(0xFF6EE7A8),
        const Color(0xFF1B8F5A),
      ),
      OpeningStatus.open24 => (
        l10n.statusOpen24,
        const Color(0xFF6EE7A8),
        const Color(0xFF1B8F5A),
      ),
      OpeningStatus.closed => (
        l10n.statusClosed,
        const Color(0xFFFFA8A0),
        const Color(0xFFB84A42),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
