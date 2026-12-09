import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class UnregisterDeviceParams {
  const UnregisterDeviceParams({
    required this.token,
    required this.locale,
    this.authenticated = false,
  });

  final String token;
  final String locale;

  /// Whether a bearer token is stored; the signed-in call also detaches the
  /// device from that account.
  final bool authenticated;
}

class UnregisterPushDevice implements UseCase<String, UnregisterDeviceParams> {
  const UnregisterPushDevice(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<Result<String>> call(UnregisterDeviceParams params) =>
      _repository.unregisterDevice(
        token: params.token,
        locale: params.locale,
        authenticated: params.authenticated,
      );
}
