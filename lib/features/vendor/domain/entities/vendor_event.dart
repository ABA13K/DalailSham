import 'package:equatable/equatable.dart';

/// One extra a vendor offers with an event, e.g. free parking.
class VendorEventFeature extends Equatable {
  const VendorEventFeature({
    required this.nameAr,
    this.nameEn,
    this.id,
    this.name,
  });

  final String nameAr;
  final String? nameEn;

  /// The row's id and localized name, when the list endpoints send them.
  final int? id;
  final String? name;

  String get label => name ?? nameAr;

  @override
  List<Object?> get props => [nameAr, nameEn, id, name];
}

/// The fields `POST /vendor/damascus-week-events` takes.
class VendorEventEdit extends Equatable {
  const VendorEventEdit({
    required this.titleAr,
    required this.startsAt,
    required this.endsAt,
    this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    this.eventInfoAr,
    this.eventInfoEn,
    this.price,
    this.image,
    this.maxBookings,
    this.isActive = true,
    this.features = const [],
  });

  final String titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? eventInfoAr;
  final String? eventInfoEn;
  final double? price;
  final String? image;
  final int? maxBookings;
  final bool isActive;
  final List<VendorEventFeature> features;

  @override
  List<Object?> get props => [
    titleAr,
    titleEn,
    descriptionAr,
    descriptionEn,
    startsAt,
    endsAt,
    eventInfoAr,
    eventInfoEn,
    price,
    image,
    maxBookings,
    isActive,
    features,
  ];
}

/// An event as the endpoint stores it. The list endpoints send one localized
/// [title]/[description]/[eventInfo]; the source languages are kept when a
/// reply carries them (`title_ar`/`title_en` on a create).
class VendorEvent extends Equatable {
  const VendorEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.titleAr,
    this.titleEn,
    this.description,
    this.descriptionAr,
    this.descriptionEn,
    this.eventInfo,
    this.eventInfoAr,
    this.eventInfoEn,
    this.price,
    this.image,
    this.maxBookings,
    this.bookingsCount,
    this.remainingBookingSlots,
    this.isActive = true,
    this.status = 'pending',
    this.acceptsBookings = false,
    this.features = const [],
  });

  final int id;
  final String title;
  final String? titleAr;
  final String? titleEn;
  final String? description;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? eventInfo;
  final String? eventInfoAr;
  final String? eventInfoEn;
  final DateTime startsAt;
  final DateTime endsAt;
  final double? price;
  final String? image;
  final int? maxBookings;
  final int? bookingsCount;
  final int? remainingBookingSlots;
  final bool isActive;
  final String status;
  final bool acceptsBookings;
  final List<VendorEventFeature> features;

  bool get isApproved => status == 'approved';

  /// The Arabic side of the edit form, falling back to the localized title.
  String get editTitleAr => titleAr ?? title;

  String get editTitleEn => titleEn ?? title;

  String get editDescriptionAr => descriptionAr ?? description ?? '';

  String get editDescriptionEn => descriptionEn ?? description ?? '';

  String get editInfoAr => eventInfoAr ?? eventInfo ?? '';

  String get editInfoEn => eventInfoEn ?? eventInfo ?? '';

  @override
  List<Object?> get props => [
    id,
    title,
    titleAr,
    titleEn,
    description,
    descriptionAr,
    descriptionEn,
    eventInfo,
    eventInfoAr,
    eventInfoEn,
    startsAt,
    endsAt,
    price,
    image,
    maxBookings,
    bookingsCount,
    remainingBookingSlots,
    isActive,
    status,
    acceptsBookings,
    features,
  ];
}

/// One page of the vendor's own events.
class VendorEventPage extends Equatable {
  const VendorEventPage({
    required this.events,
    required this.hasMore,
    required this.total,
    this.currentPage = 1,
  });

  final List<VendorEvent> events;
  final bool hasMore;
  final int total;
  final int currentPage;

  @override
  List<Object?> get props => [events, hasMore, total, currentPage];
}

/// One person booked into an event.
class VendorEventBooking extends Equatable {
  const VendorEventBooking({
    required this.id,
    required this.eventId,
    required this.guestName,
    required this.seats,
    required this.status,
    required this.createdAt,
    this.guestEmail,
    this.guestMobile,
    this.notes,
  });

  final int id;
  final int eventId;
  final String guestName;
  final String? guestEmail;
  final String? guestMobile;
  final int seats;
  final String? notes;
  final String status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    eventId,
    guestName,
    guestEmail,
    guestMobile,
    seats,
    notes,
    status,
    createdAt,
  ];
}

/// The bookings of one event, with the event's own name.
class VendorEventBookings extends Equatable {
  const VendorEventBookings({
    required this.eventId,
    required this.eventTitle,
    required this.bookings,
    required this.hasMore,
    required this.total,
  });

  final int eventId;
  final String eventTitle;
  final List<VendorEventBooking> bookings;
  final bool hasMore;
  final int total;

  @override
  List<Object?> get props => [eventId, eventTitle, bookings, hasMore, total];
}
