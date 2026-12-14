import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/settings/presentation/theme_cubit.dart';

import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/entities/registration.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/widgets/auth_widgets.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';

import '../../domain/entities/profile_edit.dart';
import '../../domain/repositories/avatar_picker.dart';
import '../../domain/repositories/profile_repository.dart';
import '../cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (context) => ProfileCubit(
        getIt<ProfileRepository>(),
        getIt<AvatarPicker>(),
        context.read<AuthCubit>(),
      )..load(locale),
      child: Scaffold(
        body: SafeArea(
          child: CenteredContent(
            child: Builder(
              builder: (context) => PullToRefresh(
                onRefresh: () => context.read<ProfileCubit>().load(
                  Localizations.localeOf(context).languageCode,
                ),
                child: BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case ProfileStatus.initial:
                      case ProfileStatus.loading:
                        return const Center(child: CircularProgressIndicator());

                      case ProfileStatus.failure:
                        return _ProfileMessage(
                          message: AppLocalizations.of(context).placesError,
                          action: FilledButton.icon(
                            onPressed: () {
                              context.read<ProfileCubit>().load(
                                Localizations.localeOf(context).languageCode,
                              );
                            },
                            icon: const Icon(AppIcons.refresh_rounded),
                            label: Text(AppLocalizations.of(context).retry),
                          ),
                        );

                      case ProfileStatus.ready:
                        return _ProfileBody(user: state.user!);
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PROFILE BODY
// -----------------------------------------------------------------------------

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({required this.user});

  final AuthUser user;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  bool _showProfileDetails = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PageHeader(title: l10n.accountTitle),
                const SizedBox(height: 14),
                _ProfileHeader(user: widget.user, isBusy: state.isEditingAvatar),
                const SizedBox(height: 20),
                _SectionTitle(title: l10n.profileDetailsTitle),
                const SizedBox(height: 10),
                _SectionCard(
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.fullNameLabel,
                        value: widget.user.fullName,
                      ),
                      _TileDivider(),
                      _InfoRow(
                        icon: widget.user.mobile != null
                            ? AppIcons.phone_outlined
                            : AppIcons.alternate_email_rounded,
                        label: widget.user.mobile != null
                            ? l10n.labelPhone
                            : l10n.labelEmail,
                        value: widget.user.contact,
                        valueDirection: TextDirection.ltr,
                      ),
                      if (widget.user.address != null &&
                          widget.user.address!.trim().isNotEmpty) ...[
                        _TileDivider(),
                        _InfoRow(
                          icon: AppIcons.location_on_outlined,
                          label: l10n.labelAddress,
                          value: widget.user.address!,
                        ),
                      ],
                      if (widget.user.gender != null &&
                          widget.user.gender!.trim().isNotEmpty) ...[
                        _TileDivider(),
                        _InfoRow(
                          icon: Icons.wc_rounded,
                          label: l10n.genderLabel,
                          value: _genderLabel(l10n, widget.user.gender),
                        ),
                      ],
                      _TileDivider(),
                      _ProfileMenuTile(
                        key: const ValueKey('profile-details-tile'),
                        icon: Icons.edit_outlined,
                        iconColor: scheme.primary,
                        title: l10n.profileDetailsTitle,
                        onTap: () {
                          setState(() {
                            _showProfileDetails = !_showProfileDetails;
                          });
                        },
                        trailing: AnimatedRotation(
                          turns: _showProfileDetails ? 0.5 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (_showProfileDetails)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _EditForm(
                                user: widget.user,
                                isSaving: state.isSaving,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: l10n.settingsTitle),
                const SizedBox(height: 10),
                _SectionCard(
                  child: Column(
                    children: [
                      BlocBuilder<ThemeCubit, ThemeMode>(
                        builder: (context, mode) {
                          final isDark = switch (mode) {
                            ThemeMode.dark => true,
                            ThemeMode.light => false,
                            ThemeMode.system =>
                              MediaQuery.platformBrightnessOf(context) ==
                                  Brightness.dark,
                          };

                          return _ProfileMenuTile(
                            key: const ValueKey('profile-dark-mode'),
                            icon: isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            iconColor: scheme.primary,
                            title: l10n.darkMode,
                            onTap: () {
                              context.read<ThemeCubit>().setMode(
                                    isDark ? ThemeMode.light : ThemeMode.dark,
                                  );
                            },
                            trailing: Switch.adaptive(
                              value: isDark,
                              onChanged: (enabled) {
                                context.read<ThemeCubit>().setMode(
                                      enabled ? ThemeMode.dark : ThemeMode.light,
                                    );
                              },
                            ),
                          );
                        },
                      ),
                      _TileDivider(),
                      _ProfileMenuTile(
                        key: const ValueKey('profile-settings-tile'),
                        icon: Icons.tune_rounded,
                        iconColor: scheme.primary,
                        title: l10n.settingsTitle,
                        onTap: () => _showSettings(context),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionCard(
                  child: _ProfileMenuTile(
                    key: const ValueKey('profile-logout-tile'),
                    icon: Icons.logout_rounded,
                    iconColor: scheme.error,
                    iconBackground: scheme.error.withValues(alpha: 0.10),
                    title: l10n.logout,
                    titleColor: scheme.error,
                    onTap: () => _confirmLogout(context),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.error.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _genderLabel(AppLocalizations l10n, String? raw) {
    final gender = AuthGender.fromWire(raw);
    return switch (gender) {
      AuthGender.male => l10n.genderMale,
      AuthGender.female => l10n.genderFemale,
      null => raw ?? '',
    };
  }

  void _showSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 12),
                  child: Text(
                    l10n.settingsTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _SectionCard(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ProfileMenuTile(
                        key: const ValueKey('profile-reviews-tile'),
                        icon: AppIcons.rate_review_rounded,
                        iconColor: theme.colorScheme.primary,
                        title: l10n.myReviewsTitle,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          context.push('/profile/reviews');
                        },
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _TileDivider(),
                      _ProfileMenuTile(
                        key: const ValueKey('profile-password-tile'),
                        icon: AppIcons.lock_reset_rounded,
                        iconColor: theme.colorScheme.primary,
                        title: l10n.changePasswordTitle,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          context.push('/profile/password');
                        },
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _TileDivider(),
                      _ProfileMenuTile(
                        key: const ValueKey('profile-delete-tile'),
                        icon: AppIcons.delete_outline_rounded,
                        iconColor: theme.colorScheme.error,
                        iconBackground:
                            theme.colorScheme.error.withValues(alpha: 0.10),
                        title: l10n.deleteAccountTitle,
                        titleColor: theme.colorScheme.error,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _confirmDeletion(context);
                        },
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.error.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.logout),
          content: Text(l10n.logoutConfirmBody),
          actions: [
            TextButton(
              key: const ValueKey('logout-cancel'),
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const ValueKey('logout-confirm'),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(l10n.logout),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    // Stop this device's deliveries first, then forget the session, so nothing
    // still points at the account after it is signed out.
    final auth = context.read<AuthCubit>();
    final notifications = context.read<NotificationsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    await notifications.unregisterDevice();
    await auth.signOut();
    if (!context.mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.signedOut)));
    router.go('/');
  }

  Future<void> _confirmDeletion(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    final deleted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _DeleteAccountDialog(onConfirm: cubit.deleteAccount);
      },
    );

    if (deleted != true) return;

    navigator.pop();

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
  }
}

// -----------------------------------------------------------------------------
// PAGE HEADER / SECTION TITLE
// -----------------------------------------------------------------------------

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, top: 6, bottom: 2),
      child: Text(
        title,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurface,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PROFILE HEADER
// -----------------------------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user, required this.isBusy});

  final AuthUser user;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProfileCubit>();
    final contact = user.contact;
    final avatarRadius = 58.0;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 112,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    scheme.primary,
                    Color.lerp(scheme.primary, const Color(0xFF083B8A), 0.55)!,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -18,
                    top: -16,
                    child: _DecorCircle(size: 120, opacity: 0.10),
                  ),
                  PositionedDirectional(
                    start: 20,
                    bottom: -30,
                    child: _DecorCircle(size: 96, opacity: 0.08),
                  ),
                  PositionedDirectional(
                    end: 90,
                    bottom: 12,
                    child: _DecorCircle(size: 28, opacity: 0.10),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 54, 20, 20),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: avatarRadius * 2 + 8,
                      height: avatarRadius * 2 + 8,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: SizedBox(
                          width: avatarRadius * 2,
                          height: avatarRadius * 2,
                          child: user.avatar == null
                              ? _defaultAvatar(theme)
                              : Image.network(
                                  user.avatar!,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, _, _) =>
                                      _defaultAvatar(theme),
                                  loadingBuilder: (context, child, progress) =>
                                      progress == null
                                          ? child
                                          : _defaultAvatar(theme),
                                ),
                        ),
                      ),
                    ),
                    if (isBusy)
                      Container(
                        width: avatarRadius * 2 + 8,
                        height: avatarRadius * 2 + 8,
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    PositionedDirectional(
                      bottom: 2,
                      end: 2,
                      child: Material(
                        color: scheme.primary,
                        shape: const CircleBorder(),
                        elevation: 2,
                        shadowColor: scheme.primary.withValues(alpha: 0.35),
                        child: InkWell(
                          key: const ValueKey('profile-change-photo'),
                          customBorder: const CircleBorder(),
                          onTap: isBusy
                              ? null
                              : () {
                                  _run(
                                    context,
                                    cubit.pickAvatar(l10n.photoPickFailed),
                                  );
                                },
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                if (contact.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          contact.contains('@')
                              ? AppIcons.alternate_email_rounded
                              : AppIcons.phone_outlined,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            contact,
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (user.avatar != null) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    key: const ValueKey('profile-remove-photo'),
                    onPressed: isBusy
                        ? null
                        : () {
                            _run(context, cubit.removeAvatar());
                          },
                    icon: Icon(
                      AppIcons.delete_outline_rounded,
                      size: 18,
                      color: scheme.error,
                    ),
                    label: Text(
                      l10n.removePhoto,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            scheme.primary.withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          AppIcons.person_rounded,
          size: 52,
          color: scheme.primary,
        ),
      ),
    );
  }

  void _run(BuildContext context, Future<String?> request) {
    final messenger = ScaffoldMessenger.of(context);

    request.then((message) {
      if (message == null) return;

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SHARED UI
// -----------------------------------------------------------------------------

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: child,
      ),
    );
  }
}

class _TileDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Divider(
      height: 1,
      indent: 68,
      endIndent: 16,
      color: scheme.outlineVariant.withValues(alpha: 0.55),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueDirection,
  });

  final IconData icon;
  final String label;
  final String value;
  final TextDirection? valueDirection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final displayValue = value.trim().isEmpty ? '—' : value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  textDirection: valueDirection,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.iconBackground,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? iconBackground;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final resolvedIconColor = iconColor ?? scheme.primary;
    final resolvedIconBg =
        iconBackground ?? resolvedIconColor.withValues(alpha: 0.10);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: resolvedIconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: resolvedIconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: titleColor ?? scheme.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// PROFILE EDIT FORM
// -----------------------------------------------------------------------------

class _EditForm extends StatefulWidget {
  const _EditForm({required this.user, required this.isSaving});

  final AuthUser user;
  final bool isSaving;

  @override
  State<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends State<_EditForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullName = TextEditingController(
    text: widget.user.fullName,
  );

  late final TextEditingController _address = TextEditingController(
    text: widget.user.address ?? '',
  );

  late AuthGender? _gender = AuthGender.fromWire(widget.user.gender);

  @override
  void dispose() {
    _fullName.dispose();
    _address.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProfileCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final address = _address.text.trim();

    cubit
        .save(
          ProfileEdit(
            fullName: _fullName.text.trim(),
            gender: _gender,
            address: address.isEmpty ? null : address,
          ),
        )
        .then((message) {
          if (!mounted) return;
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(message ?? l10n.profileSaved)),
            );
        });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            key: const ValueKey('profile-name'),
            controller: _fullName,
            label: l10n.fullNameLabel,
            prefixIcon: Icons.person_outline_rounded,
            validator: (value) {
              return value == null || value.trim().isEmpty
                  ? l10n.fieldRequired
                  : null;
            },
          ),
          const SizedBox(height: 12),
          AuthTextField(
            key: const ValueKey('profile-address'),
            controller: _address,
            label: l10n.addressLabel,
            prefixIcon: AppIcons.location_on_outlined,
          ),
          const SizedBox(height: 18),
          Text(
            l10n.genderLabel,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AuthGender>(
              key: const ValueKey('profile-gender'),
              segments: [
                ButtonSegment<AuthGender>(
                  value: AuthGender.male,
                  icon: const Icon(Icons.male_rounded),
                  label: Text(l10n.genderMale),
                ),
                ButtonSegment<AuthGender>(
                  value: AuthGender.female,
                  icon: const Icon(Icons.female_rounded),
                  label: Text(l10n.genderFemale),
                ),
              ],
              selected: _gender == null ? <AuthGender>{} : <AuthGender>{_gender!},
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isEmpty) return;
                setState(() {
                  _gender = selection.first;
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('profile-save'),
            onPressed: widget.isSaving ? null : _save,
            icon: widget.isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DELETE ACCOUNT DIALOG
// -----------------------------------------------------------------------------

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.onConfirm});

  final Future<String?> Function(String password) onConfirm;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _password = TextEditingController();

  bool _isWorking = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _password.removeListener(_onTextChanged);
    _password.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  Future<void> _confirm() async {
    setState(() {
      _isWorking = true;
    });

    final message = await widget.onConfirm(_password.text);

    if (!mounted) return;

    if (message == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isWorking = false;
      _password.clear();
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AlertDialog(
      icon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: scheme.error.withValues(alpha: 0.10),
          shape: BoxShape.circle,
        ),
        child: Icon(AppIcons.delete_outline_rounded, color: scheme.error),
      ),
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.deleteAccountWarning,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('delete-account-password'),
            controller: _password,
            obscureText: true,
            enabled: !_isWorking,
            decoration: InputDecoration(
              labelText: l10n.passwordLabel,
              prefixIcon: const Icon(AppIcons.lock_outline_rounded),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('delete-account-cancel'),
          onPressed: _isWorking ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('delete-account-confirm'),
          onPressed: _isWorking || _password.text.isEmpty ? null : _confirm,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          child: _isWorking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.deleteAccountTitle),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// PROFILE ERROR MESSAGE
// -----------------------------------------------------------------------------

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                AppIcons.error_outline_rounded,
                size: 40,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
