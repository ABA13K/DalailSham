import 'dart:async';
import 'dart:math' as math;

import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/maps/place_search_service.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/features/location/domain/usecases/get_current_location.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A map the vendor taps to put their service's pin on it.
///
/// The chosen point comes back to the form as a [LatLng]; the page itself
/// writes nothing, so backing out leaves the fields as they were.
class VendorLocationPickerPage extends StatefulWidget {
  const VendorLocationPickerPage({super.key, this.initialLat, this.initialLng});

  final double? initialLat;
  final double? initialLng;

  /// Where the map opens when the vendor has not pinned anything yet.
  static const LatLng damascus = LatLng(33.5138, 36.2765);

  @override
  State<VendorLocationPickerPage> createState() =>
      _VendorLocationPickerPageState();
}

class _VendorLocationPickerPageState extends State<VendorLocationPickerPage> {
  late final MapController _map = MapController();
  late LatLng _picked = _initial;
  bool _locating = false;

  final TextEditingController _query = TextEditingController();
  Timer? _debounce;
  int _searchToken = 0;
  bool _searching = false;
  bool _empty = false;
  List<PlaceSearchResult> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  LatLng get _initial {
    final lat = widget.initialLat;
    final lng = widget.initialLng;
    if (lat == null || lng == null) return VendorLocationPickerPage.damascus;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      return VendorLocationPickerPage.damascus;
    }
    return LatLng(lat, lng);
  }

  Future<void> _locate() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    final result = await getIt<GetCurrentLocation>()(const NoParams());
    if (!mounted) return;
    setState(() => _locating = false);

    result.fold(
      (failure) {
        final message = failure.message.trim();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                message.isEmpty ? l10n.locationReadFailed : message,
              ),
            ),
          );
      },
      (location) {
        final point = LatLng(location.latitude, location.longitude);
        setState(() => _picked = point);
        _map.move(point, 16);
      },
    );
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    setState(() {
      if (value.trim().length < 2) {
        _results = const [];
        _empty = false;
        _searching = false;
      }
    });
    if (value.trim().length < 2) return;
    _debounce = Timer(const Duration(seconds: 1), () => _search(value));
  }

  Future<void> _search(String value) async {
    final text = value.trim();
    if (text.length < 2) return;

    final token = ++_searchToken;
    setState(() {
      _searching = true;
      _empty = false;
    });
    final results = await getIt<PlaceSearchService>().search(
      text,
      language: Localizations.localeOf(context).languageCode,
    );
    if (!mounted || token != _searchToken) return;
    setState(() {
      _searching = false;
      _results = results;
      _empty = results.isEmpty;
    });
  }

  void _pickResult(PlaceSearchResult result) {
    FocusScope.of(context).unfocus();
    setState(() {
      _picked = result.point;
      _results = const [];
      _empty = false;
    });
    _map.move(result.point, 16);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _query.clear();
    setState(() {
      _results = const [];
      _empty = false;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Leaving with the system back keeps the pin: only the close button
    // discards it. That way setting a point is enough to change the form.
    return PopScope<LatLng>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_picked);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const ValueKey('location-cancel'),
            tooltip: MaterialLocalizations.of(context).cancelButtonLabel,
            icon: const Icon(AppIcons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.pickLocationTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: TextField(
                key: const ValueKey('map-search-field'),
                controller: _query,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: l10n.searchOnMap,
                  prefixIcon: const Icon(AppIcons.search_rounded),
                  suffixIcon: _searching
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _query.text.isEmpty
                      ? null
                      : IconButton(
                          key: const ValueKey('map-search-clear'),
                          onPressed: _clearSearch,
                          icon: const Icon(AppIcons.close_rounded),
                        ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // The results float over the map, so a long list never pushes
                  // the map or the buttons out of the screen.
                  final resultsHeight = math.min(
                    240.0,
                    math.max(96.0, constraints.maxHeight * 0.55),
                  );
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: FlutterMap(
                          mapController: _map,
                          options: MapOptions(
                            initialCenter: _initial,
                            initialZoom: 15,
                            onTap: (_, point) => setState(() {
                              _picked = point;
                              _results = const [];
                              _empty = false;
                            }),
                            interactionOptions: const InteractionOptions(
                              flags:
                                  InteractiveFlag.all & ~InteractiveFlag.rotate,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.dalialsham.dali_alsham',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _picked,
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.topCenter,
                                  child: Icon(
                                    AppIcons.location_on_rounded,
                                    size: 46,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  'OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_empty)
                        PositionedDirectional(
                          top: 8,
                          start: 12,
                          end: 12,
                          child: Material(
                            elevation: 2,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Text(
                                l10n.noMapResults,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_results.isNotEmpty)
                        PositionedDirectional(
                          top: 8,
                          start: 12,
                          end: 12,
                          child: Material(
                            elevation: 3,
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: resultsHeight,
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: _results.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final result = _results[index];
                                  return ListTile(
                                    key: ValueKey('map-search-result-$index'),
                                    dense: true,
                                    leading: const Icon(
                                      AppIcons.place_outlined,
                                    ),
                                    title: Text(
                                      result.label,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () => _pickResult(result),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.pickLocationHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_picked.latitude.toStringAsFixed(5)}, '
                            '${_picked.longitude.toStringAsFixed(5)}',
                            key: const ValueKey('location-coordinates'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          key: const ValueKey('location-my-location'),
                          tooltip: l10n.myLocation,
                          onPressed: _locating ? null : _locate,
                          icon: _locating
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(AppIcons.near_me_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      key: const ValueKey('location-confirm'),
                      onPressed: () => Navigator.of(context).pop(_picked),
                      icon: const Icon(AppIcons.check_rounded),
                      label: Text(l10n.useThisLocation),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
