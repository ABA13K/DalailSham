import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dali_alsham/features/service_profile/domain/repositories/service_profile_repository.dart';

class CreateReviewParams {
  const CreateReviewParams({
    required this.slug,
    required this.locale,
    required this.rating,
    this.comment,
  });

  final String slug;
  final String locale;
  final int rating;
  final String? comment;
}

class CreateServiceReview
    implements UseCase<ServiceReview, CreateReviewParams> {
  const CreateServiceReview(this._repository);

  final ServiceProfileRepository _repository;

  @override
  Future<Result<ServiceReview>> call(CreateReviewParams params) =>
      _repository.createReview(
        slug: params.slug,
        locale: params.locale,
        rating: params.rating,
        comment: params.comment,
      );
}
