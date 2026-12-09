import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/settings/presentation/locale_cubit.dart';
import '../core/settings/presentation/theme_cubit.dart';
import '../core/settings/presentation/token_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/services/domain/entities/service_scope.dart';
import '../features/services/presentation/pages/services_page.dart';
import '../features/tutorial/presentation/tutorial_cubit.dart';
import '../l10n/generated/app_localizations.dart';

/// Lets a page open the one drawer that lives on the app shell, so the drawer
/// slides over the whole screen — the bottom bar included — instead of only
/// covering the body of the page that asked for it.
class AppShellDrawer extends InheritedWidget {
  const AppShellDrawer({
    super.key,
    required this.openDrawer,
    required super.child,
  });

  final VoidCallback openDrawer;

  static AppShellDrawer? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellDrawer>();

  @override
  bool updateShouldNotify(AppShellDrawer oldWidget) =>
      openDrawer != oldWidget.openDrawer;
}

/// Navigation drawer holding the account and the app-wide preferences:
/// favorites, language, theme and the guided tour.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // The logo stays at the top while the rows below scroll.
            _DrawerHeader(title: l10n.appTitle, tagline: l10n.appTagline),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),
                  const _AccountSection(),
                  ListTile(
                    key: const ValueKey('drawer-favorites'),
                    leading: Icon(
                      AppIcons.favorite_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.favoritesTitle),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push(
                        '/services',
                        extra: ServicesRouteArgs(
                          scope: ServiceScope.favorites,
                          title: l10n.favoritesTitle,
                        ),
                      );
                    },
                  ),
                  ListTile(
                    key: const ValueKey('drawer-event-bookings'),
                    leading: Icon(
                      AppIcons.emoji_events_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.myEventBookingsTitle),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/events/bookings');
                    },
                  ),
                  ListTile(
                    key: const ValueKey('drawer-language'),
                    leading: Icon(
                      AppIcons.translate_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.language),
                    subtitle: Text(l10n.changeLanguage),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      final localeCubit = context.read<LocaleCubit>();
                      Navigator.of(context).pop();
                      localeCubit.toggle();
                    },
                  ),
                  BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (context, mode) {
                      final isDark = switch (mode) {
                        ThemeMode.dark => true,
                        ThemeMode.light => false,
                        ThemeMode.system =>
                          MediaQuery.platformBrightnessOf(context) ==
                              Brightness.dark,
                      };
                      return SwitchListTile(
                        key: const ValueKey('drawer-theme'),
                        secondary: Icon(
                          isDark
                              ? AppIcons.dark_mode_rounded
                              : AppIcons.light_mode_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(l10n.darkMode),
                        value: isDark,
                        onChanged: (value) => context
                            .read<ThemeCubit>()
                            .setMode(value ? ThemeMode.dark : ThemeMode.light),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const ValueKey('drawer-tutorial'),
                    leading: Icon(
                      AppIcons.school_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.tutorialMenu),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      final tutorialCubit = context.read<TutorialCubit>();
                      Navigator.of(context).pop();
                      tutorialCubit.restart();
                    },
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      4,
                    ),
                    child: Text(
                      l10n.infoSectionTitle,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ListTile(
                    key: const ValueKey('drawer-about'),
                    leading: Icon(
                      AppIcons.info_outline_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.aboutTitle),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/about');
                    },
                  ),
                  ListTile(
                    key: const ValueKey('drawer-privacy'),
                    leading: Icon(
                      AppIcons.lock_clock_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.privacyTitle),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/privacy');
                    },
                  ),
                  ListTile(
                    key: const ValueKey('drawer-terms'),
                    leading: Icon(
                      AppIcons.article_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.termsTitle),
                    trailing: const Icon(AppIcons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/terms');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.title, required this.tagline});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(24, 28, 24, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            scheme.primary.withValues(alpha: 0.08),
            scheme.primary.withValues(alpha: 0.02),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Image.asset(
              'assets/images/Logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tagline,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The account row: login and register while signed out, the profile and a
/// sign-out once a bearer token is stored.
class _AccountSection extends StatelessWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<TokenCubit, String?>(
      builder: (context, token) => token == null
          ? Column(
              children: [
                ListTile(
                  key: const ValueKey('drawer-login'),
                  leading: Icon(
                    AppIcons.login_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.loginTitle),
                  trailing: const Icon(AppIcons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/login');
                  },
                ),
                ListTile(
                  key: const ValueKey('drawer-register'),
                  leading: Icon(
                    AppIcons.person_add_alt_1_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.registerTitle),
                  trailing: const Icon(AppIcons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/register');
                  },
                ),
                ListTile(
                  key: const ValueKey('drawer-vendor-join'),
                  leading: Icon(
                    AppIcons.storefront_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.vendorJoinTitle),
                  trailing: const Icon(AppIcons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/vendor/join-request');
                  },
                ),
                const Divider(height: 1),
              ],
            )
          : Column(
              children: [
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final user = state.user;
                    final contact = user?.contact ?? '';
                    return ListTile(
                      key: const ValueKey('drawer-account'),
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          _initials(user?.fullName),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        user?.fullName ?? l10n.accountTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: contact.isEmpty
                          ? null
                          : Text(
                              contact,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                      trailing: const Icon(AppIcons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/profile');
                      },
                    );
                  },
                ),
                // Only a vendor account owns the /vendor endpoints, so nobody
                // else is offered the row.
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) => state.user?.isVendor ?? false
                      ? ListTile(
                          key: const ValueKey('drawer-vendor'),
                          leading: Icon(
                            AppIcons.storefront_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(l10n.vendorTitle),
                          trailing: const Icon(AppIcons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.push('/vendor');
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                ListTile(
                  key: const ValueKey('drawer-chat'),
                  leading: Icon(
                    AppIcons.chat_bubble_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.conversationsTitle),
                  trailing: const Icon(AppIcons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    // The assistant lives in its own bar branch, so switch to
                    // it rather than stacking a second copy on top.
                    context.go('/chat/conversations');
                  },
                ),
                // The reader chats with services; the vendor chats with customers.
                // Each account sees only its own side.
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) => state.user?.isVendor ?? false
                      ? ListTile(
                          key: const ValueKey('drawer-customer-chat'),
                          leading: Icon(
                            AppIcons.support_agent_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(l10n.customerChatsTitle),
                          trailing: const Icon(AppIcons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.push('/vendor/service-chat');
                          },
                        )
                      : ListTile(
                          key: const ValueKey('drawer-service-chat'),
                          leading: Icon(
                            AppIcons.support_agent_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(l10n.serviceChatsTitle),
                          trailing: const Icon(AppIcons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.push('/service-chat');
                          },
                        ),
                ),
                ListTile(
                  key: const ValueKey('drawer-logout'),
                  leading: Icon(
                    AppIcons.logout_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.logout),
                  onTap: () async {
                    final auth = context.read<AuthCubit>();
                    final notifications = context.read<NotificationsCubit>();
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.of(context).pop();
                    // Drop this device from the account before the bearer token
                    // is forgotten, so its deliveries stop with the session.
                    await notifications.unregisterDevice();
                    await auth.signOut();
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.signedOut)));
                  },
                ),
                const Divider(height: 1),
              ],
            ),
    );
  }

  static String _initials(String? name) {
    final words = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    return words
        .take(2)
        .map((word) => String.fromCharCode(word.runes.first))
        .join();
  }
}
