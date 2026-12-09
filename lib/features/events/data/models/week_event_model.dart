import '../../domain/entities/week_event.dart';

/// JSON/DTO representation of [WeekEvent].
class WeekEventModel extends WeekEvent {
  const WeekEventModel({
    required super.id,
    required super.title,
    required super.startsAt,
    required super.endsAt,
    super.description,
    super.eventInfo,
    super.price,
    super.maxBookings,
    super.remainingBookingSlots,
    super.image,
    super.acceptsBookings,
    super.service,
    super.features,
  });

  factory WeekEventModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final title = _text(json['title']);
    final startsAt = _date(json['starts_at']);
    final endsAt = _date(json['ends_at']);
    if (id == null || title == null || startsAt == null || endsAt == null) {
      throw const FormatException('Invalid week event payload');
    }

    final service = json['service'];
    final serviceMap = service is Map ? service : const {};
    final serviceId = (serviceMap['id'] as num?)?.toInt();
    final serviceName = _text(serviceMap['name']);
    final features = json['features'];

    return WeekEventModel(
      id: id,
      title: title,
      description: _text(json['description']),
      eventInfo: _text(json['event_info']),
      startsAt: startsAt,
      endsAt: endsAt,
      price: (json['price'] as num?)?.toDouble(),
      maxBookings: (json['max_bookings'] as num?)?.toInt(),
      remainingBookingSlots: (json['remaining_booking_slots'] as num?)?.toInt(),
      image: _text(json['image']),
      acceptsBookings: json['accepts_bookings'] == true,
      service: serviceId == null || serviceName == null
          ? null
          : WeekEventService(
              id: serviceId,
              name: serviceName,
              slug: _text(serviceMap['slug']),
              mainImage: _text(serviceMap['main_image']),
              address: _text(serviceMap['address']),
              rating: (serviceMap['rating'] as num?)?.toDouble(),
            ),
      features: features is List
          ? [
              for (final row in features.whereType<Map>())
                if (_text(row['name']) != null) _text(row['name'])!,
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

/// JSON/DTO representation of [UserEventBooking].
class UserEventBookingModel extends UserEventBooking {
  const UserEventBookingModel({
    required super.id,
    required super.eventId,
    required super.eventTitle,
    required super.seats,
    required super.status,
    required super.createdAt,
    super.eventStartsAt,
    super.eventImage,
    super.serviceName,
    super.notes,
  });

  factory UserEventBookingModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final eventId = (json['damascus_week_event_id'] as num?)?.toInt();
    final createdAt = _date(json['created_at']);
    if (id == null || eventId == null || createdAt == null) {
      throw const FormatException('Invalid event booking payload');
    }

    final event = json['event'];
    final eventMap = event is Map ? event : const {};
    final service = eventMap['service'];
    final serviceMap = service is Map ? service : const {};

    return UserEventBookingModel(
      id: id,
      eventId: eventId,
      eventTitle: _text(eventMap['title']) ?? '',
      eventStartsAt: _date(eventMap['starts_at']),
      eventImage: _text(eventMap['image']),
      serviceName: _text(serviceMap['name']),
      seats: (json['seats_count'] as num?)?.toInt() ?? 1,
      notes: _text(json['notes']),
      status: _text(json['status']) ?? 'confirmed',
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
