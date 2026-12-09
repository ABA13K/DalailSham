import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/repositories/notifications_repository.dart';

class RegisterDeviceParams {
  const RegisterDeviceParams({
    required this.token,
    required this.platform,
    required this.deviceId,
    required this.deviceName,
  });

  final String token;
  final String platform;
  final String deviceId;
  final String deviceName;
}

class RegisterPushDevice
    implements UseCase<RegisteredDevice, RegisterDeviceParams> {
  const RegisterPushDevice(this._repository);

  final NotificationsRepository _repository;

  @override
  Future<Result<RegisteredDevice>> call(RegisterDeviceParams params) =>
      _repository.registerDevice(
        token: params.token,
        platform: params.platform,
        deviceId: params.deviceId,
        deviceName: params.deviceName,
      );
}