import 'package:flutter/material.dart';

/// The app's shared motion language: one place for the durations and curves so
/// every transition feels related instead of accidental.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 480);

  /// Gap between two neighbours in a staggered list.
  static const Duration stagger = Duration(milliseconds: 45);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve pop = Curves.easeOutBack;
}

/// Fades and lifts its child into place the first time it is built.
///
/// [delay] staggers neighbours so a list reveals itself one row after another
/// instead of all at once.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.slow,
    this.offset = 18,
    this.curve = AppMotion.enter,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// How far below its resting place the child starts, in logical pixels.
  final double offset;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final start = total.inMicroseconds == 0
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: curve),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A small overshoot used when something appears or is confirmed, such as a
/// heart being pressed.
class PopIn extends StatelessWidget {
  const PopIn({
    super.key,
    required this.child,
    this.begin = 0.9,
    this.duration = AppMotion.medium,
  });

  final Widget child;
  final double begin;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: begin, end: 1),
      duration: duration,
      curve: AppMotion.pop,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: child,
    );
  }
}

/// A push between routes: the incoming page slides in from the trailing edge
/// while fading, and the page underneath recedes a little the other way, so a
/// back gesture feels like returning to it.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final primary = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enter,
      reverseCurve: Curves.easeInCubic,
    );
    final secondary = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.enter,
      reverseCurve: Curves.easeInCubic,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enterFrom = Offset(rtl ? -0.22 : 0.22, 0);
    final recedeTo = Offset(rtl ? 0.10 : -0.10, 0);

    return FadeTransition(
      opacity: primary,
      child: SlideTransition(
        position: Tween<Offset>(begin: enterFrom, end: Offset.zero).animate(
          primary,
        ),
        child: SlideTransition(
          position: Tween<Offset>(begin: Offset.zero, end: recedeTo).animate(
            secondary,
          ),
          child: child,
        ),
      ),
    );
  }
}
