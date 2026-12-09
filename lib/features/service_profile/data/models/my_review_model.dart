import 'package:dali_alsham/core/network/remote_image.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/my_review.dart';

/// JSON/DTO representation of [MyReview].
class MyReviewModel extends MyReview {
  const MyReviewModel({
    required super.id,
    required super.rating,
    required super.service,
    super.comment,
    super.createdAt,
  });

  factory MyReviewModel.fromJson(Map<String, dynamic> json) {
    final service = json['service'];
    return MyReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      rating: ((json['rating'] as num?)?.toInt() ?? 0).clamp(0, 5),
      comment: _text(json['comment']),
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      service: ServiceReviewServiceModel.fromJson(
        service is Map<String, dynamic> ? service : const {},
      ),
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// The service block nested inside a my-review row.
class ServiceReviewServiceModel extends ReviewedService {
  const ServiceReviewServiceModel({
    required super.id,
    required super.name,
    super.slug,
    super.imageUrl,
    super.regionName,
    super.categoryName,
  });

  factory ServiceReviewServiceModel.fromJson(Map<String, dynamic> json) {
    final region = json['region'];
    final category = json['category'];
    return ServiceReviewServiceModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: _text(json['name']) ?? '',
      slug: _text(json['slug']),
      imageUrl: normalizeRemoteImageUrl(json['main_image']),
      regionName: region is Map<String, dynamic> ? _text(region['name']) : null,
      categoryName: category is Map<String, dynamic>
          ? _text(category['name'])
          : null,
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
