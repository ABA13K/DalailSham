import 'package:dali_alsham/features/service_profile/data/models/my_review_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a row keeps its rating, comment, date and service', () {
    final review = MyReviewModel.fromJson({
      'id': 35,
      'rating': 5,
      'comment': '  Amazing restaurant!  ',
      'created_at': '2026-11-06T20:17:58+03:00',
      'service': {
        'id': 1,
        'slug': 'amran',
        'name': 'الاسد',
        'main_image': 'http://127.0.0.1:8000/storage/amran.jpg',
        'region': {'name': 'المزة'},
        'category': {'name': 'مطاعم'},
      },
    });

    expect(review.id, 35);
    expect(review.rating, 5);
    expect(review.comment, 'Amazing restaurant!');
    expect(review.createdAt, DateTime.parse('2026-11-06T20:17:58+03:00'));
    expect(review.service.slug, 'amran');
    expect(review.service.name, 'الاسد');
    expect(review.service.regionName, 'المزة');
    expect(review.service.categoryName, 'مطاعم');
    expect(
      review.service.imageUrl,
      'https://dalildimashq.com/storage/amran.jpg',
    );
  });

  test('an absent service block still leaves a readable row', () {
    final review = MyReviewModel.fromJson({'id': 7, 'rating': 9, 'comment': ' '});

    expect(review.id, 7);
    expect(review.rating, 5);
    expect(review.comment, isNull);
    expect(review.createdAt, isNull);
    expect(review.service.id, 0);
    expect(review.service.name, '');
    expect(review.service.slug, isNull);
    expect(review.service.imageUrl, isNull);
  });

  test('a row without a rating reads as zero', () {
    final review = MyReviewModel.fromJson({
      'service': {'id': 1, 'name': 'الاسد'},
    });

    expect(review.id, 0);
    expect(review.rating, 0);
  });
}