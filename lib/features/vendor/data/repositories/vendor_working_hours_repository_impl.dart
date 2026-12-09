import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/vendor_working_hours.dart';
import '../../domain/repositories/vendor_working_hours_repository.dart';
import '../datasources/vendor_working_hours_remote_datasource.dart';

/// Talks to the vendor working-hours endpoints for the signed-in service.
class VendorWorkingHoursRepositoryImpl implements VendorWorkingHoursRepository {
  VendorWorkingHoursRepositoryImpl(this._remote);

  final VendorWorkingHoursRemoteDataSource _remote;

  @override
  Future<Result<VendorWorkingHours>> load({required String locale}) =>
      _run(() => _remote.load(locale));

  @override
  Future<Result<VendorWorkingHours>> saveDays({
    required List<VendorWorkingDayEdit> days,
    required String locale,
  }) => _run(() => _remote.saveDays(days: days, locale: locale));

  @override
  Future<Result<VendorWorkingHours>> applyAll({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  }) => _run(
    () => _remote.applyAll(
      openTime: openTime,
      closeTime: closeTime,
      isClosed: isClosed,
      locale: locale,
    ),
  );

  @override
  Future<Result<VendorWorkingDay>> updateDay({
    required int id,
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  }) => _run(
    () => _remote.updateDay(
      id: id,
      openTime: openTime,
      closeTime: closeTime,
      isClosed: isClosed,
      locale: locale,
    ),
  );

  Future<Result<T>> _run<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
