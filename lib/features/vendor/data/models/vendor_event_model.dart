import '../../domain/entities/vendor_event.dart';

/// JSON/DTO representation of [VendorEvent].
class VendorEventModel extends VendorEvent {
  const VendorEventModel({
    required super.id,
    required super.title,
    required super.startsAt,
    required super.endsAt,
    super.titleAr,
    super.titleEn,
    super.description,
    super.descriptionAr,
    super.descriptionEn,
    super.eventInfo,
    super.eventInfoAr,
    super.eventInfoEn,
    super.price,
    super.image,
    super.maxBookings,
    super.bookingsCount,
    super.remainingBookingSlots,
    super.isActive,
    super.status,
    super.acceptsBookings,
    super.features,
  });

  factory VendorEventModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final title = _text(json['title']) ?? _text(json['title_ar']);
    final startsAt = _date(json['starts_at']);
    final endsAt = _date(json['ends_at']);
    if (id == null || title == null || startsAt == null || endsAt == null) {
      throw const FormatException('Invalid event payload');
    }

    final features = json['features'];
    return VendorEventModel(
      id: id,
      title: title,
      titleAr: _text(json['title_ar']),
      titleEn: _text(json['title_en']),
      description: _text(json['description']),
      descriptionAr: _text(json['description_ar']),
      descriptionEn: _text(json['description_en']),
      eventInfo: _text(json['event_info']),
      eventInfoAr: _text(json['event_info_ar']),
      eventInfoEn: _text(json['event_info_en']),
      startsAt: startsAt,
      endsAt: endsAt,
      price: (json['price'] as num?)?.toDouble(),
      image: _text(json['image']),
      maxBookings: (json['max_bookings'] as num?)?.toInt(),
      bookingsCount: (json['bookings_count'] as num?)?.toInt(),
      remainingBookingSlots: (json['remaining_booking_slots'] as num?)?.toInt(),
      isActive: json['is_active'] != false,
      status: _text(json['status']) ?? 'pending',
      acceptsBookings: json['accepts_bookings'] == true,
      features: features is List
          ? [
              for (final row in features.whereType<Map>())
                if ((_text(row['name']) ?? _text(row['name_ar'])) != null)
                  VendorEventFeature(
                    nameAr: _text(row['name_ar']) ?? _text(row['name'])!,
                    nameEn: _text(row['name_en']),
                    id: (row['id'] as num?)?.toInt(),
                    name: _text(row['name']),
                  ),
            ]
          : const [],
    );
  }

  static String? _text(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value.trim()) : null;
}

/// JSON/DTO representation of [VendorEventBooking].
class VendorEventBookingModel extends VendorEventBooking {
  const VendorEventBookingModel({
    required super.id,
    required super.eventId,
    required super.guestName,
    required super.seats,
    required super.status,
    required super.createdAt,
    super.guestEmail,
    super.guestMobile,
    super.notes,
  });

  factory VendorEventBookingModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final eventId = (json['damascus_week_event_id'] as num?)?.toInt();
    final createdAt = _date(json['created_at']);
    if (id == null || eventId == null || createdAt == null) {
      throw const FormatException('Invalid booking payload');
    }

    final user = json['user'];
    final userMap = user is Map ? user : const {};
    return VendorEventBookingModel(
      id: id,
      eventId: eventId,
      guestName:
          _text(json['guest_full_name']) ?? _text(userMap['full_name']) ?? '',
      guestEmail: _text(json['guest_email']) ?? _text(userMap['email']),
      guestMobile: _text(json['guest_mobile']) ?? _text(userMap['mobile']),
      seats: (json['seats_count'] as num?)?.toInt() ?? 1,
      notes: _text(json['notes']),
      status: _text(json['status']) ?? 'pending',
      createdAt: createdAt,
    );
  }

  static String? _text(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value.trim()) : null;
}
