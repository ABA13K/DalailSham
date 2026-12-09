import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../di/injection.dart';
import 'translation_service.dart';

/// Keeps the English field filled from the Arabic one the vendor is writing.
///
/// The first answer arrives after a short pause, not on every keystroke. Once
/// the English field is written by hand, the binding stops — those words are
/// not overwritten.
class AutoTranslation {
  AutoTranslation({
    required this.source,
    required this.target,
    this.from = 'ar',
    this.to = 'en',
    TranslationService? service,
    this.debounce = const Duration(milliseconds: 900),
  }) : _service = service;

  /// The Arabic field the vendor is typing in.
  final TextEditingController source;

  /// The English field it fills; the vendor may rewrite it at any time.
  final TextEditingController target;

  final String from;
  final String to;
  final Duration debounce;
  final TranslationService? _service;

  Timer? _timer;
  int _request = 0;
  String? _lastAuto;
  bool _disposed = false;

  TranslationService get _translator =>
      _service ?? (getIt<TranslationService>());

  void start() {
    source.addListener(_onSourceChanged);
    target.addListener(_onTargetChanged);
  }

  bool get _acceptsAuto {
    final current = target.text.trim();
    return current.isEmpty || current == _lastAuto;
  }

  void _onSourceChanged() {
    if (_disposed) return;
    if (source.text.trim().isEmpty || !_acceptsAuto) return;
    _timer?.cancel();
    _timer = Timer(debounce, () => _translate(source.text));
  }

  void _onTargetChanged() {
    if (_disposed) return;
    final current = target.text.trim();
    if (current.isNotEmpty && current != _lastAuto) {
      // Written by hand: the automatic line steps aside for good.
      _lastAuto = null;
      _timer?.cancel();
    }
  }

  Future<void> _translate(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final request = ++_request;
    final result = await _translator.translate(
      text: trimmed,
      from: from,
      to: to,
    );
    if (_disposed || request != _request || result == null) return;
    if (!_acceptsAuto) return;

    _write(result);
  }

  void _write(String text) {
    _lastAuto = text;
    target.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Runs the pending translation right away; a save should not race the
  /// debounce. With no answer from the service, the English field is left for
  /// the vendor to write.
  Future<void> settle() async {
    _timer?.cancel();
    if (_disposed || !_acceptsAuto) return;
    await _translate(source.text);
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    source.removeListener(_onSourceChanged);
    target.removeListener(_onTargetChanged);
  }
}
