import '../../../../core/error/result.dart';
import '../entities/vendor_working_hours.dart';

/// The opening hours of the signed-in vendor's own service.
///
/// Every call needs the bearer token and only answers for an account whose
/// `type` is `vendor`; for anyone else the endpoints reply with an error.
abstract interface class VendorWorkingHoursRepository {
  /// `GET /vendor/working-hours`
  Future<Result<VendorWorkingHours>> load({required String locale});

  /// `PUT /vendor/working-hours` — rewrites the days it lists.
  Future<Result<VendorWorkingHours>> saveDays({
    required List<VendorWorkingDayEdit> days,
    required String locale,
  });

  /// `POST /vendor/working-hours/apply-all` — one pair of hours for the week.
  Future<Result<VendorWorkingHours>> applyAll({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  });

  /// `PUT /vendor/working-hours/{id}` — one day alone.
  Future<Result<VendorWorkingDay>> updateDay({
    required int id,
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  });
}
