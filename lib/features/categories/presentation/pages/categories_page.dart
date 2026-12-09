import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/radial_reveal.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../services/domain/entities/service_scope.dart';
import '../../../services/presentation/pages/services_page.dart';
import '../../domain/entities/explore_category.dart';
import '../../domain/usecases/get_category_page.dart';
import '../cubit/all_categories_cubit.dart';
import '../widgets/explore_category_card.dart';

/// Full list of categories, searchable and switchable between a grid and a
/// list. The search narrows what is already loaded, client-side.
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _grid = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (_) => AllCategoriesCubit(getIt<GetCategoryPage>())..load(locale),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.exploreCategories,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              key: const ValueKey('categories-view-toggle'),
              tooltip: _grid ? l10n.iconBrowserList : l10n.iconBrowserGrid,
              icon: Icon(
                _grid ? AppIcons.list_rounded : AppIcons.grid_view_rounded,
              ),
              onPressed: () => setState(() => _grid = !_grid),
            ),
          ],
        ),
        body: CenteredContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('categories-search'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchCategoriesHint,
                    prefixIcon: const Icon(AppIcons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('categories-search-clear'),
                            icon: const Icon(AppIcons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                  onChanged: (value) => setState(() => _query = value.trim()),
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) => PullToRefresh(
                    onRefresh: () =>
                        context.read<AllCategoriesCubit>().load(locale),
                    child: BlocBuilder<
                      AllCategoriesCubit,
                      AllCategoriesState
                    >(
                    builder: (context, state) {
                      switch (state.status) {
                        case AllCategoriesStatus.initial:
                        case AllCategoriesStatus.loading:
                          return const _CategoriesShimmer();
                        case AllCategoriesStatus.failure:
                          return FillViewport(
                            child: _CategoriesMessage(
                              icon: AppIcons.cloud_off_rounded,
                              message: l10n.placesError,
                              action: FilledButton.icon(
                                onPressed: () => context
                                    .read<AllCategoriesCubit>()
                                    .load(locale),
                                icon: const Icon(AppIcons.refresh_rounded),
                                label: Text(l10n.retry),
                              ),
                            ),
                          );
                        case AllCategoriesStatus.ready:
                          if (state.categories.isEmpty) {
                            return FillViewport(
                              child: _CategoriesMessage(
                                icon: AppIcons.category_outlined,
                                message: l10n.categoriesEmpty,
                              ),
                            );
                          }
                          final needle = _query.toLowerCase();
                          final visible = needle.isEmpty
                              ? state.categories
                              : state.categories
                                    .where(
                                      (category) => category.name
                                          .toLowerCase()
                                          .contains(needle),
                                    )
                                    .toList();
                          if (visible.isEmpty) {
                            return FillViewport(
                              child: _CategoriesMessage(
                                icon: AppIcons.search_off_rounded,
                                message: l10n.searchEmpty,
                              ),
                            );
                          }
                          return _grid
                              ? _CategoriesGrid(
                                  state: state,
                                  categories: visible,
                                )
                              : _CategoriesList(
                                  state: state,
                                  categories: visible,
                                );
                      }
                    },
                  ),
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

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({required this.state, required this.categories});

  final AllCategoriesState state;
  final List<ExploreCategory> categories;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 150,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) =>
                ExploreCategoryCard(category: categories[index]),
          ),
        ),
        if (state.hasMore)
          _LoadMore(
            isLoading: state.isLoadingMore,
            onPressed: () => context.read<AllCategoriesCubit>().loadMore(),
          ),
      ],
    );
  }
}

class _CategoriesList extends StatelessWidget {
  const _CategoriesList({required this.state, required this.categories});

  final AllCategoriesState state;
  final List<ExploreCategory> categories;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverList.separated(
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) =>
                _CategoryListItem(category: categories[index]),
          ),
        ),
        if (state.hasMore)
          _LoadMore(
            isLoading: state.isLoadingMore,
            onPressed: () => context.read<AllCategoriesCubit>().loadMore(),
          ),
      ],
    );
  }
}

class _CategoryListItem extends StatelessWidget {
  const _CategoryListItem({required this.category});

  final ExploreCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageUrl = category.imageUrl;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push(
          '/services',
          extra: ServicesRouteArgs(
            scope: ServiceScope.category,
            id: category.id,
            title: category.name,
            origin: revealOriginOf(context),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: imageUrl == null
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [scheme.primary, scheme.primaryContainer],
                            ),
                          ),
                          child: Icon(
                            AppIcons.category_rounded,
                            size: 22,
                            color: scheme.onPrimary.withValues(alpha: 0.8),
                          ),
                        )
                      : Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => DecoratedBox(
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                            ),
                            child: Icon(
                              AppIcons.category_rounded,
                              size: 22,
                              color: scheme.outline,
                            ),
                          ),
                          loadingBuilder: (context, child, progress) =>
                              progress == null
                              ? child
                              : const SizedBox.shrink(),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (category.tagline != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        category.tagline!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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
      ),
    );
  }
}

class _LoadMore extends StatelessWidget {
  const _LoadMore({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: FilledButton.tonal(
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.loadMore),
        ),
      ),
    );
  }
}

class _CategoriesShimmer extends StatelessWidget {
  const _CategoriesShimmer();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 150,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: 6,
            itemBuilder: (_, _) => const ShimmerBox(borderRadius: 18),
          ),
        ),
      ],
    );
  }
}

class _CategoriesMessage extends StatelessWidget {
  const _CategoriesMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
