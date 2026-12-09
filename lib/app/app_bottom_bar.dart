import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/settings/presentation/token_cubit.dart';
import '../core/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.label,
    required this.keyValue,
  });

  final IconData icon;
  final String label;
  final String keyValue;
}

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  Future<void> _handleTap(
    BuildContext context,
    int index,
    bool signedIn,
  ) async {
    if (index == 0 && !signedIn) {
      // The bar keeps this destination lit while the sign-in screen is up; once
      // the reader is signed in, finish the trip they started and show the
      // account they just opened.
      final router = GoRouter.of(context);
      final tokens = context.read<TokenCubit>();
      await router.push('/login');
      if (tokens.state != null) router.go('/profile');
      return;
    }
    onItemSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.watch<TokenCubit>().state != null;
    final theme = Theme.of(context);
    // The whole bar is the brand blue; the elevated badge is a lighter blue so
    // it still reads as the active one, and the icons/labels are white.
    const barColor = AppTheme.buttonColor;
    const onBar = Colors.white;
    const medallionColor = Color(0xFF2F63BC);
    const medallionIcon = Colors.white;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final destinations = [
      _NavDestination(
        icon: AppIcons.person_outline_rounded,
        label: l10n.accountTitle,
        keyValue: 'nav-account',
      ),
      _NavDestination(
        icon: AppIcons.favorite_border_rounded,
        label: l10n.favoritesTitle,
        keyValue: 'nav-favorites',
      ),
      _NavDestination(
        icon: AppIcons.bot_sparkle_rounded,
        label: l10n.conversationsTitle,
        keyValue: 'nav-assistant',
      ),
      _NavDestination(
        icon: AppIcons.grid_view_rounded,
        label: l10n.navCategories,
        keyValue: 'nav-categories',
      ),
      _NavDestination(
        icon: AppIcons.home_rounded,
        label: l10n.navHome,
        keyValue: 'nav-home',
      ),
    ];

    const double barHeight = 64;
    const double bubbleSize = 52;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: barHeight + bottomPadding + 32,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / destinations.length;
          final clampedIndex = currentIndex.clamp(0, destinations.length - 1);

          // Convert logical index (0..4) to left-to-right visual slot (0..4)
          final visualIndex = isRtl
              ? (destinations.length - 1 - clampedIndex)
              : clampedIndex;
          final activeCenterX = itemWidth * visualIndex + itemWidth / 2;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Base bar with concave notch under activeCenterX
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: barHeight + bottomPadding,
                child: CustomPaint(
                  painter: _NotchedBarPainter(
                    color: barColor,
                    notchCenterX: activeCenterX,
                    notchRadius: 32,
                  ),
                ),
              ),

              // Elevated circular badge aligned with activeCenterX
              AnimatedPositioned(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left: activeCenterX - bubbleSize / 2,
                bottom: bottomPadding + barHeight - bubbleSize * 0.42,
                child: Material(
                  elevation: 4,
                  shape: const CircleBorder(),
                  color: medallionColor,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _handleTap(context, clampedIndex, signedIn),
                    child: SizedBox(
                      width: bubbleSize,
                      height: bubbleSize,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          destinations[clampedIndex].icon,
                          key: ValueKey(
                            'active-${destinations[clampedIndex].keyValue}',
                          ),
                          size: 24,
                          color: medallionIcon,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Destinations row
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomPadding,
                height: barHeight,
                child: Row(
                  children: List.generate(destinations.length, (index) {
                    final item = destinations[index];
                    final isSelected = index == clampedIndex;

                    return Expanded(
                      child: InkWell(
                        onTap: () => _handleTap(context, index, signedIn),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isSelected)
                              Icon(
                                item.icon,
                                key: ValueKey(item.keyValue),
                                size: 24,
                                color: onBar.withValues(alpha: 0.85),
                              )
                            else
                              const SizedBox(height: 24),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isSelected
                                    ? onBar
                                    : onBar.withValues(alpha: 0.7),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotchedBarPainter extends CustomPainter {
  const _NotchedBarPainter({
    required this.color,
    required this.notchCenterX,
    required this.notchRadius,
  });

  final Color color;
  final double notchCenterX;
  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(notchCenterX - notchRadius * 1.35, 0);

    path.cubicTo(
      notchCenterX - notchRadius * 0.85,
      0,
      notchCenterX - notchRadius * 0.85,
      notchRadius * 0.82,
      notchCenterX,
      notchRadius * 0.82,
    );
    path.cubicTo(
      notchCenterX + notchRadius * 0.85,
      notchRadius * 0.82,
      notchCenterX + notchRadius * 0.85,
      0,
      notchCenterX + notchRadius * 1.35,
      0,
    );

    path
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.14), 6, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NotchedBarPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.notchRadius != notchRadius;
  }
}
