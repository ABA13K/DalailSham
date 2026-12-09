import '../../domain/entities/vendor_working_hours.dart';

/// JSON/DTO representation of [VendorWorkingHours].
class VendorWorkingHoursModel extends VendorWorkingHours {
  const VendorWorkingHoursModel({
    required super.isOpenNow,
    required super.days,
  });

  factory VendorWorkingHoursModel.fromJson(Map<String, dynamic> json) {
    final rows = json['working_hours'];
    if (rows is! List) {
      throw const FormatException('Invalid working hours payload');
    }

    return VendorWorkingHoursModel(
      isOpenNow: json['is_open_now'] == true,
      days: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          VendorWorkingDayModel.fromJson(row),
      ],
    );
  }
}

/// JSON/DTO representation of [VendorWorkingDay].
class VendorWorkingDayModel extends VendorWorkingDay {
  const VendorWorkingDayModel({
    required super.id,
    required super.dayEn,
    required super.dayLabel,
    super.openTime,
    super.closeTime,
    super.isClosed,
    super.formatted,
  });

  factory VendorWorkingDayModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final dayEn = (json['day_en'] as String?)?.trim();
    if (id == null || dayEn == null || dayEn.isEmpty) {
      throw const FormatException('Invalid working day payload');
    }

    final dayLabel = (json['day_label'] as String?)?.trim();
    final open = (json['open_time'] as String?)?.trim();
    final close = (json['close_time'] as String?)?.trim();

    return VendorWorkingDayModel(
      id: id,
      dayEn: dayEn,
      dayLabel: dayLabel == null || dayLabel.isEmpty ? dayEn : dayLabel,
      openTime: open == null || open.isEmpty ? null : open,
      closeTime: close == null || close.isEmpty ? null : close,
      isClosed: json['is_closed'] == true,
      formatted: (json['formatted'] as String?)?.trim() ?? '',
    );
  }
}
