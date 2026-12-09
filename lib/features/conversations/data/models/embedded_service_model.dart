import 'package:dali_alsham/core/network/remote_image.dart';
import 'package:dali_alsham/features/conversations/domain/entities/embedded_service.dart';

/// JSON/DTO representation of [EmbeddedService].
class EmbeddedServiceModel extends EmbeddedService {
  const EmbeddedServiceModel({
    required super.id,
    required super.slug,
    required super.nameAr,
    required super.nameEn,
    super.addressAr,
    super.rating,
    super.reviews,
    super.region,
    super.category,
    super.mainImage,
    super.lat,
    super.lng,
  });

  factory EmbeddedServiceModel.fromJson(Map<String, dynamic> json) {
    return EmbeddedServiceModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      addressAr: _text(json['address_ar']),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      region: _text(json['region']),
      category: _text(json['category']),
      mainImage: normalizeRemoteImageUrl(json['main_image']),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
