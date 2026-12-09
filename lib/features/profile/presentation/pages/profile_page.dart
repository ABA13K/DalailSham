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
          top: false,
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
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile header
              _ProfileHeader(user: widget.user, isBusy: state.isEditingAvatar),

              // Contact information
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 12, 32, 32),
                child: _ContactRow(
                  label: l10n.labelPhone,
                  value: widget.user.contact,
                ),
              ),

              Divider(
                height: 1,
                thickness: 1,
                color: theme.dividerColor.withValues(alpha: 0.35),
              ),

              // Menu items
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    // Dark mode
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, mode) {
                        final isDark = switch (mode) {
                          ThemeMode.dark => true,
                          ThemeMode.light => false,
                          ThemeMode.system =>
                            MediaQuery.platformBrightnessOf(context) ==
                                Brightness.dark,
                        };

                        return _ProfileMenuItem(
                          key: const ValueKey('profile-dark-mode'),
                          icon: Icons.nightlight_outlined,
                          title: l10n.darkMode,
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

                    // Profile details
                    _ProfileMenuItem(
                      key: const ValueKey('profile-details-tile'),
                      icon: Icons.person_outline_rounded,
                      title: l10n.profileDetailsTitle,
                      onTap: () {
                        setState(() {
                          _showProfileDetails = !_showProfileDetails;
                        });
                      },
                      trailing: Icon(
                        _showProfileDetails
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    if (_showProfileDetails)
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 24),
                        child: _EditForm(
                          user: widget.user,
                          isSaving: state.isSaving,
                        ),
                      ),

                    // Settings
                    _ProfileMenuItem(
                      key: const ValueKey('profile-settings-tile'),
                      icon: Icons.tune_rounded,
                      title: l10n.settingsTitle,
                      onTap: () => _showSettings(context),
                    ),

                    // Logout
                    _ProfileMenuItem(
                      key: const ValueKey('profile-logout-tile'),
                      icon: Icons.logout_rounded,
                      title: l10n.logout,
                      onTap: () => _confirmLogout(context),
                      showDivider: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  // Settings bottom sheet
  void _showSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  key: const ValueKey('profile-reviews-tile'),
                  leading: const Icon(AppIcons.rate_review_rounded),
                  title: Text(l10n.myReviewsTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/profile/reviews');
                  },
                ),
                ListTile(
                  key: const ValueKey('profile-password-tile'),
                  leading: const Icon(AppIcons.lock_reset_rounded),
                  title: Text(l10n.changePasswordTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/profile/password');
                  },
                ),
                ListTile(
                  key: const ValueKey('profile-delete-tile'),
                  leading: Icon(
                    AppIcons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    l10n.deleteAccountTitle,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmDeletion(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Logout confirmation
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

  // Delete account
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
// PROFILE HEADER
// -----------------------------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user, required this.isBusy});

  final AuthUser user;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<ProfileCubit>();
    final l10n = AppLocalizations.of(context);

    // The band sits behind the picture; the column below sets the height, so a
    // large text scale grows the header instead of overflowing a fixed box.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: 0,
          end: 0,
          top: 0,
          height: 340,
          child: ColoredBox(
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF3B3568)
                : const Color(0xFFCAC5FA),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 219),

            // Avatar and its camera badge
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 188,
                  height: 188,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: user.avatar == null
                        ? _defaultAvatar(theme)
                        : Image.network(
                            user.avatar!,
                            width: 180,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _defaultAvatar(theme),
                          ),
                  ),
                ),

                if (isBusy)
                  const SizedBox(
                    width: 188,
                    height: 188,
                    child: Center(child: CircularProgressIndicator()),
                  ),

                // Change photo button
                PositionedDirectional(
                  bottom: 5,
                  end: 5,
                  child: Material(
                    color: theme.colorScheme.primary,
                    shape: const CircleBorder(),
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
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (user.avatar != null)
              TextButton(
                key: const ValueKey('profile-remove-photo'),
                onPressed: isBusy
                    ? null
                    : () {
                        _run(context, cubit.removeAvatar());
                      },
                child: Text(l10n.removePhoto),
              ),

            const SizedBox(height: 12),
          ],
        ),
      ],
    );
  }

  Widget _defaultAvatar(ThemeData theme) {
    return ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Icon(
        AppIcons.person_rounded,
        size: 85,
        color: theme.colorScheme.onPrimaryContainer,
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

// -----------------------------------------------------------------------------
// CONTACT ROW
// -----------------------------------------------------------------------------

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// PROFILE MENU ITEM
// -----------------------------------------------------------------------------

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        SizedBox(
          height: 124,
          child: InkWell(
            onTap: onTap,
            child: Row(
              children: [
                Icon(icon, size: 30, color: theme.colorScheme.onSurface),

                const SizedBox(width: 28),

                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                ?trailing,
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: theme.dividerColor.withValues(alpha: 0.35),
          ),
      ],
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

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            key: const ValueKey('profile-name'),
            controller: _fullName,
            label: l10n.fullNameLabel,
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
          ),

          const SizedBox(height: 16),

          Text(l10n.genderLabel, style: Theme.of(context).textTheme.labelLarge),

          const SizedBox(height: 8),

          SegmentedButton<AuthGender>(
            key: const ValueKey('profile-gender'),
            segments: [
              ButtonSegment(
                value: AuthGender.male,
                label: Text(l10n.genderMale),
              ),
              ButtonSegment(
                value: AuthGender.female,
                label: Text(l10n.genderFemale),
              ),
            ],
            selected: _gender == null ? {} : {_gender!},
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            onSelectionChanged: (selection) {
              if (selection.isEmpty) return;

              setState(() {
                _gender = selection.first;
              });
            },
          ),

          const SizedBox(height: 20),

          FilledButton(
            key: const ValueKey('profile-save'),
            onPressed: widget.isSaving ? null : _save,
            child: widget.isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.saveChanges),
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

    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.deleteAccountWarning),

          const SizedBox(height: 12),

          TextField(
            key: const ValueKey('delete-account-password'),
            controller: _password,
            obscureText: true,
            enabled: !_isWorking,
            decoration: InputDecoration(
              labelText: l10n.passwordLabel,
              isDense: true,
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
            backgroundColor: theme.colorScheme.error,
          ),
          child: _isWorking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}
