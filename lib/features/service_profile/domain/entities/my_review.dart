import 'package:equatable/equatable.dart';

/// The service a signed-in reader reviewed, as the my-reviews endpoint lists
/// it: enough to show the row and open the service again.
class ReviewedService extends Equatable {
  const ReviewedService({
    required this.id,
    required this.name,
    this.slug,
    this.imageUrl,
    this.regionName,
    this.categoryName,
  });

  final int id;
  final String name;

  /// URL identifier used to open the service profile.
  final String? slug;
  final String? imageUrl;
  final String? regionName;
  final String? categoryName;

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    imageUrl,
    regionName,
    categoryName,
  ];
}

/// One review the signed-in reader wrote, with the service it belongs to.
class MyReview extends Equatable {
  const MyReview({
    required this.id,
    required this.rating,
    required this.service,
    this.comment,
    this.createdAt,
  });

  final int id;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final ReviewedService service;

  MyReview copyWith({int? rating, String? comment}) => MyReview(
    id: id,
    rating: rating ?? this.rating,
    comment: comment ?? this.comment,
    createdAt: createdAt,
    service: service,
  );

  @override
  List<Object?> get props => [id, rating, comment, createdAt, service];
}

/// One page of the reader's reviews, newest first.
class MyReviewPage {
  const MyReviewPage({
    required this.reviews,
    required this.hasMore,
    this.nextPage,
    this.total = 0,
  });

  final List<MyReview> reviews;
  final bool hasMore;
  final int? nextPage;
  final int total;
}
