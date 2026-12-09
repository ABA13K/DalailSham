import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/translation/auto_translation.dart';
import 'package:dali_alsham/core/widgets/centered_content.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/widgets/auth_widgets.dart';
import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';
import '../cubit/vendor_event_cubit.dart';

/// `POST /vendor/damascus-week-events` and its `PUT` twin — one event of the
/// vendor's week, added when no [event] is handed over and rewritten when one
/// is.
class VendorEventFormPage extends StatelessWidget {
  const VendorEventFormPage({super.key, this.event});

  final VendorEvent? event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = event != null;

    return BlocProvider(
      create: (_) => VendorEventCubit(getIt<VendorEventRepository>()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isEdit ? l10n.editEvent : l10n.addEvent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: CenteredContent(child: _EventForm(event: event)),
      ),
    );
  }
}

/// One extra the vendor offers with the event.
class _FeatureRow {
  _FeatureRow({String ar = '', String en = ''})
    : nameAr = TextEditingController(text: ar),
      nameEn = TextEditingController(text: en) {
    auto = AutoTranslation(source: nameAr, target: nameEn)..start();
  }

  final TextEditingController nameAr;
  final TextEditingController nameEn;
  late final AutoTranslation auto;

  Future<void> settle() => auto.settle();

  void dispose() {
    auto.dispose();
    nameAr.dispose();
    nameEn.dispose();
  }
}

class _EventForm extends StatefulWidget {
  const _EventForm({this.event});

  final VendorEvent? event;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  static const _textCeiling = 255;
  static const _longCeiling = 5000;
  static const _priceCeiling = 99999999.99;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleAr;
  late final TextEditingController _titleEn;
  late final TextEditingController _descriptionAr;
  late final TextEditingController _descriptionEn;
  late final TextEditingController _infoAr;
  late final TextEditingController _infoEn;
  late final TextEditingController _price;
  late final TextEditingController _image;
  late final TextEditingController _maxBookings;

  late final AutoTranslation _titleAuto;
  late final AutoTranslation _descriptionAuto;
  late final AutoTranslation _infoAuto;

  /// The week is about to start, so a new event opens on the next full hour.
  late DateTime _starts;
  late DateTime _ends;

  final List<_FeatureRow> _features = [];
  late bool _active;

