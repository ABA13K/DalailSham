import 'dart:async';

import 'package:flutter/services.dart';

/// An SMS delivered while an OTP screen is open.
class SmsOtpMessage {
  const SmsOtpMessage({required this.sender, required this.body});

  final String sender;
  final String body;
}

/// Extracts the OTP from an SMS body.
///
/// When [expectedCode] is known (the code read from the decrypted provider
/// URL) the message must contain that exact code, so an older SMS from the same
/// sender cannot submit a stale code. Otherwise the first standalone number of
/// [length] digits is returned.
String? extractOtpCode(
  String body, {
  required int length,
  String? expectedCode,
}) {
  final normalizedBody = _latinDigits(body);
  final expected = expectedCode == null
      ? ''
      : _latinDigits(expectedCode.trim());
  if (expected.isNotEmpty) {
    final pattern = RegExp('(?<!\\d)${RegExp.escape(expected)}(?!\\d)');
    return pattern.hasMatch(normalizedBody) ? expected : null;
  }
  if (length <= 0) return null;
  final match = RegExp(
    '(?<!\\d)\\d{$length}(?!\\d)',
  ).firstMatch(normalizedBody);
  return match?.group(0);
}

String _latinDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Reads incoming SMS from the app's OTP sender through the Android channel.
///
/// Google's SMS Retriever (used by `sms_autofill`) only delivers messages that
/// end with the app's 11-character hash. Messages from `DlilDimashq` do not
/// carry that hash, so this channel listens for SMS from that sender directly.
class OtpSmsReader {
  OtpSmsReader({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName) {
    _channel.setMethodCallHandler(_handleCall);
  }

  static const String _channelName = 'com.dalialsham.dali_alsham/otp_sms';

  final MethodChannel _channel;
  final _messages = StreamController<SmsOtpMessage>.broadcast();

  Stream<SmsOtpMessage> get messages => _messages.stream;

  /// Asks Android for SMS permission and starts listening for messages from
  /// [sender]. Returns whether listening started.
  Future<bool> start({
    String sender = 'DlilDimashq',
    Duration lookback = const Duration(minutes: 2),
  }) async {
    try {
      final granted = await _channel.invokeMethod<bool>('startListening', {
        'sender': sender,
        'sinceMillis': DateTime.now().subtract(lookback).millisecondsSinceEpoch,
      });
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> _handleCall(MethodCall call) async {
    if (call.method != 'onOtpSms') return;
    final args = call.arguments;
    if (args is! Map) return;
    final sender = args['sender'];
    final body = args['body'];
    if (sender is! String || body is! String) return;
    if (!_messages.isClosed) {
      _messages.add(SmsOtpMessage(sender: sender, body: body));
    }
  }

  /// Stops listening and releases the channel handler.
  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(
      _channel.invokeMethod<void>('stopListening').catchError((Object _) {}),
    );
    unawaited(_messages.close());
  }
}
