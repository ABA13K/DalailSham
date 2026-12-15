import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

/// Decrypts the server-provided Syriatel OTP URL and calls it to deliver SMS.
///
/// The AES key is never stored in source. Pass it at build time:
///
/// ```sh
/// flutter run --dart-define=OTP_URL_AES_KEY=<base64 key>
/// ```
class OtpSmsSender {
  OtpSmsSender(this._dio, {String? otpUrlAesKey})
    : _otpUrlAesKey =
          (otpUrlAesKey ?? const String.fromEnvironment('OTP_URL_AES_KEY'))
              .trim();

  final Dio _dio;
  final String _otpUrlAesKey;

  String decryptOtpUrl(String encryptedOtpUrl) {
    final key = _key();
    final raw = base64Decode(encryptedOtpUrl);
    if (raw.length <= 16) {
      throw const FormatException('Encrypted OTP URL is too short');
    }
    final iv = encrypt.IV(raw.sublist(0, 16));
    final cipherBytes = raw.sublist(16);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'),
    );

    return encrypter.decrypt(encrypt.Encrypted(cipherBytes), iv: iv);
  }

  encrypt.Key _key() {
    if (_otpUrlAesKey.isEmpty) {
      throw StateError(
        'OTP_URL_AES_KEY is not configured; build with '
        '--dart-define=OTP_URL_AES_KEY=<base64 key>',
      );
    }
    final bytes = base64Decode(_otpUrlAesKey);
    if (bytes.length != 16 && bytes.length != 24 && bytes.length != 32) {
      throw const FormatException(
        'OTP_URL_AES_KEY must decode to 16, 24 or 32 bytes',
      );
    }
    return encrypt.Key(bytes);
  }

  /// Reads the OTP code embedded in the decrypted provider URL.
  String otpCodeFromEncryptedUrl(String encryptedOtpUrl) =>
      _otpFromUrl(decryptOtpUrl(encryptedOtpUrl).trim());

  static String _otpFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      throw const FormatException('Invalid OTP provider URL');
    }
    final raw =
        uri.queryParameters['param_list'] ??
        uri.queryParameters['code'] ??
        uri.queryParameters['otp'];
    final match = raw == null ? null : RegExp(r'\d+').firstMatch(raw);
    if (match == null) {
      throw const FormatException('Missing OTP code in provider URL');
    }
    return match.group(0)!;
  }

  /// Decrypts [encryptedOtpUrl], triggers the SMS provider, and returns the
  /// OTP code that was included in the message.
  ///
  /// Throws when the URL cannot be decrypted or the provider responds with an
  /// error.
  Future<String> sendFromEncryptedUrl(String encryptedOtpUrl) async {
    if (encryptedOtpUrl.trim().isEmpty) {
      throw const FormatException('Missing encrypted OTP URL');
    }
    final url = decryptOtpUrl(encryptedOtpUrl).trim();
    final otp = _otpFromUrl(url);
    final response = await _dio.get<dynamic>(
      url,
      options: Options(
        responseType: ResponseType.plain,
        connectTimeout: const Duration(seconds: 15),
        // The provider takes around 20 seconds to hand a request to the SMSC.
        receiveTimeout: const Duration(seconds: 45),
        sendTimeout: const Duration(seconds: 45),
        followRedirects: true,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      throw Exception('OTP SMS provider error ($status)');
    }
    final data = response.data;
    if (data is String) {
      final lower = data.toLowerCase();
      if (lower.contains('error') || lower.contains('fail')) {
        throw Exception('OTP SMS provider error');
      }
    }
    return otp;
  }
}
