import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/usecases/usecase.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/my_review.dart';
import 'package:dali_alsham/features/service_profile/domain/repositories/service_profile_repository.dart';

class MyReviewsParams {
  const MyReviewsParams({required this.locale, this.page = 1});

  final String locale;
  final int page;
}

class GetMyReviews implements UseCase<MyReviewPage, MyReviewsParams> {
  const GetMyReviews(this._repository);

  final ServiceProfileRepository _repository;

  @override
  Future<Result<MyReviewPage>> call(MyReviewsParams params) =>
      _repository.getMyReviews(locale: params.locale, page: params.page);
}
