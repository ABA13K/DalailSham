import 'package:flutter/material.dart';
import 'package:new_animated_button/new_animated_button.dart';

/// A primary call-to-action: a full-width, brand-filled animated button.
///
/// Wraps [NewAnimatedButton] with the app's own colors and motion so the main
/// "Sign in", "Create account" and "Publish" buttons share one look. When
/// [busy] the button is disabled and shows a spinner instead of its label.
class AnimatedCtaButton extends StatelessWidget {
  const AnimatedCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;

  /// While true the button shows a spinner and ignores taps.
  final bool busy;

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = Color.lerp(scheme.primary, Colors.white, 0.18) ??
        scheme.primary;

    return NewAnimatedButton(
      onPressed: busy ? null : onPressed,
      width: double.infinity,
      height: height,
      shape: ButtonShape.stadium(),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [highlight, scheme.primary],
      ),
      tapAnimation: TapAnimation.jelly(
        pressDuration: const Duration(milliseconds: 100),
        releaseDuration: const Duration(milliseconds: 100),
      ),
      hoverAnimation: HoverAnimation.lift(liftHeight: 3),
      enableGlassmorphism: false,
      child: busy
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.onPrimary,
              ),
            )
          : Text(
              label,
              style: TextStyle(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
    );
  }
}
