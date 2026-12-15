import 'package:flutter/services.dart';

/// Normalizes Syrian mobile numbers to the `963XXXXXXXXX` format.
String normalizeSyrianPhone(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';

  if (digits.startsWith('00')) {
    digits = digits.substring(2);
  }

  // Explicit requirement: local Syrian numbers starting with 0 become 963...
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

/// Formats input as the user types.
///
/// Handles the explicit requirement: a leading 0 is removed and 963 is
/// prepended (Syrian numbers in 963XXXXXXXXX form, e.g. 0995935986 ->
/// 963995935986). Also accepts numbers that already include 963.
String formatSyrianPhoneInput(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';

  if (digits.startsWith('00')) digits = digits.substring(2);

  // Local Syrian format (0XXXXXXXXX) -> 963XXXXXXXXX.
  if (digits.startsWith('0')) {
    final rest = digits.substring(1);
    return rest.isEmpty ? '963' : '963$rest';
  }

  // Already international.
  if (digits.startsWith('963')) return digits;

  // Allow the user to type the country code progressively.
  if (digits == '9' || digits == '96') return digits;

  // Local Syrian mobile typed without leading 0 (9xxxxxxxx).
  if (_looksLikeLocalSyrianMobile(digits)) {
    return '963$digits';
  }

  return digits;
}

bool _looksLikeLocalSyrianMobile(String digits) {
  // Syrian mobiles are 9 digits and start with 9 (e.g. 93/94/95/96/98/99...).
  return digits.length == 9 && digits.startsWith('9');
}

bool isValidSyrianPhone(String input) {
  final normalized = normalizeSyrianPhone(input);
  // 963 + 9 digits (Syrian mobile numbers are typically 9 digits).
  return RegExp(r'^963\d{9}$').hasMatch(normalized);
}

class SyrianPhoneFormatter extends TextInputFormatter {
  const SyrianPhoneFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue.copyWith(text: '');

    final formatted = formatSyrianPhoneInput(text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
