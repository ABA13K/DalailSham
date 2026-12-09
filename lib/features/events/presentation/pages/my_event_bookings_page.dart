import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/core/widgets/centered_content.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';
import '../cubit/event_booking_cubit.dart';

/// `GET /user/damascus-week-event-bookings` — the events this reader booked.
class MyEventBookingsPage extends StatelessWidget {
  const MyEventBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocBuilder<TokenCubit, String?>(
      builder: (context, token) {
        if (token == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.myEventBookingsTitle)),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.eventSignInToBook, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/login'),
                    child: Text(l10n.signIn),
                  ),
                ],
              ),
            ),
          );
        }

        return BlocProvider(
          create: (_) =>
              MyBookingsCubit(getIt<EventRepository>())..load(locale),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                l10n.myEventBookingsTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            body: CenteredContent(
              child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                builder: (context, state) {
                  final cubit = context.read<MyBookingsCubit>();
                  switch (state.status) {
                    case MyBookingsStatus.initial:
                    case MyBookingsStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case MyBookingsStatus.failure:
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.eventError),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              key: const ValueKey('my-bookings-retry'),
                              onPressed: () => cubit.load(locale),
                              icon: const Icon(AppIcons.refresh_rounded),
                              label: Text(l10n.retry),
                            ),
                          ],
                        ),
                      );
                    case MyBookingsStatus.ready:
                      break;
                  }

                  if (state.bookings.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.myEventBookingsEmpty,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: state.bookings.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (index >= state.bookings.length) {
                        return OutlinedButton.icon(
                          key: const ValueKey('my-bookings-load-more'),
                          onPressed: state.isLoadingMore
                              ? null
                              : cubit.loadMore,
                          icon: const Icon(AppIcons.expand_more_rounded),
                          label: Text(l10n.loadMore),
                        );
                      }
                      return _BookingTile(booking: state.bookings[index]);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});

  final UserEventBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final date = booking.eventStartsAt;
    final confirmed = booking.status == 'confirmed';

    return Card(
      key: ValueKey('my-booking-${booking.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.eventTitle.isEmpty
                        ? l10n.vendorEventsTitle
                        : booking.eventTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: confirmed
                        ? const Color(0xFF1B8A5A).withValues(alpha: 0.12)
                        : scheme.errorContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    confirmed
                        ? l10n.bookingStatusConfirmed
                        : l10n.bookingStatusCancelled,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: confirmed
                          ? const Color(0xFF1B8A5A)
                          : scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (booking.serviceName != null) ...[
              const SizedBox(height: 4),
              Text(
                booking.serviceName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (date != null) ...[
              const SizedBox(height: 6),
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
                      '${localizations.formatMediumDate(date)} · '
                      '${TimeOfDay.fromDateTime(date).format(context)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Text(
              l10n.eventSeats(booking.seats),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
