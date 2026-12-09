import 'package:flutter/widgets.dart';

/// Warms the image cache for [urls] without painting anything, so a picture is
/// already decoded by the time a hero flight or a page change asks for it.
class PrecacheImages extends StatefulWidget {
  const PrecacheImages({super.key, required this.urls});

  final Iterable<String?> urls;

  @override
  State<PrecacheImages> createState() => _PrecacheImagesState();
}

class _PrecacheImagesState extends State<PrecacheImages> {
  final _warmed = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _warm();
  }

  @override
  void didUpdateWidget(PrecacheImages oldWidget) {
    super.didUpdateWidget(oldWidget);
    _warm();
  }

  void _warm() {
    for (final url in widget.urls) {
      final value = url?.trim();
      if (value == null || value.isEmpty || !_warmed.add(value)) continue;
      precacheImage(NetworkImage(value), context, onError: (_, _) {});
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
