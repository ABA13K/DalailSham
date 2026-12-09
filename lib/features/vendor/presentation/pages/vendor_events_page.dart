import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/widgets/centered_content.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';
import '../cubit/vendor_events_cubit.dart';

/// The vendor's week of events as a carousel: one card at a time, with the
/// edit, bookings and delete actions on it.
class VendorEventsPage extends StatelessWidget {
  const VendorEventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (_) =>
          VendorEventsCubit(getIt<VendorEventRepository>())..load(locale),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.vendorEventsTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                key: const ValueKey('events-add'),
                tooltip: l10n.addEvent,
                onPressed: () async {
                  await context.push('/vendor/events/form');
                  if (context.mounted) {
                    context.read<VendorEventsCubit>().refresh();
                  }
                },
                icon: const Icon(AppIcons.add_rounded),
              ),
            ],
          ),
          body: CenteredContent(child: _EventsBody(locale: locale)),
        ),
      ),
    );
  }
}

class _EventsBody extends StatefulWidget {
  const _EventsBody({required this.locale});

  final String locale;

  @override
  State<_EventsBody> createState() => _EventsBodyState();
}

class _EventsBodyState extends State<_EventsBody> {
  late final PageController _controller = PageController(
    viewportFraction: 0.86,
  );
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<VendorEventsCubit, VendorEventsState>(
      builder: (context, state) {
        final cubit = context.read<VendorEventsCubit>();
        switch (state.status) {
          case VendorEventsStatus.initial:
          case VendorEventsStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case VendorEventsStatus.failure:
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.eventError),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('events-retry'),
                    onPressed: cubit.refresh,
                    icon: const Icon(AppIcons.refresh_rounded),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          case VendorEventsStatus.ready:
            break;
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    key: const ValueKey('events-filter-all'),
                    label: Text(l10n.eventFilterAll),
                    selected: state.statusFilter == null,
                    onSelected: (_) => cubit.load(widget.locale),
                  ),
                  ChoiceChip(
                    key: const ValueKey('events-filter-pending'),
                    label: Text(l10n.eventStatusPending),
                    selected: state.statusFilter == 'pending',
                    onSelected: (_) =>
                        cubit.load(widget.locale, status: 'pending'),
                  ),
                  ChoiceChip(
                    key: const ValueKey('events-filter-approved'),
                    label: Text(l10n.eventStatusApproved),
                    selected: state.statusFilter == 'approved',
                    onSelected: (_) =>
                        cubit.load(widget.locale, status: 'approved'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.events.isEmpty
                  ? _Empty(onAdd: () => _openForm(context))
                  : Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            key: ValueKey(state.statusFilter),
                            controller: _controller,
                            onPageChanged: (index) =>
                                setState(() => _index = index),
                            itemCount: state.events.length,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 8,
                              ),
                              child: _EventCard(
                                event: state.events[index],
                                onEdit: () =>
                                    _openForm(context, state.events[index]),
                                onBookings: () =>
                                    _openBookings(context, state.events[index]),
                                onDelete: () => _confirmDelete(
                                  context,
                                  state.events[index],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (state.events.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${_index + 1} / ${state.events.length}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        if (state.hasMore)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutlinedButton.icon(
                              key: const ValueKey('events-load-more'),
                              onPressed: state.isLoadingMore
                                  ? null
                                  : cubit.loadMore,
                              icon: const Icon(AppIcons.expand_more_rounded),
                              label: Text(l10n.loadMore),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  void _openForm(BuildContext context, [VendorEvent? event]) {
    final cubit = context.read<VendorEventsCubit>();
    context
        .push('/vendor/events/form', extra: event)
        .then((_) => cubit.refresh());
  }

  void _openBookings(BuildContext context, VendorEvent event) {
    context.push('/vendor/events/bookings', extra: event);
  }

  Future<void> _confirmDelete(BuildContext context, VendorEvent event) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<VendorEventsCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.eventDeleteQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('event-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteEvent),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final message = await cubit.delete(event.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message ?? l10n.eventDeleted)));
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.emoji_events_rounded,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 10),
          Text(l10n.vendorEventsIntro, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(AppIcons.add_rounded),
            label: Text(l10n.addEvent),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onEdit,
    required this.onBookings,
    required this.onDelete,
  });

  final VendorEvent event;
  final VoidCallback onEdit;
  final VoidCallback onBookings;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final image = event.image;

    final dateLine =
        '${localizations.formatMediumDate(event.startsAt)} · '
        '${TimeOfDay.fromDateTime(event.startsAt).format(context)}';

    return Card(
      key: ValueKey('event-card-${event.id}'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image == null || image.isEmpty)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [scheme.primary, scheme.primaryContainer],
                      ),
                    ),
                    child: Icon(
                      AppIcons.emoji_events_rounded,
                      size: 46,
                      color: scheme.onPrimary.withValues(alpha: 0.85),
                    ),
                  )
                else
                  Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: scheme.primaryContainer,
                      child: Icon(
                        AppIcons.broken_image_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  child: _StatusBadge(status: event.status),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        AppIcons.schedule_rounded,
                        size: 15,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          dateLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      if (event.price != null)
                        Text(
                          '${event.price!.toStringAsFixed(0)} '
                          '${l10n.currencySyp}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (event.remainingBookingSlots != null)
                        Text(
                          l10n.eventRemainingSeats(
                            event.remainingBookingSlots!,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      IconButton(
                        key: ValueKey('event-edit-${event.id}'),
                        tooltip: l10n.editEvent,
                        onPressed: onEdit,
                        icon: const Icon(AppIcons.edit_outlined),
                      ),
                      IconButton(
                        key: ValueKey('event-bookings-${event.id}'),
                        tooltip: l10n.eventBookingsTitle,
                        onPressed: onBookings,
                        icon: const Icon(AppIcons.group_rounded),
                      ),
                      const Spacer(),
                      IconButton(
                        key: ValueKey('event-delete-${event.id}'),
                        tooltip: l10n.deleteEvent,
                        onPressed: onDelete,
                        color: scheme.error,
                        icon: const Icon(AppIcons.delete_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (status) {
      'approved' => (l10n.eventStatusApproved, const Color(0xFF1B8A5A)),
      'rejected' => (l10n.eventStatusRejected, scheme.error),
      _ => (l10n.eventStatusPending, const Color(0xFFB26A00)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
