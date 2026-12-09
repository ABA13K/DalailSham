import 'package:dio/dio.dart';

/// Turns the Arabic a vendor writes into the English line stored beside it.
abstract interface class TranslationService {
  /// Returns null when the service has no answer, so a caller never stores a
  /// guess in place of a translation.
  Future<String?> translate({
    required String text,
    String from = 'ar',
    String to = 'en',
  });
}

/// MyMemory's public translation endpoint: free, no key, and a plain
/// `responseData.translatedText` in the reply.
///
/// A session-sized cache keeps repeated names — the same "واي فاي" on several
/// rows — from spending the endpoint's daily quota twice.
class MyMemoryTranslationService implements TranslationService {
  MyMemoryTranslationService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.mymemory.translated.net',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  final Dio _dio;
  final Map<String, String> _cache = {};

  @override
  Future<String?> translate({
    required String text,
    String from = 'ar',
    String to = 'en',
  }) async {
    final trimmed = text.trim();
    // The endpoint refuses long queries; a caption longer than this is left
    // for the vendor to write, rather than sending a request that cannot land.
    if (trimmed.isEmpty || trimmed.length > 500) return null;

    final key = '$from|$to|$trimmed';
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final response = await _dio.get<dynamic>(
        '/get',
        queryParameters: {'q': trimmed, 'langpair': '$from|$to'},
      );
      final data = response.data;
      if (data is! Map) return null;
      final payload = data['responseData'];
      if (payload is! Map) return null;
      final translated = (payload['translatedText'] as String?)?.trim();
      if (translated == null || translated.isEmpty) return null;
      // The endpoint reports its own refusals inside the text, not the code.
      if (translated.toUpperCase().contains('MYMEMORY WARNING')) return null;

      final decoded = _decodeEntities(translated);
      _cache[key] = decoded;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  /// The endpoint escapes its reply as HTML.
  static String _decodeEntities(String text) => text
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
}
