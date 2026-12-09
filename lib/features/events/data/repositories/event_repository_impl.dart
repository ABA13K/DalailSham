import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/event_remote_datasource.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._remote);

  final EventRemoteDataSource _remote;

  @override
  Future<Result<WeekEventPage>> list({
    int page = 1,
    int perPage = 20,
    required String locale,
  }) => _run(() => _remote.list(page: page, perPage: perPage, locale: locale));

  @override
  Future<Result<UserEventBooking>> book({
    required int eventId,
    required int seats,
    String? notes,
    required String locale,
  }) => _run(
    () => _remote.book(
      eventId: eventId,
      seats: seats,
      notes: notes,
      locale: locale,
    ),
  );

  @override
  Future<Result<UserEventBookingPage>> myBookings({
    int page = 1,
    int perPage = 20,
    required String locale,
  }) => _run(
    () => _remote.myBookings(page: page, perPage: perPage, locale: locale),
  );

  Future<Result<T>> _run<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
