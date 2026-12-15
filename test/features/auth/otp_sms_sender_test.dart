import 'dart:convert';

import 'package:dali_alsham/features/auth/data/services/otp_sms_sender.dart';
import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_test/flutter_test.dart';

const _key32 = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
const _key16 = 'AAAAAAAAAAAAAAAAAAAAAA==';

String _encryptUrl(String url, String keyBase64) {
  final key = encrypt.Key(base64Decode(keyBase64));
  final iv = encrypt.IV.fromLength(16);
  final encrypter = encrypt.Encrypter(
    encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'),
  );
  final encrypted = encrypter.encrypt(url, iv: iv);
  return base64Encode([...iv.bytes, ...encrypted.bytes]);
}

void main() {
  late OtpSmsSender sender;

  setUp(() {
    sender = OtpSmsSender(Dio(), otpUrlAesKey: _key32);
  });

  test('decrypts a URL the server encrypted with the shared key', () {
    const url = 'https://sms.example.test/send?to=963995935986&code=123456';

    expect(sender.decryptOtpUrl(_encryptUrl(url, _key32)), url);
  });

  test('accepts a 128-bit key as well', () {
    final sender = OtpSmsSender(Dio(), otpUrlAesKey: _key16);
    const url = 'https://sms.example.test/send?code=654321';

    expect(sender.decryptOtpUrl(_encryptUrl(url, _key16)), url);
  });

  test('reads the OTP code from the decrypted provider URL', () {
    const url =
        'https://bms.example.test/API/SendTemplateSMS.aspx'
        '?template_code=Dlil_T2&param_list=204483&to=963995935986';

    expect(sender.otpCodeFromEncryptedUrl(_encryptUrl(url, _key32)), '204483');
  });

  test('rejects a provider URL without an OTP code', () {
    const url =
        'https://bms.example.test/API/SendTemplateSMS.aspx?to=963995935986';

    expect(
      () => sender.otpCodeFromEncryptedUrl(_encryptUrl(url, _key32)),
      throwsA(isA<FormatException>()),
    );
  });

  test('refuses to decrypt without a configured key', () {
    final sender = OtpSmsSender(Dio(), otpUrlAesKey: '');

    expect(
      () => sender.decryptOtpUrl(_encryptUrl('https://x.test', _key32)),
      throwsA(isA<StateError>()),
    );
  });

  test('rejects a key that is not an AES size', () {
    final sender = OtpSmsSender(Dio(), otpUrlAesKey: base64Encode([1, 2, 3]));

    expect(
      () => sender.decryptOtpUrl(_encryptUrl('https://x.test', _key32)),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects a payload that cannot hold an IV', () {
    expect(
      () => sender.decryptOtpUrl(base64Encode(List.filled(8, 1))),
      throwsA(isA<FormatException>()),
    );
  });
}
