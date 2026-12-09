import 'dart:convert';

import 'package:dali_alsham/core/maps/place_search_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter({required this.status, required this.payload});

  final int status;
  final Object? payload;
  RequestOptions? captured;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload ?? <String, dynamic>{}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

NominatimPlaceSearchService _service(HttpClientAdapter adapter) =>
    NominatimPlaceSearchService(dio: Dio()..httpClientAdapter = adapter);

void main() {
  test('a search names the place it found', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: [
        {
          'display_name': 'Restaurant, Damascus, Syria',
          'lat': '33.51',
          'lon': '36.29',
        },
      ],
    );

    final results = await _service(adapter).search('مطعم', language: 'ar');

    expect(results, hasLength(1));
    expect(results.single.label, 'Restaurant, Damascus, Syria');
    expect(results.single.point.latitude, 33.51);
    expect(results.single.point.longitude, 36.29);
    expect(adapter.captured?.path, '/search');
    expect(adapter.captured?.queryParameters, {
      'q': 'مطعم',
      'format': 'jsonv2',
      'limit': 5,
      'accept-language': 'ar',
    });
  });

  test('a query shorter than two letters never leaves the app', () async {
    final adapter = _StubAdapter(status: 200, payload: []);

    expect(await _service(adapter).search('م'), isEmpty);
    expect(adapter.calls, 0);
  });

  test('rows without a point are dropped, not guessed', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: [
        {'display_name': 'No point here', 'lat': null, 'lon': null},
        {'display_name': 'Cafe', 'lat': '33.5', 'lon': '36.3'},
      ],
    );

    final results = await _service(adapter).search('cafe');

    expect(results.map((result) => result.label), ['Cafe']);
  });

  test('the same words are asked once', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: [
        {'display_name': 'Cafe', 'lat': '33.5', 'lon': '36.3'},
      ],
    );
    final service = _service(adapter);

    await service.search('cafe');
    await service.search('cafe');

    expect(adapter.calls, 1);
  });

  test('a refused request is an empty list, not an exception', () async {
    final adapter = _StubAdapter(status: 500, payload: {});

    expect(await _service(adapter).search('cafe'), isEmpty);
  });
}
