import 'package:flutter/material.dart';

import '../../../../core/icons/app_icons.dart';

/// The branded circular mark for the AI assistant: a bot-sparkle glyph over a
/// blue gradient, ringed and softly shadowed so it reads as a logo at any size.
class AssistantLogo extends StatelessWidget {
  const AssistantLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.primary;
    final highlight = Color.lerp(primary, Colors.white, 0.16) ?? primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [highlight, primary],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: size * 0.045,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.32),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.09),
          ),
        ],
      ),
      child: Icon(
        AppIcons.bot_sparkle_rounded,
        size: size * 0.5,
        color: Colors.white,
      ),
    );
  }
}
