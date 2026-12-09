import 'package:equatable/equatable.dart';

/// A service the assistant recommended inside a message.
class EmbeddedService extends Equatable {
  const EmbeddedService({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    this.addressAr,
    this.rating = 0,
    this.reviews = 0,
    this.region,
    this.category,
    this.mainImage,
    this.lat,
    this.lng,
  });

  final int id;
  final String slug;
  final String nameAr;
  final String nameEn;
  final String? addressAr;
  final double rating;
  final int reviews;
  final String? region;
  final String? category;
  final String? mainImage;
  final double? lat;
  final double? lng;

  /// Best display name for the given locale code.
  String nameIn(String languageCode) {
    if (languageCode == 'ar' && nameAr.trim().isNotEmpty) return nameAr;
    return nameEn.trim().isEmpty ? nameAr : nameEn;
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    nameAr,
    nameEn,
    addressAr,
    rating,
    reviews,
    region,
    category,
    mainImage,
    lat,
    lng,
  ];
}
