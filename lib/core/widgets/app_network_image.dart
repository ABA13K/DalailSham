import 'dart:async';

import 'package:flutter/material.dart';

/// Network image with a lightweight retry and graceful fallback.
///
/// Remote images can fail transiently on mobile networks; this widget retries a
/// few times before showing the fallback.
class AppNetworkImage extends StatefulWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.fallback,
    this.frameBuilder,
    this.width,
    this.height,
    this.fadeInDuration = const Duration(milliseconds: 220),
    this.maxRetries = 2,
    this.retryDelay = const Duration(milliseconds: 900),
    this.filterQuality = FilterQuality.low,
  });

  final String url;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? fallback;
  final ImageFrameBuilder? frameBuilder;
  final double? width;
  final double? height;
  final Duration fadeInDuration;
  final int maxRetries;
  final Duration retryDelay;
  final FilterQuality filterQuality;

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  int _attempt = 0;
  bool _failed = false;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    _guardedLoad();
  }

  @override
  void didUpdateWidget(covariant AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _retryTimer?.cancel();
      _attempt = 0;
      _failed = false;
      _guardedLoad();
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  /// Warms this URL while keeping an error listener attached to its stream.
  ///
  /// A failed load can reach the stream after its [Image] was rebuilt by a
  /// retry or removed from the tree; without a listener the image service
  /// would report it as an uncaught error. This listener absorbs those late
  /// failures — the visible fallback still comes from [Image.errorBuilder].
  void _guardedLoad() {
    if (widget.url.isEmpty) return;
    final stream = NetworkImage(widget.url).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void finish() => stream.removeListener(listener);
    listener = ImageStreamListener(
      (_, _) => finish(),
      onError: (_, _) => finish(),
    );
    stream.addListener(listener);
  }

  /// A 4xx response is a permanent answer (missing file, bad URL); retrying it
  /// only repeats the same failure. Connection trouble and 5xx replies are
  /// worth another try.
  bool _isRetryable(Object error) =>
      error is! NetworkImageLoadException || error.statusCode >= 500;

  void _scheduleRetry() {
    if (_retryTimer?.isActive ?? false) return;
    if (_attempt >= widget.maxRetries) {
      if (mounted && !_failed) {
        setState(() => _failed = true);
      }
      return;
    }
    _retryTimer = Timer(widget.retryDelay * (_attempt + 1), () {
      if (!mounted) return;
      setState(() {
        _attempt++;
      });
      _guardedLoad();
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeholder =
        widget.placeholder ?? widget.fallback ?? const SizedBox.shrink();
    final fallback =
        widget.fallback ?? widget.placeholder ?? const SizedBox.shrink();

    if (_failed || widget.url.isEmpty) {
      return widget.url.isEmpty ? placeholder : fallback;
    }

    return Image.network(
      widget.url,
      key: ValueKey('${widget.url}#$_attempt'),
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
      filterQuality: widget.filterQuality,
      frameBuilder: widget.frameBuilder,
      errorBuilder: (context, error, stackTrace) {
        final retryable = _isRetryable(error);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _failed) return;
          if (!retryable || _attempt >= widget.maxRetries) {
            setState(() => _failed = true);
          } else {
            _scheduleRetry();
          }
        });
        return placeholder;
      },
      // When a custom frameBuilder is provided (e.g. cross-fade), let it own
      // the loading transition.
      loadingBuilder: widget.frameBuilder != null
          ? null
          : (context, child, progress) {
              if (progress == null) return child;
              return placeholder;
            },
    );
  }
}
