import 'package:flutter/material.dart';

/// Wraps [child] in a subtle press animation: it shrinks slightly while held
/// and springs back on release, layered on top of the child's own ripple.
///
/// The scale runs through a [Listener], so the child keeps receiving its own
/// taps (an `InkWell`, `IconButton`, etc. still works normally).
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.scale = 0.95,
  });

  final Widget child;

  /// How far down the child shrinks while pressed (0.95 = 5% smaller).
  final double scale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 200),
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: widget.scale,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event) => _controller.forward();

  void _up(PointerEvent event) => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
