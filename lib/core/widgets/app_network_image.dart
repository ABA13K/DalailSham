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
  void didUpdateWidget(covariant AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _retryTimer?.cancel();
      _attempt = 0;
      _failed = false;
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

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
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.placeholder ?? widget.fallback ?? const SizedBox.shrink();
    final fallback = widget.fallback ?? widget.placeholder ?? const SizedBox.shrink();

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
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _failed) return;
          if (_attempt >= widget.maxRetries) {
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
