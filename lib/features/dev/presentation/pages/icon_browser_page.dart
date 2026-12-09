import 'package:flutter/material.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/icons/fluent_icon_catalog.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Developer browser for the Fluent icon set: search by name, then flip
/// between a grid and a list. Opened from the drawer in debug builds.
class IconBrowserPage extends StatefulWidget {
  const IconBrowserPage({super.key});

  @override
  State<IconBrowserPage> createState() => _IconBrowserPageState();
}

class _IconBrowserPageState extends State<IconBrowserPage> {
  final _search = TextEditingController();
  String _query = '';
  bool _grid = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<FluentIconEntry> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return fluentIconCatalog;
    return [
      for (final entry in fluentIconCatalog)
        if (entry.name.contains(query)) entry,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.iconBrowserTitle),
        actions: [
          IconButton(
            key: const ValueKey('icon-browser-toggle'),
            tooltip: _grid ? l10n.iconBrowserList : l10n.iconBrowserGrid,
            icon: Icon(_grid ? AppIcons.apps_rounded : AppIcons.grid_view_rounded),
            onPressed: () => setState(() => _grid = !_grid),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              key: const ValueKey('icon-browser-search'),
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.iconBrowserSearch,
                prefixIcon: const Icon(AppIcons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        key: const ValueKey('icon-browser-clear'),
                        icon: const Icon(AppIcons.clear_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${items.length}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: _grid ? _buildGrid(items) : _buildList(items),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<FluentIconEntry> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 116,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final entry = items[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(entry.icon, size: 28),
                const SizedBox(height: 6),
                Text(
                  entry.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(List<FluentIconEntry> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final entry = items[index];
        return ListTile(
          dense: true,
          leading: Icon(entry.icon, size: entry.size),
          title: Text(entry.name),
        );
      },
    );
  }
}
