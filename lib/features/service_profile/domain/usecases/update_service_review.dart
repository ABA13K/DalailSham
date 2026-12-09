import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/repositories/service_profile_repository.dart';

class UpdateReviewParams {
  const UpdateReviewParams({
    required this.id,
    required this.locale,
    required this.rating,
    this.comment,
  });

  final int id;
  final String locale;
  final int rating;
  final String? comment;
}

class UpdateServiceReview
    implements UseCase<ServiceReview, UpdateReviewParams> {
  const UpdateServiceReview(this._repository);

  final ServiceProfileRepository _repository;

  @override
  Future<Result<ServiceReview>> call(UpdateReviewParams params) =>
      _repository.updateReview(
        id: params.id,
        locale: params.locale,
        rating: params.rating,
        comment: params.comment,
      );
}
