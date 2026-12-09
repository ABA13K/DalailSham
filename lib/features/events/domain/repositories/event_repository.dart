import '../../../../core/error/result.dart';
import '../entities/week_event.dart';

/// The public events of the current week and the reader's bookings.
abstract interface class EventRepository {
  /// `GET /damascus-week-events?week=current` — no token needed.
  Future<Result<WeekEventPage>> list({
    int page = 1,
    int perPage = 20,
    required String locale,
  });

  /// `POST /user/damascus-week-events/{id}/book`
  Future<Result<UserEventBooking>> book({
    required int eventId,
    required int seats,
    String? notes,
    required String locale,
  });

  /// `GET /user/damascus-week-event-bookings`
  Future<Result<UserEventBookingPage>> myBookings({
    int page = 1,
    int perPage = 20,
    required String locale,
  });
}
