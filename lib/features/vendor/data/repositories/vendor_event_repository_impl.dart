import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';
import '../datasources/vendor_event_remote_datasource.dart';

class VendorEventRepositoryImpl implements VendorEventRepository {
  VendorEventRepositoryImpl(this._remote);

  final VendorEventRemoteDataSource _remote;

  @override
  Future<Result<VendorEventPage>> list({
    String? status,
    int page = 1,
    int perPage = 20,
    required String locale,
  }) => _run(
    () => _remote.list(
      status: status,
      page: page,
      perPage: perPage,
      locale: locale,
    ),
  );

  @override
  Future<Result<VendorEvent>> show({required int id, required String locale}) =>
      _run(() => _remote.show(id: id, locale: locale));

  @override
  Future<Result<VendorEvent?>> create({
    required VendorEventEdit edit,
    required String locale,
  }) => _run(() => _remote.create(edit: edit, locale: locale));

  @override
  Future<Result<VendorEvent?>> update({
    required int id,
    required VendorEventEdit edit,
    required String locale,
  }) => _run(() => _remote.update(id: id, edit: edit, locale: locale));

  @override
  Future<Result<void>> delete({required int id, required String locale}) =>
      _run(() => _remote.delete(id: id, locale: locale));

  @override
  Future<Result<VendorEventBookings>> bookings({
    required int id,
    int page = 1,
    int perPage = 20,
    required String locale,
  }) => _run(
    () =>
        _remote.bookings(id: id, page: page, perPage: perPage, locale: locale),
  );

  Future<Result<T>> _run<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
