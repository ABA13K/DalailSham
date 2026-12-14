import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/categories_cubit.dart';

/// Horizontally scrolling showcase of the home categories: circular icon tiles.
/// Each tile narrows the list under it to that category; the "all" tile lifts
/// the filter back to the whole city.
class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.selectedId,
    required this.onSelect,
  });

  /// The pressed category, or null while the list holds every place nearby.
  final int? selectedId;
  final ValueChanged<int?> onSelect;

  static const double cardWidth = 80;
  static const double cardHeight = 102;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is CategoriesInitial || state is CategoriesLoading) {
          return const _RailShimmer();
        }
        if (state is! CategoriesReady || state.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        final categories = state.categories;

        return Padding(
          padding: const EdgeInsetsDirectional.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.mainCategories,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('categories-see-all'),
                      onPressed: () => context.push('/categories'),
                      child: Text(l10n.seeAll),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: cardHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return SizedBox(
                        width: cardWidth,
                        child: _CategoryCard(
                          key: const ValueKey('category-pill-all'),
                          label: l10n.categoryAll,
                          icon: AppIcons.apps_rounded,
                          selected: selectedId == null,
                          onTap: () => onSelect(null),
                        ),
                      );
                    }
                    final category = categories[index - 1];
                    return SizedBox(
                      width: cardWidth,
                      child: _CategoryCard(
                        key: ValueKey('category-pill-${category.id}'),
                        label: category.name,
                        icon: _iconFor(category.name),
                        imageUrl: category.imageUrl,
                        selected: selectedId == category.id,
                        onTap: () => onSelect(
                          selectedId == category.id ? null : category.id,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The listing carries no icon, so the shape is read out of the section name in
/// either language; anything unrecognised keeps the generic storefront.
IconData _iconFor(String name) {
  final needle = name.toLowerCase();
  bool matches(List<String> words) => words.any(needle.contains);

  if (matches(['cafe', 'coffee', 'كوفي', 'مقه', 'قهوة'])) {
    return AppIcons.local_cafe_rounded;
  }
  if (matches([
    'restaurant',
    'grill',
    'shawarma',
    'food',
    'مطع',
    'شاورما',
    'مشوي',
    'مأكول',
  ])) {
    return AppIcons.restaurant_rounded;
  }
  if (matches([
    'pharmac',
    'hospital',
    'clinic',
    'medical',
    'health',
    'صيد',
    'مشف',
    'عياد',
    'صحة',
    'طبي',
  ])) {
    return AppIcons.local_hospital_rounded;
  }
  if (matches(['hotel', 'hostel', 'فند', 'شقق'])) {
    return AppIcons.hotel_rounded;
  }
  if (matches(['fuel', 'petrol', 'gas', 'وقود', 'بنزين', 'محط'])) {
    return AppIcons.local_gas_station_rounded;
  }
  if (matches(['bank', 'money', 'بنك', 'بنوك', 'صراف', 'حوال'])) {
    return AppIcons.account_balance_rounded;
  }
  if (matches([
    'attract',
    'landmark',
    'tourism',
    'museum',
    'park',
    'معالم',
    'معلم',
    'سياح',
    'متحف',
    'حدي',
    'قلعة',
  ])) {
    return AppIcons.park_rounded;
  }
  if (matches([
    'shop',
    'market',
    'store',
    'mall',
    'fashion',
    'سوق',
    'متجر',
    'تسوق',
    'أزياء',
    'مول',
  ])) {
    return AppIcons.shopping_bag_rounded;
  }
  return AppIcons.storefront_rounded;
}

/// One circular tile with its label under it: the category image when there is
/// one, or its icon on a brand circle otherwise.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.imageUrl,
  });

  final String label;
  final IconData icon;
  final String? imageUrl;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final iconColor = selected ? scheme.onPrimary : scheme.primary;
    final fallbackIcon = Icon(icon, size: 30, color: iconColor);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? scheme.primary
                    : scheme.primaryContainer.withValues(alpha: 0.55),
                border: Border.all(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: ClipOval(
                child: imageUrl == null
                    ? fallbackIcon
                    : AppNetworkImage(
                        url: imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: fallbackIcon,
                        fallback: fallbackIcon,
                      ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailShimmer extends StatelessWidget {
  const _RailShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
            child: Row(
              children: [
                ShimmerBox(width: 150, height: 18, borderRadius: 6),
                Spacer(),
                ShimmerBox(width: 56, height: 16, borderRadius: 6),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: CategoryRail.cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => SizedBox(
                width: CategoryRail.cardWidth,
                child: const Column(
                  children: [
                    ShimmerBox(width: 64, height: 64, borderRadius: 32),
                    SizedBox(height: 6),
                    ShimmerBox(width: 48, height: 12, borderRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
