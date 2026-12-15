import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

/// Decrypts the server-provided Syriatel OTP URL and calls it to deliver SMS.
class OtpSmsSender {
  OtpSmsSender(this._dio);

  final Dio _dio;

  static const String _otpUrlAesKeyB64 = String.fromEnvironment(
    'OTP_URL_AES_KEY',
    defaultValue: 'F08+ua9EWFkwhD0fQthq8mvfmDm0rWjIki4sy62JZ1Y=',
  );

  String decryptOtpUrl(String encryptedOtpUrl) {
    final key = encrypt.Key(base64Decode(_otpUrlAesKeyB64));
    final raw = base64Decode(encryptedOtpUrl);
    final iv = encrypt.IV(raw.sublist(0, 16));
    final cipherBytes = raw.sublist(16);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'),
    );

    return encrypter.decrypt(encrypt.Encrypted(cipherBytes), iv: iv);
  }

  /// Decrypts [encryptedOtpUrl] and triggers the SMS provider.
  ///
  /// Throws when the URL cannot be decrypted or the provider responds with an
  /// error.
  Future<void> sendFromEncryptedUrl(String encryptedOtpUrl) async {
    if (encryptedOtpUrl.trim().isEmpty) {
      throw const FormatException('Missing encrypted OTP URL');
    }
    final url = decryptOtpUrl(encryptedOtpUrl).trim();
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      throw const FormatException('Invalid OTP provider URL');
    }
    final response = await _dio.get<dynamic>(
      url,
      options: Options(
        responseType: ResponseType.plain,
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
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
  }
}
