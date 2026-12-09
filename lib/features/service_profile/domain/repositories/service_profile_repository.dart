import 'package:dali_alsham/core/error/result.dart';

import '../entities/my_review.dart';
import '../entities/service_detail.dart';
import '../entities/service_product.dart';
import '../entities/service_review.dart';

abstract interface class ServiceProfileRepository {
  /// The service's own record. [authenticated] selects the bearer-token
  /// variant; a known location adds the distance the backend measures.
  Future<Result<ServiceDetail>> getDetail({
    required String slug,
    required String locale,
    bool authenticated,
    double? userLat,
    double? userLng,
  });

  /// The service's sub pictures, empty when it published none.
  Future<Result<List<String>>> getImages({required String slug});

  /// One page of the menu, whole or narrowed to [categorySlug].
  Future<Result<ServiceProductPage>> getProducts({
    required String slug,
    required String locale,
    required int page,
    String? categorySlug,
  });

  /// The menu categories the service actually has products under.
  Future<Result<List<ServiceProductCategory>>> getProductCategories({
    required String slug,
    required String locale,
  });

  /// One page of opinions. [authenticated] selects the variant that can mark
  /// the reader's own review.
  Future<Result<ServiceReviewPage>> getReviews({
    required String slug,
    required String locale,
    required int page,
    required ServiceReviewSort sort,
    bool authenticated,
  });

  /// One page of the reviews the signed-in reader wrote, newest first.
  Future<Result<MyReviewPage>> getMyReviews({
    required String locale,
    required int page,
  });

  /// Rates a service once; a second attempt fails with the backend's refusal.
  Future<Result<ServiceReview>> createReview({
    required String slug,
    required String locale,
    required int rating,
    String? comment,
  });

  /// Rewrites the reader's own review.
  Future<Result<ServiceReview>> updateReview({
    required int id,
    required String locale,
    required int rating,
    String? comment,
  });

  /// Removes the reader's own review and answers with the backend's message.
  Future<Result<String>> deleteReview({required int id});
}
