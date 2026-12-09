import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The single vendor area: a dashboard of cards, one per vendor feature. Each
/// card opens that feature as its own screen.
class VendorPage extends StatelessWidget {
  const VendorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.vendorTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: CenteredContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _DashboardCard(
              key: const ValueKey('vendor-card-service'),
              icon: AppIcons.storefront_rounded,
              title: l10n.vendorServiceTitle,
              subtitle: l10n.vendorServiceIntro,
              onTap: () => context.push('/vendor/service'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-chats'),
              icon: AppIcons.support_agent_rounded,
              title: l10n.customerChatsTitle,
              subtitle: l10n.serviceChatsIntro,
              onTap: () => context.push('/vendor/service-chat'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-contacts'),
              icon: AppIcons.contact_page_rounded,
              title: l10n.vendorContactsTitle,
              subtitle: l10n.contactsIntro,
              onTap: () => context.push('/vendor/contacts'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-images'),
              icon: AppIcons.photo_library_rounded,
              title: l10n.vendorImagesTitle,
              subtitle: l10n.imagesIntro,
              onTap: () => context.push('/vendor/images'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-products'),
              icon: AppIcons.inventory_2_rounded,
              title: l10n.vendorProductsTitle,
              subtitle: l10n.productsIntro,
              onTap: () => context.push('/vendor/products'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-amenities'),
              icon: AppIcons.checkroom_rounded,
              title: l10n.vendorAmenitiesTitle,
              subtitle: l10n.amenitiesIntro,
              onTap: () => context.push('/vendor/amenities'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-hours'),
              icon: AppIcons.access_time_rounded,
              title: l10n.vendorWorkingHoursTitle,
              subtitle: l10n.vendorWorkingHoursIntro,
              onTap: () => context.push('/vendor/working-hours'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-events'),
              icon: AppIcons.emoji_events_rounded,
              title: l10n.vendorEventsTitle,
              subtitle: l10n.vendorEventsIntro,
              onTap: () => context.push('/vendor/events'),
            ),
            _DashboardCard(
              key: const ValueKey('vendor-card-story'),
              icon: AppIcons.auto_stories_rounded,
              title: l10n.vendorStoriesTitle,
              subtitle: l10n.storyWaitsForApproval,
              onTap: () => context.push('/vendor/story'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(AppIcons.chevron_right_rounded),
      ),
    );
  }
}