  static DateTime _nextHour() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  static String _plainPrice(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  @override
  void initState() {
    super.initState();
    final event = widget.event;

    _titleAr = TextEditingController(text: event?.editTitleAr ?? '');
    _titleEn = TextEditingController(text: event?.editTitleEn ?? '');
    _descriptionAr = TextEditingController(
      text: event?.editDescriptionAr ?? '',
    );
    _descriptionEn = TextEditingController(
      text: event?.editDescriptionEn ?? '',
    );
    _infoAr = TextEditingController(text: event?.editInfoAr ?? '');
    _infoEn = TextEditingController(text: event?.editInfoEn ?? '');
    _price = TextEditingController(
      text: event?.price == null ? '' : _plainPrice(event!.price!),
    );
    _image = TextEditingController(text: event?.image ?? '');
    _maxBookings = TextEditingController(
      text: event?.maxBookings?.toString() ?? '',
    );

    _starts = event?.startsAt ?? _nextHour();
    _ends = event?.endsAt ?? _starts.add(const Duration(hours: 2));
    _active = event?.isActive ?? true;

    for (final feature in event?.features ?? const <VendorEventFeature>[]) {
      _features.add(
        _FeatureRow(
          ar: feature.nameAr,
          en: feature.nameEn ?? feature.name ?? '',
        ),
      );
    }
    if (_features.isEmpty) _features.add(_FeatureRow());

    _titleAuto = AutoTranslation(source: _titleAr, target: _titleEn)..start();
    _descriptionAuto = AutoTranslation(
      source: _descriptionAr,
      target: _descriptionEn,
    )..start();
    _infoAuto = AutoTranslation(source: _infoAr, target: _infoEn)..start();
  }

  @override
  void dispose() {
    _titleAuto.dispose();
    _descriptionAuto.dispose();
    _infoAuto.dispose();
    for (final controller in [
      _titleAr,
      _titleEn,
      _descriptionAr,
      _descriptionEn,
      _infoAr,
      _infoEn,
      _price,
      _image,
      _maxBookings,
    ]) {
      controller.dispose();
    }
    for (final feature in _features) {
      feature.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final l10n = AppLocalizations.of(context);
    final current = start ? _starts : _ends;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 3),
      helpText: l10n.eventChooseDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final next = DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      );
      if (start) {
        _starts = next;
      } else {
        _ends = next;
      }
    });
  }

  Future<void> _pickTime({required bool start}) async {
    final l10n = AppLocalizations.of(context);
    final current = start ? _starts : _ends;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
      helpText: l10n.eventChooseTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final next = DateTime(
        current.year,
        current.month,
        current.day,
        picked.hour,
        picked.minute,
      );
      if (start) {
        _starts = next;
      } else {
        _ends = next;
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<VendorEventCubit>();
    final router = GoRouter.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    // The English lines are filled before the payload is read.
    await _titleAuto.settle();
    await _descriptionAuto.settle();
    await _infoAuto.settle();
    for (final feature in _features) {
      await feature.settle();
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_ends.isAfter(_starts)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.eventEndBeforeStart)));
      return;
    }

    final features = [
      for (final feature in _features)
        if (feature.nameAr.text.trim().isNotEmpty)
          VendorEventFeature(
            nameAr: feature.nameAr.text.trim(),
            nameEn: _text(feature.nameEn.text),
          ),
    ];

    final message = await cubit.save(
      edit: VendorEventEdit(
        titleAr: _titleAr.text.trim(),
        titleEn: _text(_titleEn.text),
        descriptionAr: _text(_descriptionAr.text),
        descriptionEn: _text(_descriptionEn.text),
        startsAt: _starts,
        endsAt: _ends,
        eventInfoAr: _text(_infoAr.text),
        eventInfoEn: _text(_infoEn.text),
        price: double.tryParse(_price.text.trim()),
        image: _text(_image.text),
        maxBookings: int.tryParse(_maxBookings.text.trim()),
        isActive: _active,
        features: features,
      ),
      locale: locale,
      id: widget.event?.id,
    );
    if (!mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message ??
                (widget.event == null ? l10n.eventSaved : l10n.eventUpdated),
          ),
        ),
      );
    if (message == null) router.pop();
  }

  static String? _text(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _addFeature() {
    setState(() => _features.add(_FeatureRow()));
  }

  void _removeFeature(int index) {
    if (_features.length <= 1) return;
    setState(() => _features.removeAt(index).dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    String? checkShort(String? value) =>
        (value?.length ?? 0) > _textCeiling ? l10n.tooLong : null;
    String? checkLong(String? value) =>
        (value?.length ?? 0) > _longCeiling ? l10n.tooLong : null;
    String? checkRequired(String? value) =>
        value == null || value.trim().isEmpty ? l10n.fieldRequired : null;
    String? checkPrice(String? value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      final parsed = double.tryParse(text);
      return parsed == null || parsed < 0 || parsed > _priceCeiling
          ? l10n.invalidPrice
          : null;
    }

    String? checkBookings(String? value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      final parsed = int.tryParse(text);
      return parsed == null || parsed < 1 ? l10n.invalidQuantity : null;
    }

    String? checkImage(String? value) {
      final text = _text(value ?? '');
      if (text == null) return null;
      final uri = Uri.tryParse(text);
      return uri != null && (uri.isScheme('http') || uri.isScheme('https'))
          ? null
          : l10n.invalidUrl;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.vendorEventsIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            AuthTextField(
              key: const ValueKey('event-title-ar'),
              controller: _titleAr,
              label: l10n.nameArabicLabel,
              validator: (value) => checkRequired(value) ?? checkShort(value),
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-title-en'),
              controller: _titleEn,
              label: l10n.nameEnglishLabel,
              validator: checkShort,
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-description-ar'),
              controller: _descriptionAr,
              label: l10n.descriptionArabicLabel,
              maxLines: 3,
              validator: checkLong,
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-description-en'),
              controller: _descriptionEn,
              label: l10n.descriptionEnglishLabel,
              maxLines: 3,
              validator: checkLong,
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-info-ar'),
              controller: _infoAr,
              label: l10n.eventInfoArabicLabel,
              maxLines: 3,
              validator: checkLong,
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-info-en'),
              controller: _infoEn,
              label: l10n.eventInfoEnglishLabel,
              maxLines: 3,
              validator: checkLong,
            ),
            const SizedBox(height: 16),
            _DateRow(
              label: l10n.eventStartsAt,
              date: _starts,
              dateKey: const ValueKey('event-start-date'),
              timeKey: const ValueKey('event-start-time'),
              onDate: () => _pickDate(start: true),
              onTime: () => _pickTime(start: true),
            ),
            const SizedBox(height: 10),
            _DateRow(
              label: l10n.eventEndsAt,
              date: _ends,
              dateKey: const ValueKey('event-end-date'),
              timeKey: const ValueKey('event-end-time'),
              onDate: () => _pickDate(start: false),
              onTime: () => _pickTime(start: false),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AuthTextField(
                    key: const ValueKey('event-price'),
                    controller: _price,
                    label: l10n.priceLabel,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: checkPrice,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AuthTextField(
                    key: const ValueKey('event-max-bookings'),
                    controller: _maxBookings,
                    label: l10n.eventMaxBookingsLabel,
                    keyboardType: const TextInputType.numberWithOptions(),
                    validator: checkBookings,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AuthTextField(
              key: const ValueKey('event-image'),
              controller: _image,
              label: l10n.eventImageLabel,
              keyboardType: TextInputType.url,
              validator: checkImage,
            ),
            SwitchListTile(
              key: const ValueKey('event-active'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.activeLabel),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.eventFeaturesTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < _features.length; index++) ...[
              _FeatureField(
                index: index,
                row: _features[index],
                onRemove: _features.length > 1
                    ? () => _removeFeature(index)
                    : null,
              ),
              const SizedBox(height: 10),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('event-add-feature'),
                onPressed: _addFeature,
                icon: const Icon(AppIcons.add_rounded),
                label: Text(l10n.addEventFeature),
              ),
            ),
            const SizedBox(height: 12),
            BlocBuilder<VendorEventCubit, VendorEventState>(
              builder: (context, state) => FilledButton(
                key: const ValueKey('event-save'),
                onPressed: state.isBusy ? null : _save,
                child: state.isBusy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.addEvent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.date,
    required this.dateKey,
    required this.timeKey,
    required this.onDate,
    required this.onTime,
  });

  final String label;
  final DateTime date;
  final Key dateKey;
  final Key timeKey;
  final VoidCallback onDate;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
        child: Row(
          children: [
            Icon(
              AppIcons.schedule_rounded,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${localizations.formatMediumDate(date)} · '
                    '${TimeOfDay.fromDateTime(date).format(context)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // Icons keep the row short on narrow screens.
            IconButton(
              key: dateKey,
              tooltip: l10n.eventChooseDate,
              onPressed: onDate,
              icon: const Icon(Icons.calendar_today_outlined),
            ),
            IconButton(
              key: timeKey,
              tooltip: l10n.eventChooseTime,
              onPressed: onTime,
              icon: const Icon(AppIcons.access_time_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureField extends StatelessWidget {
  const _FeatureField({
    required this.index,
    required this.row,
    required this.onRemove,
  });

  final int index;
  final _FeatureRow row;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    String? checkShort(String? value) =>
        (value?.length ?? 0) > 255 ? l10n.tooLong : null;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.eventFeatureLabel(index + 1),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    key: ValueKey('event-remove-feature-$index'),
                    tooltip: l10n.removeEventFeature,
                    onPressed: onRemove,
                    icon: const Icon(AppIcons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Column(
                children: [
                  AuthTextField(
                    key: ValueKey('event-feature-ar-$index'),
                    controller: row.nameAr,
                    label: l10n.nameArabicLabel,
                    validator: checkShort,
                  ),
                  const SizedBox(height: 8),
                  AuthTextField(
                    key: ValueKey('event-feature-en-$index'),
                    controller: row.nameEn,
                    label: l10n.nameEnglishLabel,
                    validator: checkShort,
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
