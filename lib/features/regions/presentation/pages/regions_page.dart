import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/region.dart';
import '../../domain/usecases/get_region_page.dart';
import '../cubit/all_regions_cubit.dart';
import '../widgets/region_card.dart';

/// Full list of regions, searchable by name and loaded page by page.
class RegionsPage extends StatefulWidget {
  const RegionsPage({super.key});

  @override
  State<RegionsPage> createState() => _RegionsPageState();
}

class _RegionsPageState extends State<RegionsPage> {
  final _searchController = TextEditingController();
  String _query = '';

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
      create: (_) => AllRegionsCubit(getIt<GetRegionPage>())..load(locale),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.exploreRegions,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: CenteredContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('regions-search'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchRegionsHint,
                    prefixIcon: const Icon(AppIcons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('regions-search-clear'),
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
                        context.read<AllRegionsCubit>().load(locale),
                    child: BlocBuilder<AllRegionsCubit, AllRegionsState>(
                    builder: (context, state) {
                      switch (state.status) {
                        case AllRegionsStatus.initial:
                        case AllRegionsStatus.loading:
                          return const _RegionsShimmer();
                        case AllRegionsStatus.failure:
                          return FillViewport(
                            child: _RegionsMessage(
                              icon: AppIcons.cloud_off_rounded,
                              message: l10n.placesError,
                              action: FilledButton.icon(
                                onPressed: () => context
                                    .read<AllRegionsCubit>()
                                    .load(locale),
                                icon: const Icon(AppIcons.refresh_rounded),
                                label: Text(l10n.retry),
                              ),
                            ),
                          );
                        case AllRegionsStatus.ready:
                          if (state.regions.isEmpty) {
                            return FillViewport(
                              child: _RegionsMessage(
                                icon: AppIcons.map_outlined,
                                message: l10n.regionsEmpty,
                              ),
                            );
                          }
                          final needle = _query.toLowerCase();
                          final visible = needle.isEmpty
                              ? state.regions
                              : state.regions
                                    .where(
                                      (region) => region.name
                                          .toLowerCase()
                                          .contains(needle),
                                    )
                                    .toList();
                          if (visible.isEmpty) {
                            return FillViewport(
                              child: _RegionsMessage(
                                icon: AppIcons.search_off_rounded,
                                message: l10n.searchEmpty,
                              ),
                            );
                          }
                          return _RegionsGrid(
                            state: state,
                            regions: visible,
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

class _RegionsGrid extends StatelessWidget {
  const _RegionsGrid({required this.state, required this.regions});

  final AllRegionsState state;
  final List<Region> regions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
            itemCount: regions.length,
            itemBuilder: (context, index) =>
                RegionCard(region: regions[index]),
          ),
        ),
        if (state.hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: FilledButton.tonal(
                onPressed: state.isLoadingMore
                    ? null
                    : () => context.read<AllRegionsCubit>().loadMore(),
                child: state.isLoadingMore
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

class _RegionsShimmer extends StatelessWidget {
  const _RegionsShimmer();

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

class _RegionsMessage extends StatelessWidget {
  const _RegionsMessage({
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
