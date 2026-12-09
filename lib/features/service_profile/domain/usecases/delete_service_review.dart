import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_profile/domain/repositories/service_profile_repository.dart';

class DeleteReviewParams {
  const DeleteReviewParams({required this.id});

  final int id;
}

/// Removes a review and answers with the message the backend sent back.
class DeleteServiceReview implements UseCase<String, DeleteReviewParams> {
  const DeleteServiceReview(this._repository);

  final ServiceProfileRepository _repository;

  @override
  Future<Result<String>> call(DeleteReviewParams params) =>
      _repository.deleteReview(id: params.id);
}
