import 'package:speech_to_text/speech_to_text.dart';

/// The recognizer locale for the language the app is speaking.
///
/// The Arabic app always asks for an Arabic recognizer: the first one the
/// device lists, or `ar_SA` when the list is empty or has no Arabic entries,
/// so the platform can offer to install it instead of listening in English.
String? pickSpeechLocale({
  required List<LocaleName> supported,
  required String languageCode,
}) {
  if (languageCode == 'ar') {
    for (final candidate in const ['ar_sa', 'ar_sy', 'ar_eg', 'ar']) {
      for (final locale in supported) {
        if (locale.localeId.replaceAll('-', '_').toLowerCase() == candidate) {
          return locale.localeId;
        }
      }
    }
    for (final locale in supported) {
      if (locale.localeId.toLowerCase().startsWith('ar')) {
        return locale.localeId;
      }
    }
    return 'ar_SA';
  }

  for (final locale in supported) {
    if (locale.localeId == 'en_US') return locale.localeId;
  }
  for (final locale in supported) {
    if (locale.localeId.toLowerCase().startsWith('en')) {
      return locale.localeId;
    }
  }
  return null;
}
