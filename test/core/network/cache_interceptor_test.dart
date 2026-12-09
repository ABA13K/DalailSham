import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString(
      '{"call":$calls}',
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
  late _CountingAdapter adapter;
  late Dio dio;
  late DateTime now;

  setUp(() {
    adapter = _CountingAdapter();
    now = DateTime(2026, 1, 1, 12);
    dio = Dio()
      ..httpClientAdapter = adapter
      ..interceptors.add(CacheInterceptor(clock: () => now));
  });

  test('a listing answered inside the window is served from memory', () async {
    final first = await dio.get<dynamic>('/categories');
    final second = await dio.get<dynamic>('/categories');

    expect(first.data, {'call': 1});
    expect(second.data, {'call': 1});
    expect(adapter.calls, 1, reason: 'the second read never left the app');
  });

  test('a listing is asked again once the window closes', () async {
    await dio.get<dynamic>('/categories');
    now = now.add(const Duration(seconds: 31));
    final second = await dio.get<dynamic>('/categories');

    expect(second.data, {'call': 2});
    expect(adapter.calls, 2);
  });

  test('a write drops the listings cached before it', () async {
    await dio.get<dynamic>('/categories');
    await dio.post<dynamic>('/categories', data: {'name': 'Cafe'});
    final after = await dio.get<dynamic>('/categories');

    expect(after.data, {'call': 3});
    expect(adapter.calls, 3);
  });

  test('a live room is never cached', () async {
    await dio.get<dynamic>('/chat/conversations/7/messages');
    await dio.get<dynamic>('/chat/conversations/7/messages');

    expect(adapter.calls, 2);
  });

  test('a signed-in reading is kept apart from the anonymous one', () async {
    await dio.get<dynamic>(
      '/categories/1/services',
      options: Options(headers: {'Authorization': 'Bearer a'}),
    );
    await dio.get<dynamic>(
      '/categories/1/services',
      options: Options(headers: {'Authorization': 'Bearer b'}),
    );

    expect(adapter.calls, 2);
  });

  test('concurrent identical GETs share one network call', () async {
    final results = await Future.wait<Response<dynamic>>([
      dio.get<dynamic>('/categories'),
      dio.get<dynamic>('/categories'),
      dio.get<dynamic>('/categories'),
    ]);

    expect(adapter.calls, 1);
    expect(results[0].data, {'call': 1});
    expect(results[1].data, {'call': 1});
    expect(results[2].data, {'call': 1});
  });
}
