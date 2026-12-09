import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animation/app_motion.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../cubit/favorites_cubit.dart';

/// Heart that adds or removes [service] from the signed-in user's favorites.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.service,
    this.color,
    this.activeColor,
    this.iconSize,
  });

  final ServiceSummary service;

  /// Icon colour while the service is not favorited; defaults to the outline.
  final Color? color;

  /// Icon colour while it is favorited; defaults to the brand red.
  final Color? activeColor;

  /// Overrides the icon size while the button keeps its tap target.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    // Adding and removing both address the service by slug.
    if (service.slug == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final favorites = context.watch<FavoritesCubit>();
    final isFavorited = favorites.isFavorited(service);
    final isBusy = favorites.isBusy(service);

    return Semantics(
      button: true,
      selected: isFavorited,
      label: isFavorited ? l10n.removeFromFavorites : l10n.addToFavorites,
      child: IconButton(
        key: ValueKey('favorite-${service.id}'),
        onPressed: isBusy ? null : () => _toggle(context, favorites, l10n),
        icon: TweenAnimationBuilder<double>(
          // Re-keying on the state makes the heart pop each time it changes.
          key: ValueKey('heart-${service.id}-$isFavorited'),
          tween: Tween<double>(begin: isFavorited ? 0.7 : 1, end: 1),
          duration: AppMotion.medium,
          curve: AppMotion.pop,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Icon(
            isFavorited
                ? AppIcons.favorite_rounded
                : AppIcons.favorite_outline_rounded,
            size: iconSize,
            color: isFavorited
                ? (activeColor ?? const Color(0xFFE53935))
                : (color ?? theme.colorScheme.outline),
          ),
        ),
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    FavoritesCubit favorites,
    AppLocalizations l10n,
  ) async {
    // A heart needs an account; without one the backend would only refuse.
    // Tell the reader to sign in and offer the way there instead of firing a
    // request that cannot succeed.
    if (context.read<TokenCubit>().state == null) {
      await _promptSignIn(context, l10n);
      return;
    }

    final outcome = await favorites.toggle(service);
    if (!context.mounted) return;

    final message = switch (outcome) {
      FavoriteOutcome.added => l10n.addedToFavorites,
      FavoriteOutcome.removed => l10n.removedFromFavorites,
      FavoriteOutcome.failure => l10n.favoritesError,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// Tells a guest that favorites need an account, in a dialog with the way to
  /// the sign-in screen.
  Future<void> _promptSignIn(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final goSignIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(AppIcons.favorite_outline_rounded),
        title: Text(l10n.welcomeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.welcomeBody),
            const SizedBox(height: 10),
            Text(l10n.favoritesNeedLogin),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('sign-in-required'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signIn),
          ),
        ],
      ),
    );
    if (goSignIn == true && context.mounted) {
      context.push('/login');
    }
  }
}

