import 'package:equatable/equatable.dart';

/// The service holding a public event.
class WeekEventService extends Equatable {
  const WeekEventService({
    required this.id,
    required this.name,
    this.slug,
    this.mainImage,
    this.address,
    this.rating,
  });

  final int id;
  final String name;
  final String? slug;
  final String? mainImage;
  final String? address;
  final double? rating;

  @override
  List<Object?> get props => [id, name, slug, mainImage, address, rating];
}

/// One event in the public Damascus week listing.
class WeekEvent extends Equatable {
  const WeekEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.description,
    this.eventInfo,
    this.price,
    this.maxBookings,
    this.remainingBookingSlots,
    this.image,
    this.acceptsBookings = false,
    this.service,
    this.features = const [],
  });

  final int id;
  final String title;
  final String? description;
  final String? eventInfo;
  final DateTime startsAt;
  final DateTime endsAt;
  final double? price;
  final int? maxBookings;
  final int? remainingBookingSlots;
  final String? image;
  final bool acceptsBookings;
  final WeekEventService? service;
  final List<String> features;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    eventInfo,
    startsAt,
    endsAt,
    price,
    maxBookings,
    remainingBookingSlots,
    image,
    acceptsBookings,
    service,
    features,
  ];
}

/// One page of public events.
class WeekEventPage extends Equatable {
  const WeekEventPage({
    required this.events,
    required this.hasMore,
    required this.total,
    this.currentPage = 1,
  });

  final List<WeekEvent> events;
  final bool hasMore;
  final int total;
  final int currentPage;

  @override
  List<Object?> get props => [events, hasMore, total, currentPage];
}

/// A booking the signed-in reader made for an event.
class UserEventBooking extends Equatable {
  const UserEventBooking({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.seats,
    required this.status,
    required this.createdAt,
    this.eventStartsAt,
    this.eventImage,
    this.serviceName,
    this.notes,
  });

  final int id;
  final int eventId;
  final String eventTitle;
  final DateTime? eventStartsAt;
  final String? eventImage;
  final String? serviceName;
  final int seats;
  final String? notes;
  final String status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    eventId,
    eventTitle,
    eventStartsAt,
    eventImage,
    serviceName,
    seats,
    notes,
    status,
    createdAt,
  ];
}

/// One page of the reader's event bookings.
class UserEventBookingPage extends Equatable {
  const UserEventBookingPage({
    required this.bookings,
    required this.hasMore,
    required this.total,
  });

  final List<UserEventBooking> bookings;
  final bool hasMore;
  final int total;

  @override
  List<Object?> get props => [bookings, hasMore, total];
}
