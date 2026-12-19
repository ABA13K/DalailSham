import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/core/widgets/app_network_image.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';
import '../cubit/event_booking_cubit.dart';
import '../cubit/week_events_cubit.dart';

/// The public events of the current week on the home page.
class WeekEventsCarousel extends StatelessWidget {
  const WeekEventsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocProvider(
      key: ValueKey('week-events-$locale'),
      create: (_) => WeekEventsCubit(getIt<EventRepository>())..load(locale),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 20, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [colors.primary, colors.tertiary],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(
                        color: colors.primary.withValues(alpha: .22),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      )],
                    ),
                    child: Icon(AppIcons.emoji_events_rounded,
                        color: colors.onPrimary, size: 23),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.vendorEventsTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            )),
                        const SizedBox(height: 3),
                        Text(l10n.weekEventsIntro,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<WeekEventsCubit, WeekEventsState>(
              builder: (context, state) {
                if (state.status == WeekEventsStatus.initial ||
                    state.status == WeekEventsStatus.loading) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.status == WeekEventsStatus.failure) {
                  return _EventsNotice(
                    icon: Icons.cloud_off_rounded,
                    message: l10n.eventError,
                    action: TextButton.icon(
                      onPressed: () => context.read<WeekEventsCubit>().load(locale),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                  );
                }
                if (state.events.isEmpty) {
                  return _EventsNotice(
                    icon: Icons.event_available_rounded,
                    message: l10n.weekEventsEmpty,
                  );
                }
                final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                return SizedBox(
                  height: 440 + (scale > 1 ? (scale - 1) * 245 : 0),
                  child: _WeekEventsPager(events: state.events),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EventsNotice extends StatelessWidget {
  const _EventsNotice({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .6)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: Theme.of(context).textTheme.bodyMedium)),
          if (action != null) action!,
        ],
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
    final state = context.watch<WeekEventsCubit>().state;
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
            onPageChanged: (index) {
              setState(() => _index = index);
              if (index >= widget.events.length - 2) {
                context.read<WeekEventsCubit>().loadMore();
              }
            },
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
        if (widget.events.length > 1 || state.hasMore)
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
                SizedBox(
                  width: 72,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        end: (_index + 1) / widget.events.length,
                      ),
                      duration: const Duration(milliseconds: 260),
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 4,
                        backgroundColor: Theme.of(context)
                            .colorScheme.primary.withValues(alpha: .12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${_index + 1} / ${widget.events.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  onPressed: _index < widget.events.length - 1
                      ? () => _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        )
                      : state.hasMore && !state.isLoadingMore
                          ? () => context.read<WeekEventsCubit>().loadMore()
                          : null,
                  icon: state.isLoadingMore && _index == widget.events.length - 1
                      ? const SizedBox.square(dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(nextIcon, size: 18),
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

    const fallback = _EventArtwork();
    final date = localizations.formatMediumDate(event.startsAt);
    final time = TimeOfDay.fromDateTime(event.startsAt).format(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final extraImageHeight = textScale > 1 ? (textScale - 1) * 55 : 0.0;

    return Container(
      key: ValueKey('week-event-${event.id}'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .6)),
        boxShadow: [BoxShadow(
          color: scheme.shadow.withValues(alpha: .10),
          blurRadius: 24, offset: const Offset(0, 8),
        )],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 190 + extraImageHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image == null || image.trim().isEmpty)
                  fallback
                else
                  AppNetworkImage(url: image, fit: BoxFit.cover,
                      placeholder: fallback, fallback: fallback),
                const DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    stops: [0, .48, 1],
                    colors: [Color(0x66051224), Color(0x16051224), Color(0xED051224)],
                  ),
                )),
                PositionedDirectional(
                  top: 14, start: 14, end: 14,
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _ImageBadge(icon: Icons.calendar_today_rounded, text: date),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  bottom: 16, start: 18, end: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 3, width: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7FCBFF),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w800,
                            height: 1.18, shadows: const [Shadow(
                              color: Colors.black54, blurRadius: 8,
                            )],
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (event.service != null) ...[
                    _EventMeta(icon: AppIcons.storefront_rounded,
                        text: event.service!.name),
                    const SizedBox(height: 6),
                  ],
                  _EventMeta(icon: AppIcons.schedule_rounded, text: time),
                  const Spacer(),
                  Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: .6)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (event.price != null) ...[
                              Text(
                                '${event.price!.toStringAsFixed(0)} ${l10n.currencySyp}',
                                key: ValueKey('week-event-price-${event.id}'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                            ],
                            Text(
                              !event.acceptsBookings || event.remainingBookingSlots == null
                                  ? l10n.eventBookingUnavailable
                                  : remaining > 0
                                      ? l10n.eventRemainingSeats(remaining)
                                      : l10n.eventFull,
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: canBook ? scheme.primary : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: ValueKey('week-event-book-${event.id}'),
                        onPressed: canBook ? () => _startBooking(context) : null,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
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

/// Branded artwork used while an event photo loads or when none is supplied.
class _EventArtwork extends StatelessWidget {
  const _EventArtwork();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF183A71), Color(0xFF177FA0), Color(0xFF121C47)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          PositionedDirectional(
            top: -90, end: -24,
            child: Container(
              width: 230, height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .13), width: 32),
              ),
            ),
          ),
          PositionedDirectional(
            top: 28, end: 48,
            child: Icon(Icons.auto_awesome_rounded,
                size: 40, color: Colors.white.withValues(alpha: .45)),
          ),
          PositionedDirectional(
            bottom: 42, start: 24,
            child: Icon(AppIcons.emoji_events_rounded,
                size: 64, color: Colors.white.withValues(alpha: .18)),
          ),
        ],
      ),
    );
  }
}

class _ImageBadge extends StatelessWidget {
  const _ImageBadge({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .6),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: .62),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: Colors.white),
      const SizedBox(width: 5),
      Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white, fontWeight: FontWeight.w700))),
    ]),
  );
}

class _EventMeta extends StatelessWidget {
  const _EventMeta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(children: [
      Icon(icon, size: 15, color: colors.primary),
      const SizedBox(width: 6),
      Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant))),
    ]);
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
