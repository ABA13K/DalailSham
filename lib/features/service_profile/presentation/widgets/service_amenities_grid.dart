import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'service_profile_shared.dart';

/// The service's amenities as a four-column, two-row grid of light-blue tiles.
///
/// Only the first eight amenities are shown; the rest are dropped rather than
/// growing the grid into a third row the design does not have.
class ServiceAmenitiesGrid extends StatelessWidget {
  const ServiceAmenitiesGrid({super.key, required this.amenities});

  final List<String> amenities;

  static const int _columns = 4;
  static const int _slots = 8;

  @override
  Widget build(BuildContext context) {
    if (amenities.isEmpty) return const SizedBox.shrink();
    final shown = amenities.take(_slots).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServiceSectionHeader(
          icon: AppIcons.auto_awesome_outlined,
          title: AppLocalizations.of(context).sectionAmenities,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: shown.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columns,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, index) => _AmenityTile(label: shown[index]),
        ),
      ],
    );
  }
}

class _AmenityTile extends StatelessWidget {
  const _AmenityTile({required this.label});

  final String label;

  static const Color _background = Color(0xFFE8F1FB);
  static const Color _foreground = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(amenityIcon(label), size: 24, color: _foreground),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: _foreground,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Maps an amenity label (Arabic or English) to an icon. Unknown labels fall
/// back to a neutral check so no amenity is ever dropped.
IconData amenityIcon(String label) {
  final text = label.toLowerCase();
  bool has(String needle) => text.contains(needle);

  if (has('wifi') || has('wi-fi') || has('واي') || has('انترنت')) {
    return AppIcons.wifi_rounded;
  }
  if (has('pool') || has('مسبح')) return AppIcons.pool_rounded;
  if (has('gym') ||
      has('fitness') ||
      has('رياض') ||
      has('جيم') ||
      has('نادي')) {
    return AppIcons.fitness_center_rounded;
  }
  if (has('spa') || has('سبا') || has('مساج')) return AppIcons.spa_rounded;
  if (has('bar') || has('بار')) return AppIcons.local_bar_rounded;
  if (has('restaurant') || has('مطعم') || has('مأكول') || has('طعام')) {
    return AppIcons.restaurant_rounded;
  }
  if (has('parking') || has('مواقف') || has('سيارات')) {
    return AppIcons.local_parking_rounded;
  }
  if (has('air') || has('ac') || has('تكييف') || has('مكيف')) {
    return AppIcons.ac_unit_rounded;
  }
  if (has('breakfast') || has('فطور') || has('إفطار')) {
    return AppIcons.free_breakfast_rounded;
  }
  if (has('pet') || has('حيوان')) return AppIcons.pets_rounded;
  if (has('smok') || has('تدخين')) return AppIcons.smoking_rooms_rounded;
  if (has('wheel') || has('كرسي') || has('إعاق')) {
    return AppIcons.accessible_rounded;
  }
  if (has('laundry') || has('غسيل') || has('غسالة')) {
    return AppIcons.local_laundry_service_rounded;
  }
  if (has('tv') || has('تلفاز') || has('تلفزيون')) return AppIcons.tv_rounded;
  if (has('beach') || has('شاطئ') || has('بحر')) {
    return AppIcons.beach_access_rounded;
  }
  if (has('reception') || has('استقبال') || has('24')) {
    return AppIcons.support_agent_rounded;
  }
  return AppIcons.check_circle_outline_rounded;
}
