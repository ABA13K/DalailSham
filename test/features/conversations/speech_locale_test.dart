import 'package:dali_alsham/features/conversations/presentation/speech_locale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';

LocaleName _locale(String id) => LocaleName(id, id);

void main() {
  test('an Arabic app asks the Arabic recognizer it lists first', () {
    final picked = pickSpeechLocale(
      supported: [_locale('en_US'), _locale('ar-SA'), _locale('ar-EG')],
      languageCode: 'ar',
    );

    expect(picked, 'ar-SA');
  });

  test('an Arabic app accepts another Arabic dialect', () {
    expect(
      pickSpeechLocale(
        supported: [_locale('en_US'), _locale('ar-EG')],
        languageCode: 'ar',
      ),
      'ar-EG',
    );
  });

  test('an Arabic app asks for Arabic even when the list has none', () {
    expect(
      pickSpeechLocale(supported: [_locale('en_US')], languageCode: 'ar'),
      'ar_SA',
    );
    expect(pickSpeechLocale(supported: const [], languageCode: 'ar'), 'ar_SA');
  });

  test('an English app keeps the device English recognizer', () {
    expect(
      pickSpeechLocale(
        supported: [_locale('ar-SA'), _locale('en_US')],
        languageCode: 'en',
      ),
      'en_US',
    );
    expect(
      pickSpeechLocale(supported: [_locale('en-GB')], languageCode: 'en'),
      'en-GB',
    );
    expect(pickSpeechLocale(supported: const [], languageCode: 'en'), isNull);
  });
}
