import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/widgets/centered_content.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';
import '../cubit/vendor_bookings_cubit.dart';

/// `GET /vendor/damascus-week-events/{id}/bookings` — who is coming.
class VendorEventBookingsPage extends StatelessWidget {
  const VendorEventBookingsPage({
    super.key,
    required this.eventId,
    this.eventTitle = '',
  });

  final int eventId;
  final String eventTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (_) =>
          VendorBookingsCubit(getIt<VendorEventRepository>())
            ..load(eventId: eventId, locale: locale, title: eventTitle),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.eventBookingsTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: CenteredContent(
          child: BlocBuilder<VendorBookingsCubit, VendorBookingsState>(
            builder: (context, state) {
              final cubit = context.read<VendorBookingsCubit>();
              switch (state.status) {
                case VendorBookingsStatus.initial:
                case VendorBookingsStatus.loading:
                  return const Center(child: CircularProgressIndicator());
                case VendorBookingsStatus.failure:
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.eventError),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          key: const ValueKey('bookings-retry'),
                          onPressed: () => cubit.load(
                            eventId: eventId,
                            locale: locale,
                            title: eventTitle,
                          ),
                          icon: const Icon(AppIcons.refresh_rounded),
                          label: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                case VendorBookingsStatus.ready:
                  break;
              }

              if (state.bookings.isEmpty) {
                return Center(
                  child: Text(
                    l10n.eventNoBookings,
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            state.eventTitle.isEmpty
                                ? l10n.eventBookingsTitle
                                : state.eventTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          l10n.eventBookingsCount(state.total),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount:
                          state.bookings.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index >= state.bookings.length) {
                          return OutlinedButton.icon(
                            key: const ValueKey('bookings-load-more'),
                            onPressed: state.isLoadingMore
                                ? null
                                : cubit.loadMore,
                            icon: const Icon(AppIcons.expand_more_rounded),
                            label: Text(l10n.loadMore),
                          );
                        }
                        return _BookingCard(booking: state.bookings[index]);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final VendorEventBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);

    return Card(
      key: ValueKey('booking-${booking.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    AppIcons.person_rounded,
                    color: scheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    booking.guestName.isEmpty
                        ? l10n.reviewAnonymous
                        : booking.guestName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l10n.eventSeats(booking.seats),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (booking.guestMobile != null || booking.guestEmail != null)
              Text(
                [
                  booking.guestMobile,
                  booking.guestEmail,
                ].whereType<String>().join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (booking.notes != null) ...[
              const SizedBox(height: 4),
              Text(
                booking.notes!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 6),
            Text(
              '${localizations.formatMediumDate(booking.createdAt)} · '
              '${TimeOfDay.fromDateTime(booking.createdAt).format(context)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
