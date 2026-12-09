import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/services/domain/entities/service_page.dart';
import 'package:dali_alsham/features/services/domain/repositories/service_repository.dart';

class NearbyServicesParams {
  const NearbyServicesParams({
    required this.slug,
    required this.locale,
    this.page = 1,
    this.authenticated = false,
    this.userLat,
    this.userLng,
  });

  /// The service whose surroundings are listed.
  final String slug;
  final String locale;
  final int page;

  /// Whether a bearer token is stored, which selects the signed-in variant that
  /// can also mark the services the reader already favorited.
  final bool authenticated;
  final double? userLat;
  final double? userLng;
}

/// The places around one service, nearest first when a location is known.
class GetNearbyServices implements UseCase<ServicePage, NearbyServicesParams> {
  const GetNearbyServices(this._repository);

  final ServiceRepository _repository;

  @override
  Future<Result<ServicePage>> call(NearbyServicesParams params) =>
      _repository.getNearbyServices(
        slug: params.slug,
        locale: params.locale,
        page: params.page,
        authenticated: params.authenticated,
        userLat: params.userLat,
        userLng: params.userLng,
      );
}
