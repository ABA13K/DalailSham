import '../../../../core/error/result.dart';
import '../entities/vendor_event.dart';

/// The weekly events of the signed-in vendor's own service.
abstract interface class VendorEventRepository {
  /// `GET /vendor/damascus-week-events`
  Future<Result<VendorEventPage>> list({
    String? status,
    int page = 1,
    int perPage = 20,
    required String locale,
  });

  /// `GET /vendor/damascus-week-events/{id}`
  Future<Result<VendorEvent>> show({required int id, required String locale});

  /// `POST /vendor/damascus-week-events`
  Future<Result<VendorEvent?>> create({
    required VendorEventEdit edit,
    required String locale,
  });

  /// `PUT /vendor/damascus-week-events/{id}`
  Future<Result<VendorEvent?>> update({
    required int id,
    required VendorEventEdit edit,
    required String locale,
  });

  /// `DELETE /vendor/damascus-week-events/{id}`
  Future<Result<void>> delete({required int id, required String locale});

  /// `GET /vendor/damascus-week-events/{id}/bookings`
  Future<Result<VendorEventBookings>> bookings({
    required int id,
    int page = 1,
    int perPage = 20,
    required String locale,
  });
}
