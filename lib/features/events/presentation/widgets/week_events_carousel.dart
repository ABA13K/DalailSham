import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';
import '../cubit/event_booking_cubit.dart';
import '../cubit/week_events_cubit.dart';

/// The public events of the current week, as a horizontal rail on the home
/// page. It draws nothing while there is nothing to show.
class WeekEventsCarousel extends StatelessWidget {
  const WeekEventsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (_) => WeekEventsCubit(getIt<EventRepository>())..load(locale),
      child: BlocBuilder<WeekEventsCubit, WeekEventsState>(
        builder: (context, state) {
          if (state.status != WeekEventsStatus.ready || state.events.isEmpty) {
            return const SizedBox.shrink();
          }

          final theme = Theme.of(context);
          return Padding(
            padding: const EdgeInsetsDirectional.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.emoji_events_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.vendorEventsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                  child: Text(
                    l10n.weekEventsIntro,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                SizedBox(
                  height:
                      284 +
                      (MediaQuery.textScalerOf(context).scale(14) / 14 - 1) *
                          90,
                  child: _WeekEventsPager(events: state.events),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeekEventsPager extends StatefulWidget {
  const _WeekEventsPager({required this.events});

  final List<WeekEvent> events;

  @override
  State<_WeekEventsPager> createState() => _WeekEventsPagerState();
}

class _WeekEventsPagerState extends State<_WeekEventsPager> {
  late final PageController _controller = PageController(
    viewportFraction: 0.88,
  );
  int _index = 0;

  @override
  void didUpdateWidget(covariant _WeekEventsPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.events.length) {
      _index = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final nextIcon = isRtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;
    final previousIcon = isRtl
        ? Icons.chevron_right_rounded
        : Icons.chevron_left_rounded;

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            key: const ValueKey('week-events-pager'),
            controller: _controller,
            onPageChanged: (index) => setState(() => _index = index),
            itemCount: widget.events.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: index == 0 ? 16 : 6,
                end: 6,
              ),
              child: _WeekEventCard(
                event: widget.events[index],
                onBooked: () => context.read<WeekEventsCubit>().refresh(),
              ),
            ),
          ),
        ),
        if (widget.events.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).previousPageTooltip,
                  onPressed: _index > 0
                      ? () => _controller.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        )
                      : null,
                  icon: Icon(previousIcon, size: 18),
                ),
                Text(
                  '${_index + 1} / ${widget.events.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  onPressed: _index < widget.events.length - 1
                      ? () => _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        )
                      : null,
                  icon: Icon(nextIcon, size: 18),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WeekEventCard extends StatelessWidget {
  const _WeekEventCard({required this.event, required this.onBooked});

  final WeekEvent event;
  final VoidCallback onBooked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final image = event.image ?? event.service?.mainImage;
    final remaining = event.remainingBookingSlots ?? 0;
    final canBook = event.acceptsBookings && remaining > 0;

    return Card(
      key: ValueKey('week-event-${event.id}'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 106,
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
                      size: 40,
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
                        AppIcons.emoji_events_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                if (event.price != null)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${event.price!.toStringAsFixed(0)} '
                        '${l10n.currencySyp}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (event.service != null)
                    Row(
                      children: [
                        Icon(
                          AppIcons.storefront_rounded,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.service!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        AppIcons.schedule_rounded,
                        size: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${localizations.formatMediumDate(event.startsAt)}'
                          ' · '
                          '${TimeOfDay.fromDateTime(event.startsAt).format(context)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          remaining > 0
                              ? l10n.eventRemainingSeats(remaining)
                              : l10n.eventFull,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: canBook
                                ? scheme.onSurfaceVariant
                                : scheme.error,
                          ),
                        ),
                      ),
                      FilledButton.tonal(
                        key: ValueKey('week-event-book-${event.id}'),
                        onPressed: canBook
                            ? () => _startBooking(context)
                            : null,
                        child: Text(l10n.bookEvent),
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

  Future<void> _startBooking(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    // A booking belongs to an account; ask for one before filling the form.
    if (context.read<TokenCubit>().state == null) {
      final goSignIn = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(AppIcons.emoji_events_rounded),
          title: Text(l10n.welcomeTitle),
          content: Text(l10n.eventSignInToBook),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const ValueKey('event-book-sign-in'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.signIn),
            ),
          ],
        ),
      );
      if (goSignIn == true && context.mounted) context.push('/login');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final booked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider(
        create: (_) => EventBookingCubit(getIt<EventRepository>()),
        child: _BookingSheet(event: event),
      ),
    );
    if (booked != true || !context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.eventBookingConfirmed)));
    onBooked();
  }
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.event});

  final WeekEvent event;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  late final int _limit = (widget.event.remainingBookingSlots ?? 1).clamp(
    1,
    10,
  );
  final TextEditingController _notes = TextEditingController();
  int _seats = 1;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final event = widget.event;

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.eventBookingSheetTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text(l10n.eventSeats(_seats))),
                  IconButton.filledTonal(
                    key: const ValueKey('event-seats-less'),
                    onPressed: _seats > 1
                        ? () => setState(() => _seats--)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const ValueKey('event-seats-more'),
                    onPressed: _seats < _limit
                        ? () => setState(() => _seats++)
                        : null,
                    icon: const Icon(AppIcons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('event-booking-notes'),
                controller: _notes,
                maxLines: 2,
                decoration: InputDecoration(labelText: l10n.eventNotesLabel),
              ),
              const SizedBox(height: 16),
              BlocBuilder<EventBookingCubit, EventBookingState>(
                builder: (context, state) {
                  final cubit = context.read<EventBookingCubit>();
                  return FilledButton(
                    key: const ValueKey('event-confirm-booking'),
                    onPressed: state.isBusy
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final locale = Localizations.localeOf(
                              context,
                            ).languageCode;
                            final notes = _notes.text.trim();
                            final message = await cubit.book(
                              eventId: event.id,
                              seats: _seats,
                              notes: notes.isEmpty ? null : notes,
                              locale: locale,
                            );
                            if (!context.mounted) return;
                            if (message == null) {
                              Navigator.of(context).pop(true);
                              return;
                            }
                            messenger
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(content: Text(message)));
                          },
                    child: state.isBusy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.eventConfirmBooking),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
