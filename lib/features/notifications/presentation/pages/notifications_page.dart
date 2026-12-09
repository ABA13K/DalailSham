import 'package:dali_alsham/core/icons/app_icons.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../../../../core/settings/presentation/locale_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';

/// `GET /notifications` — this device's deliveries, with the two reads the
/// backend accepts: one row tapped, or everything at once.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  /// How often the open page checks for deliveries that did not arrive as a
  /// push (for example when the device could not receive one).
  static const _pollInterval = Duration(seconds: 15);

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Opening the page always reads the newest first page, so a delivery that
    // landed while the app was closed or in the background is already here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<NotificationsCubit>();
      // A list that is already on screen is re-read in place; an empty or
      // failed one keeps its retry button instead of firing a surprise read.
      if (cubit.state.status == NotificationsStatus.ready) {
        cubit.refresh();
      }
    });
    _startPolling();
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(_pollInterval, (_) {
      if (!mounted) return;
      context.read<NotificationsCubit>().refresh();
    });
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
      context.read<NotificationsCubit>().refresh();
    } else {
      // Nothing to poll for while the page is not in front.
      _stopPolling();
    }
  }

  @override
  void dispose() {
    _stopPolling();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            buildWhen: (previous, current) =>
                previous.unread != current.unread ||
                previous.isBusy != current.isBusy,
            builder: (context, state) => state.unread > 0
                ? TextButton.icon(
                    key: const ValueKey('notifications-mark-all'),
                    onPressed: state.isBusy ? null : () => _markAll(context),
                    icon: const Icon(AppIcons.done_all_rounded, size: 20),
                    label: Text(l10n.notificationsMarkAllRead),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: BlocListener<LocaleCubit, Locale>(
        listener: (context, locale) =>
            context.read<NotificationsCubit>().load(locale: locale.languageCode),
        child: CenteredContent(
          child: Column(
            children: [
              const _NotificationPermissionBanner(),
              Expanded(
                child: BlocBuilder<NotificationsCubit, NotificationsState>(
                  builder: (context, state) => switch (state.status) {
                    NotificationsStatus.initial ||
                    NotificationsStatus.loading => const _ListShimmer(),
                    NotificationsStatus.failure => _Message(
                      icon: AppIcons.cloud_off_rounded,
                      message: l10n.notificationsError,
                      details: state.failure?.message,
                      action: FilledButton.icon(
                        key: const ValueKey('notifications-retry'),
                        onPressed: () =>
                            context.read<NotificationsCubit>().retry(),
                        icon: const Icon(AppIcons.refresh_rounded),
                        label: Text(l10n.retry),
                      ),
                    ),
                    NotificationsStatus.ready => state.recipients.isEmpty
                        ? const _Message(icon: AppIcons.notifications_none_rounded)
                        : _NotificationList(state: state),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _markAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final message = await context.read<NotificationsCubit>().markAllRead();
    if (!context.mounted) return;
    _snack(context, message ?? l10n.notificationsMarkedAll);
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.state});

  final NotificationsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return RefreshIndicator(
      onRefresh: () =>
          context.read<NotificationsCubit>().load(locale: locale),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: state.recipients.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == state.recipients.length) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FilledButton.tonal(
                key: const ValueKey('notifications-load-more'),
                onPressed: state.isLoadingMore
                    ? null
                    : () => context.read<NotificationsCubit>().loadMore(),
                child: state.isLoadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.loadMore),
              ),
            );
          }
          final recipient = state.recipients[index];
          return _NotificationCard(
            key: ValueKey('notification-${recipient.recipientId}'),
            recipient: recipient,
            locale: locale,
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    super.key,
    required this.recipient,
    required this.locale,
  });

  final NotificationRecipient recipient;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final notification = recipient.notification;
    final createdAt = recipient.createdAt;
    final unread = !recipient.isRead;

    return Card(
      margin: EdgeInsets.zero,
      color: unread ? scheme.primaryContainer.withValues(alpha: 0.35) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _read(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: _Thumb(url: notification.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (createdAt != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        DateFormat.yMMMd(locale).add_jm().format(createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _read(BuildContext context) async {
    final message = await context.read<NotificationsCubit>().markRead(
      recipient.recipientId,
    );
    if (message == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.primaryContainer],
        ),
      ),
      child: Icon(
        AppIcons.notifications_rounded,
        size: 26,
        color: scheme.onPrimary.withValues(alpha: 0.8),
      ),
    );
    final imageUrl = url;
    if (imageUrl == null) return fallback;
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const ShimmerBox(),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, this.message, this.details, this.action});

  final IconData icon;
  final String? message;
  final String? details;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = message ?? l10n.notificationsEmpty;
    final extra = details?.trim();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: scheme.outline),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (extra != null && extra.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                extra,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _ListShimmer extends StatelessWidget {
  const _ListShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const ShimmerBox(height: 96, borderRadius: 16),
    );
  }
}

/// A reminder shown while Android notifications are denied, with the one tap
/// that asks for them again.
class _NotificationPermissionBanner extends StatefulWidget {
  const _NotificationPermissionBanner();

  @override
  State<_NotificationPermissionBanner> createState() =>
      _NotificationPermissionBannerState();
}

class _NotificationPermissionBannerState
    extends State<_NotificationPermissionBanner> {
  bool _checked = false;
  bool _enabled = true;

  AndroidFlutterLocalNotificationsPlugin? get _android {
    if (!Platform.isAndroid) return null;
    return FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
  }

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    try {
      final enabled = await _android?.areNotificationsEnabled() ?? true;
      if (!mounted) return;
      setState(() {
        _enabled = enabled;
        _checked = true;
      });
    } catch (_) {
      if (mounted) setState(() => _checked = true);
    }
  }

  Future<void> _ask() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _android?.requestNotificationsPermission();
    } catch (_) {}
    await _read();
    if (!mounted || _enabled) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.notificationsPermissionDenied),
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: Geolocator.openAppSettings,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked || _enabled) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        color: scheme.errorContainer,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
          child: Row(
            children: [
              Icon(
                AppIcons.notifications_off_rounded,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.notificationsPermissionOff,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const ValueKey('notifications-allow'),
                onPressed: _ask,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onErrorContainer,
                ),
                child: Text(l10n.notificationsAllow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
