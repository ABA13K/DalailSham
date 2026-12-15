import 'package:dali_alsham/features/auth/data/services/otp_sms_reader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test.otp_sms');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('extractOtpCode', () {
    test('matches the code from the decrypted provider URL', () {
      expect(
        extractOtpCode(
          'رمز التحقق الخاص بك في دليل دمشق هو 204483',
          length: 6,
          expectedCode: '204483',
        ),
        '204483',
      );
    });

    test('ignores an older message that carries a different code', () {
      expect(
        extractOtpCode(
          'رمز التحقق الخاص بك هو 111111',
          length: 6,
          expectedCode: '204483',
        ),
        isNull,
      );
    });

    test('reads Arabic-Indic digits', () {
      expect(
        extractOtpCode('رمز التحقق: ٢٠٤٤٨٣', length: 6, expectedCode: '204483'),
        '204483',
      );
    });

    test('falls back to a standalone number of the OTP length', () {
      expect(extractOtpCode('Your code is 654321.', length: 6), '654321');
      expect(extractOtpCode('Your code is 654321.', length: 4), isNull);
    });
  });

  group('OtpSmsReader', () {
    test('starts native listening and forwards incoming messages', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'startListening') return true;
        return null;
      });

      final reader = OtpSmsReader(channel: channel);
      expect(await reader.start(), isTrue);
      expect(calls.first.method, 'startListening');
      expect(calls.first.arguments['sender'], 'DlilDimashq');
      expect(calls.first.arguments['sinceMillis'], isA<int>());

      final received = reader.messages.first;
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('onOtpSms', {
            'sender': 'DlilDimashq',
            'body': 'رمز التحقق هو 204483',
          }),
        ),
        (_) {},
      );
      final message = await received;
      expect(message.sender, 'DlilDimashq');
      expect(message.body, 'رمز التحقق هو 204483');

      reader.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(calls.any((call) => call.method == 'stopListening'), isTrue);
    });

    test('reports false when native listening is unavailable', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw MissingPluginException();
      });

      final reader = OtpSmsReader(channel: channel);
      expect(await reader.start(), isFalse);
      reader.dispose();
    });
  });
}
