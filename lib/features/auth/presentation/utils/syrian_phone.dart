/// Normalizes Syrian mobile numbers to the `963XXXXXXXXX` format before they
/// are sent to the API. The text field itself keeps whatever the user typed.
String normalizeSyrianPhone(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';

  if (digits.startsWith('00')) {
    digits = digits.substring(2);
  }

  // Local Syrian numbers starting with 0 become 963...
  if (digits.startsWith('0')) {
    return '963${digits.substring(1)}';
  }

  // Already in international form.
  if (digits.startsWith('963')) return digits;

  // Local Syrian mobile typed without the leading 0 (e.g. 995935986).
  if (_looksLikeLocalSyrianMobile(digits)) {
    return '963$digits';
  }

  // Fallback: treat as a Syrian national number missing country code.
  return '963$digits';
}

bool _looksLikeLocalSyrianMobile(String digits) {
  // Syrian mobiles are 9 digits and start with 9 (e.g. 93/94/95/96/98/99...).
  return digits.length == 9 && digits.startsWith('9');
}

/// Checks the digit count only; the input may use `09...`, `+9639...` or
/// `9639...` and is left unchanged in the field.
bool isValidSyrianPhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  return digits.length == 10 || digits.length == 12;
}
