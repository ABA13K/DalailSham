import 'package:equatable/equatable.dart';

/// One day of the vendor's week, as `GET /vendor/working-hours` answers it.
class VendorWorkingDay extends Equatable {
  const VendorWorkingDay({
    required this.id,
    required this.dayEn,
    required this.dayLabel,
    this.openTime,
    this.closeTime,
    this.isClosed = false,
    this.formatted = '',
  });

  final int id;

  /// The word the update endpoints address the day by, e.g. `Saturday`.
  final String dayEn;

  /// The day's name in the language the page asked for.
  final String dayLabel;

  /// `HH:MM:SS`, or null on a closed day.
  final String? openTime;
  final String? closeTime;
  final bool isClosed;

  /// The line the server pre-formatted, e.g. `09:00:00 - 22:00:00`.
  final String formatted;

  /// `09:00:00` reads as `09:00` on the page.
  String? get openLabel => _hhmm(openTime);

  String? get closeLabel => _hhmm(closeTime);

  static String? _hhmm(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : value;
  }

  @override
  List<Object?> get props => [
    id,
    dayEn,
    dayLabel,
    openTime,
    closeTime,
    isClosed,
    formatted,
  ];
}

/// The whole week and whether the service stands open at this moment.
class VendorWorkingHours extends Equatable {
  const VendorWorkingHours({required this.isOpenNow, required this.days});

  const VendorWorkingHours.empty() : isOpenNow = false, days = const [];

  final bool isOpenNow;
  final List<VendorWorkingDay> days;

  @override
  List<Object?> get props => [isOpenNow, days];
}

/// One row of `PUT /vendor/working-hours`: the day and the hours it takes.
class VendorWorkingDayEdit extends Equatable {
  const VendorWorkingDayEdit({
    required this.dayEn,
    this.openTime,
    this.closeTime,
    this.isClosed = false,
  });

  final String dayEn;

  /// `HH:MM`; left out on a closed day.
  final String? openTime;
  final String? closeTime;
  final bool isClosed;

  @override
  List<Object?> get props => [dayEn, openTime, closeTime, isClosed];
}
