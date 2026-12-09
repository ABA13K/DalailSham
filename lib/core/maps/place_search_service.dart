import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// One place a map search found.
class PlaceSearchResult {
  const PlaceSearchResult({
    required this.label,
    required this.point,
  });

  final String label;
  final LatLng point;
}

/// Finds a place by the words a vendor types on the map.
abstract interface class PlaceSearchService {
  /// An empty list means nothing matched, a missing network, or a refusal —
  /// the caller shows the same "no place found" line for all three.
  Future<List<PlaceSearchResult>> search(
    String query, {
    String language = 'ar',
  });
}

/// OpenStreetMap's Nominatim search: free, no key, and one request per second
/// at most — the page debounces before it calls this.
class NominatimPlaceSearchService implements PlaceSearchService {
  NominatimPlaceSearchService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
              headers: {'User-Agent': 'DaliAlsham/1.0 (info@dalildimashq.com)'},
            ),
          );

  final Dio _dio;
  final Map<String, List<PlaceSearchResult>> _cache = {};

  @override
  Future<List<PlaceSearchResult>> search(
    String query, {
    String language = 'ar',
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final key = '$language|${trimmed.toLowerCase()}';
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final response = await _dio.get<dynamic>(
        '/search',
        queryParameters: {
          'q': trimmed,
          'format': 'jsonv2',
          'limit': 5,
          'accept-language': language,
        },
      );
      final data = response.data;
      if (data is! List) return const [];

      final results = <PlaceSearchResult>[];
      for (final row in data.whereType<Map>()) {
        final label = (row['display_name'] as String?)?.trim();
        final lat = double.tryParse('${row['lat'] ?? ''}');
        final lon = double.tryParse('${row['lon'] ?? ''}');
        if (label == null || label.isEmpty || lat == null || lon == null) {
          continue;
        }
        results.add(PlaceSearchResult(label: label, point: LatLng(lat, lon)));
      }

      _cache[key] = results;
      return results;
    } catch (_) {
      return const [];
    }
  }
}
