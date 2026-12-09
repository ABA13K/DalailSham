import 'dart:convert';

import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/banners/data/datasources/banner_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.payload);

  final Map<String, dynamic> payload;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('reads the artwork banners the API serves without captions', () async {
    final adapter = _FixedAdapter({
      'locale': 'ar',
      'count': 2,
      'data': [
        {
          'id': 8,
          'image': 'https://dalildimashq.com/storage/app/public/banners/a.jpg',
          'text': null,
        },
        {
          'id': 7,
          'image': 'https://dalildimashq.com/storage/app/public/banners/b.jpg',
          'text': null,
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: ApiConstants.dalilBaseUrl))
      ..httpClientAdapter = adapter;

    final banners = await DalilBannerRemoteDataSource(
      dio,
    ).fetchBanners(locale: 'ar');

    expect(banners, hasLength(2));
    expect(banners.first.text, isEmpty);
    expect(banners.first.imageUrl, contains('banners/a.jpg'));
    expect(adapter.captured?.queryParameters['locale'], 'ar');
  });

  test('keeps the usable banners when one entry is broken', () async {
    final adapter = _FixedAdapter({
      'data': [
        {
          'id': 1,
          'image': 'https://dalildimashq.com/storage/app/public/banners/a.jpg',
          'text': null,
        },
        {'id': 2},
        'not a map',
      ],
    });
    final dio = Dio()..httpClientAdapter = adapter;

    final banners = await DalilBannerRemoteDataSource(
      dio,
    ).fetchBanners(locale: 'en');

    expect(banners.map((banner) => banner.id), [1]);
  });
}
