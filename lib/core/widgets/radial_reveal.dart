import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The point a circular reveal should grow from, in global screen coordinates.
///
/// Called with the context of the card that was tapped, right before opening
/// the next page, so the reveal starts where the reader's finger was.
Offset? revealOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(box.size.center(Offset.zero));
}

/// A page that appears as a disc growing out of [origin] — the card the reader
/// tapped — so the next screen reads as coming from where they touched.
///
/// Without an origin the page keeps its normal platform transition.
Page<Object?> radialRevealPage({
  required LocalKey key,
  required Widget child,
  Offset? origin,
  Duration duration = const Duration(milliseconds: 420),
  Duration reverseDuration = const Duration(milliseconds: 260),
}) {
  final center = origin;
  if (center == null) {
    return MaterialPage<Object?>(key: key, child: child);
  }

  return CustomTransitionPage<Object?>(
    key: key,
    transitionDuration: duration,
    reverseTransitionDuration: reverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, page) =>
        RadialReveal(origin: center, animation: animation, child: page),
    child: child,
  );
}

/// Clips its child to a circle that grows from [origin] as [animation] runs.
class RadialReveal extends StatelessWidget {
  const RadialReveal({
    super.key,
    required this.origin,
    required this.animation,
    required this.child,
  });

  final Offset origin;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final reach = _reachOf(origin, MediaQuery.sizeOf(context));
        final radius = reach * Curves.easeOutCubic.transform(animation.value);
        return ClipPath(
          clipper: RadialRevealClipper(center: origin, radius: radius),
          child: child,
        );
      },
      child: child,
    );
  }

  /// How far the disc has to grow to cover the farthest corner.
  static double _reachOf(Offset center, Size size) {
    final corners = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    return corners
        .map((corner) => (corner - center).distance)
        .reduce(math.max);
  }
}

/// The disc the reveal draws; public so a test can look for it mid-transition.
class RadialRevealClipper extends CustomClipper<Path> {
  const RadialRevealClipper({required this.center, required this.radius});

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(RadialRevealClipper oldClipper) =>
      oldClipper.center != center || oldClipper.radius != radius;
}
