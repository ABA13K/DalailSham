import 'dart:convert';

import 'package:dali_alsham/core/translation/translation_service.dart';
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

MyMemoryTranslationService _service(HttpClientAdapter adapter) =>
    MyMemoryTranslationService(dio: Dio()..httpClientAdapter = adapter);

Map<String, dynamic> _reply(String translated) => {
  'responseData': {'translatedText': translated, 'match': 0.9},
  'responseStatus': 200,
};

void main() {
  test('the endpoint answer becomes the English line', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: _reply('Air Conditioning'),
    );

    final translated = await _service(adapter).translate(text: ' تكييف ');

    expect(translated, 'Air Conditioning');
    expect(adapter.captured?.path, '/get');
    expect(adapter.captured?.queryParameters, {
      'q': 'تكييف',
      'langpair': 'ar|en',
    });
  });

  test('the same words are asked once and served from the cache', () async {
    final adapter = _StubAdapter(status: 200, payload: _reply('Wi-Fi'));
    final service = _service(adapter);

    expect(await service.translate(text: 'واي فاي'), 'Wi-Fi');
    expect(await service.translate(text: 'واي فاي'), 'Wi-Fi');

    expect(adapter.calls, 1);
  });

  test('an empty question never reaches the endpoint', () async {
    final adapter = _StubAdapter(status: 200, payload: _reply('x'));

    expect(await _service(adapter).translate(text: '   '), isNull);
    expect(adapter.calls, 0);
  });

  test(
    'a refused request is null, not an exception the form must catch',
    () async {
      final adapter = _StubAdapter(status: 429, payload: {'error': 'quota'});

      expect(await _service(adapter).translate(text: 'مقهى'), isNull);
    },
  );

  test('a reply with no translation inside is null', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {'responseData': <String, dynamic>{}},
    );

    expect(await _service(adapter).translate(text: 'مقهى'), isNull);
  });

  test('the escaped reply is decoded before it reaches the field', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: _reply('Coffee &amp; Tea'),
    );

    expect(
      await _service(adapter).translate(text: 'قهوة وشاي'),
      'Coffee & Tea',
    );
  });

  test('a quota warning is not stored as a translation', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: _reply(
        'MYMEMORY WARNING: YOU USED ALL AVAILABLE FREE TRANSLATIONS FOR TODAY.',
      ),
    );

    expect(await _service(adapter).translate(text: 'مقهى'), isNull);
  });
}
