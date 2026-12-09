import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/vendor_working_hours.dart';
import '../../domain/repositories/vendor_working_hours_repository.dart';
import '../cubit/vendor_working_hours_cubit.dart';

/// The vendor's week: every day's opening and closing time, the switch that
/// closes it, the whole-week save and the one pair applied to every day.
class VendorWorkingHoursPage extends StatelessWidget {
  const VendorWorkingHoursPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return BlocProvider(
      create: (context) =>
          VendorWorkingHoursCubit(getIt<VendorWorkingHoursRepository>())
            ..load(locale),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.vendorWorkingHoursTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: CenteredContent(
          child: BlocBuilder<VendorWorkingHoursCubit, VendorWorkingHoursState>(
            builder: (context, state) => switch (state.status) {
              VendorWorkingHoursStatus.initial ||
              VendorWorkingHoursStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              VendorWorkingHoursStatus.failure => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.hoursError),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('hours-retry'),
                      onPressed: () => context
                          .read<VendorWorkingHoursCubit>()
                          .load(Localizations.localeOf(context).languageCode),
                      icon: const Icon(AppIcons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
              VendorWorkingHoursStatus.ready => _HoursBody(
                hours: state.hours,
                isBusy: state.isBusy,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _HoursBody extends StatefulWidget {
  const _HoursBody({required this.hours, required this.isBusy});

  final VendorWorkingHours hours;
  final bool isBusy;

  @override
  State<_HoursBody> createState() => _HoursBodyState();
}

class _HoursBodyState extends State<_HoursBody> {
  late List<_DayDraft> _drafts = _draftsOf(widget.hours);

  @override
  void didUpdateWidget(covariant _HoursBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Every write re-reads the week, so the drafts follow the server's answer.
    if (!identical(oldWidget.hours, widget.hours)) {
      _drafts = _draftsOf(widget.hours);
    }
  }

  static List<_DayDraft> _draftsOf(VendorWorkingHours hours) => [
    for (final day in hours.days) _DayDraft.of(day),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (_drafts.isEmpty) {
      return Center(child: Text(l10n.hoursEmpty));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    widget.hours.isOpenNow
                        ? AppIcons.schedule_rounded
                        : AppIcons.lock_clock_rounded,
                    color: widget.hours.isOpenNow
                        ? const Color(0xFF1B8A5A)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.hours.isOpenNow
                              ? l10n.hoursOpenNow
                              : l10n.hoursClosedNow,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.vendorWorkingHoursIntro,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final draft in _drafts) ...[
            _DayCard(
              draft: draft,
              isBusy: widget.isBusy,
              onToggle: (open) => _setClosed(draft, !open),
              onPickOpen: () => _pickTime(draft, opening: true),
              onPickClose: () => _pickTime(draft, opening: false),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          FilledButton.icon(
            key: const ValueKey('hours-save-all'),
            onPressed: widget.isBusy ? null : _saveWeek,
            icon: widget.isBusy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.check_rounded),
            label: Text(l10n.hoursSaveAll),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('hours-apply-all'),
            onPressed: widget.isBusy ? null : _applyAll,
            icon: const Icon(AppIcons.refresh_rounded),
            label: Text(l10n.hoursApplyAll),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(_DayDraft draft, {required bool opening}) async {
    final initial = opening ? draft.open : draft.close;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: opening
          ? AppLocalizations.of(context).hoursFrom
          : AppLocalizations.of(context).hoursTo,
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (opening) {
        draft.open = picked;
      } else {
        draft.close = picked;
      }
    });
    await _saveDay(draft);
  }

  Future<void> _setClosed(_DayDraft draft, bool closed) async {
    setState(() => draft.closed = closed);
    await _saveDay(draft);
  }

  /// A day the vendor touched is written on its own, by its id.
  Future<void> _saveDay(_DayDraft draft) async {
    final l10n = AppLocalizations.of(context);
    final message = await context.read<VendorWorkingHoursCubit>().updateDay(
      id: draft.day.id,
      openTime: draft.closed ? null : _apiTime(draft.open),
      closeTime: draft.closed ? null : _apiTime(draft.close),
      isClosed: draft.closed,
    );
    if (!mounted) return;
    _show(message ?? l10n.hoursDaySaved);

    // A refusal left the server's week unchanged; show it again as it is.
    if (message != null) setState(() => _drafts = _draftsOf(widget.hours));
  }

  Future<void> _saveWeek() async {
    final l10n = AppLocalizations.of(context);
    final edits = [
      for (final draft in _drafts)
        VendorWorkingDayEdit(
          dayEn: draft.day.dayEn,
          openTime: draft.closed ? null : _apiTime(draft.open),
          closeTime: draft.closed ? null : _apiTime(draft.close),
          isClosed: draft.closed,
        ),
    ];

    final message = await context.read<VendorWorkingHoursCubit>().saveDays(
      edits,
    );
    if (!mounted) return;
    _show(message ?? l10n.hoursSaved);
  }

  Future<void> _applyAll() async {
    final l10n = AppLocalizations.of(context);
    final source = _drafts.firstWhere(
      (draft) => !draft.closed,
      orElse: () => _drafts.first,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.hoursApplyAll),
        content: Text(l10n.hoursApplyAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('hours-apply-all-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.hoursApplyAll),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final message = await context.read<VendorWorkingHoursCubit>().applyAll(
      openTime: source.closed ? null : _apiTime(source.open),
      closeTime: source.closed ? null : _apiTime(source.close),
      isClosed: source.closed,
    );
    if (!mounted) return;
    _show(message ?? l10n.hoursApplied);
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String _apiTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

class _DayDraft {
  _DayDraft({
    required this.day,
    required this.open,
    required this.close,
    required this.closed,
  });

  final VendorWorkingDay day;
  TimeOfDay open;
  TimeOfDay close;
  bool closed;

  factory _DayDraft.of(VendorWorkingDay day) => _DayDraft(
    day: day,
    open: _timeOf(day.openLabel, const TimeOfDay(hour: 9, minute: 0)),
    close: _timeOf(day.closeLabel, const TimeOfDay(hour: 22, minute: 0)),
    closed: day.isClosed,
  );

  static TimeOfDay _timeOf(String? value, TimeOfDay fallback) {
    if (value == null) return fallback;
    final parts = value.split(':');
    final hour = int.tryParse(parts.first);
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (hour == null || minute == null) return fallback;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return fallback;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.draft,
    required this.isBusy,
    required this.onToggle,
    required this.onPickOpen,
    required this.onPickClose,
  });

  final _DayDraft draft;
  final bool isBusy;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickOpen;
  final VoidCallback onPickClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = draft.day;
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    day.dayLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  draft.closed ? l10n.hoursClosed : l10n.hoursOpen,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: draft.closed
                        ? scheme.onSurfaceVariant
                        : const Color(0xFF1B8A5A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Switch(
                  key: ValueKey('hours-day-${day.id}-toggle'),
                  value: !draft.closed,
                  onChanged: isBusy ? null : onToggle,
                ),
              ],
            ),
            if (!draft.closed)
              Row(
                children: [
                  Expanded(
                    child: _TimeButton(
                      key: ValueKey('hours-day-${day.id}-open'),
                      label: l10n.hoursFrom,
                      time: draft.open,
                      onPressed: isBusy ? null : onPickOpen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TimeButton(
                      key: ValueKey('hours-day-${day.id}-close'),
                      label: l10n.hoursTo,
                      time: draft.close,
                      onPressed: isBusy ? null : onPickClose,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    super.key,
    required this.label,
    required this.time,
    required this.onPressed,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(AppIcons.access_time_rounded, size: 18),
      label: Text(
        '$label ${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
