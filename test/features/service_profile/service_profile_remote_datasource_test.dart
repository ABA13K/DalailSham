import 'dart:convert';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/service_profile/data/datasources/service_profile_remote_datasource.dart';
import 'package:dali_alsham/features/service_profile/domain/entities/service_review.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.payload, {this.status = 200});

  final Map<String, dynamic> payload;
  final int status;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _reviewsBody() => {
  'locale': 'ar',
  'service': {'slug': 'amran', 'name': 'الاسد', 'reviews_count': 1},
  'summary': {
    'average_rating': 4.4,
    'total_reviews': 1,
    'rating_breakdown': {'5': 1, '4': 0, '3': 0, '2': 0, '1': 0},
  },
  'sort': 'highest',
  'count': 1,
  'pagination': {
    'current_page': 1,
    'per_page': 20,
    'total': 1,
    'last_page': 1,
    'has_more': false,
    'next_page': null,
  },
  'data': [
    {
      'id': 35,
      'rating': 5,
      'comment': 'Amazing restaurant!',
      'is_mine': true,
      'user': {'id': 9, 'name': 'Ali', 'avatar': null},
      'created_at': '2026-11-06T20:17:58+03:00',
    },
  ],
};

Map<String, dynamic> _detailBody() => {
  'locale': 'ar',
  'is_authenticated': true,
  'is_favorited': false,
  'data': {
    'id': 1,
    'name': 'الاسد',
    'slug': 'amran',
    'rating': 0,
    'reviews_count': 0,
    'counts': {'images_count': 0, 'products_count': 0, 'reviews_count': 0},
  },
};

Map<String, dynamic> _productsBody() => {
  'locale': 'ar',
  'sort': 'default',
  'count': 0,
  'pagination': {
    'current_page': 1,
    'per_page': 10,
    'total': 0,
    'last_page': 1,
    'has_more': false,
    'next_page': null,
  },
  'data': [],
};

void main() {
  test('the public reviews path sits under the service', () async {
    final adapter = _CapturingAdapter(_reviewsBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchReviews(
      slug: 'amran',
      locale: 'ar',
      page: 1,
      sort: ServiceReviewSort.highest,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/services/amran/reviews',
    );
    expect(adapter.captured?.queryParameters, {
      'locale': 'ar',
      'page': 1,
      'sort': 'highest',
    });
    expect(page.reviews.single.comment, 'Amazing restaurant!');
    expect(page.reviews.single.isMine, isTrue);
    expect(page.summary.averageRating, 4.4);
    expect(page.summary.countFor(5), 1);
    expect(page.sort, ServiceReviewSort.highest);
  });

  // The signed-in reading lives under `/user/services`, like the signed-in
  // details. `/userservices` answers 404 and used to hide every comment.
  test('the signed-in reviews path is under /user/services', () async {
    final adapter = _CapturingAdapter(_reviewsBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await dataSource.fetchReviews(
      slug: 'amran',
      locale: 'ar',
      page: 1,
      sort: ServiceReviewSort.latest,
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/services/amran/reviews',
    );
  });

  test('the signed-in details path is under /user/services', () async {
    final adapter = _CapturingAdapter(_detailBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await dataSource.fetchDetail(
      slug: 'amran',
      locale: 'ar',
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/services/amran',
    );
  });

  test('distance is only sent when both coordinates exist', () async {
    final adapter = _CapturingAdapter(_detailBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await dataSource.fetchDetail(
      slug: 'amran',
      locale: 'ar',
      userLat: 33.5298611,
      userLng: 36.23375,
    );

    expect(adapter.captured?.queryParameters, {
      'locale': 'ar',
      'user_lat': 33.5298611,
      'user_lng': 36.23375,
      'sort': 'distance',
    });
  });

  test('one category narrows the products path', () async {
    final adapter = _CapturingAdapter(_productsBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await dataSource.fetchProducts(
      slug: 'amran',
      locale: 'ar',
      page: 2,
      categorySlug: 'hot-drinks-tAxW',
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/services/amran/categories/hot-drinks-tAxW/products',
    );
    expect(adapter.captured?.queryParameters, {'locale': 'ar', 'page': 2});
  });

  test('my-reviews reads the reader\'s own page with its service', () async {
    final adapter = _CapturingAdapter(_myReviewsBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchMyReviews(locale: 'ar', page: 2);

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/my-reviews',
    );
    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.queryParameters, {'locale': 'ar', 'page': 2});
    expect(page.total, 3);
    expect(page.hasMore, isTrue);
    expect(page.nextPage, 3);
    final review = page.reviews.single;
    expect(review.id, 35);
    expect(review.rating, 5);
    expect(review.comment, 'Amazing restaurant!');
    expect(review.service.slug, 'amran');
    expect(review.service.name, 'الاسد');
    expect(review.service.regionName, 'المزة');
    expect(review.service.categoryName, 'مطاعم');
  });

  test('an empty my-reviews page says there is nothing more', () async {
    final adapter = _CapturingAdapter({
      'success': true,
      'count': 0,
      'pagination': {'total': 0, 'has_more': false, 'next_page': null},
      'data': <dynamic>[],
    });
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchMyReviews(locale: 'en', page: 1);

    expect(page.reviews, isEmpty);
    expect(page.hasMore, isFalse);
    expect(page.nextPage, isNull);
  });

  test('a new review posts the rating and comment under the service', () async {
    final adapter = _CapturingAdapter(_writtenReviewBody(), status: 201);
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final review = await dataSource.createReview(
      slug: 'amran',
      locale: 'ar',
      rating: 5,
      comment: '  رائع جدا  ',
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/services/amran/reviews',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {'rating': 5, 'comment': 'رائع جدا'});
    expect(review.id, 35);
    expect(review.rating, 5);
    expect(review.comment, 'Amazing restaurant!');
  });

  test('an empty comment is left out of the body', () async {
    final adapter = _CapturingAdapter(_writtenReviewBody(), status: 201);
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await dataSource.createReview(
      slug: 'amran',
      locale: 'ar',
      rating: 4,
      comment: '   ',
    );

    expect(adapter.captured?.data, {'rating': 4});
  });

  // The backend refuses a second review of the same service in its own words;
  // those words are what the reader must see, not "HTTP 409".
  test('a refused review keeps the backend message', () async {
    final adapter = _CapturingAdapter({
      'success': false,
      'message': 'لقد قمت بتقييم هذه الخدمة مسبقًا.',
    }, status: 409);
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await expectLater(
      dataSource.createReview(slug: 'amran', locale: 'ar', rating: 5),
      throwsA(
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          'لقد قمت بتقييم هذه الخدمة مسبقًا.',
        ),
      ),
    );
  });

  test('an error without a message falls back to the status', () async {
    final adapter = _CapturingAdapter({'success': false}, status: 500);
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await expectLater(
      dataSource.deleteReview(id: 35),
      throwsA(
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          'HTTP 500',
        ),
      ),
    );
  });

  test('editing a review puts to its own id', () async {
    final adapter = _CapturingAdapter(_writtenReviewBody());
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final review = await dataSource.updateReview(
      id: 35,
      locale: 'ar',
      rating: 3,
      comment: 'مقبول',
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/reviews/35',
    );
    expect(adapter.captured?.method, 'PUT');
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {'rating': 3, 'comment': 'مقبول'});
    expect(review.id, 35);
  });

  test('deleting a review answers with the backend message', () async {
    final adapter = _CapturingAdapter({
      'success': true,
      'message': 'تم حذف التقييم بنجاح.',
    });
    final dataSource = DalilServiceProfileRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await dataSource.deleteReview(id: 35);

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/reviews/35',
    );
    expect(adapter.captured?.method, 'DELETE');
    expect(message, 'تم حذف التقييم بنجاح.');
  });
}

Map<String, dynamic> _myReviewsBody() => {
  'success': true,
  'locale': 'ar',
  'count': 1,
  'pagination': {
    'current_page': 2,
    'per_page': 1,
    'total': 3,
    'last_page': 3,
    'has_more': true,
    'next_page': 3,
    'prev_page': 1,
  },
  'data': [
    {
      'id': 35,
      'rating': 5,
      'comment': 'Amazing restaurant!',
      'created_at': '2026-11-06T20:17:58+03:00',
      'service': {
        'id': 1,
        'slug': 'amran',
        'name': 'الاسد',
        'main_image': 'http://localhost/storage/amran.jpg',
        'region': {'name': 'المزة'},
        'category': {'name': 'مطاعم'},
      },
    },
  ],
};

Map<String, dynamic> _writtenReviewBody() => {
  'success': true,
  'message': 'messages.review_added',
  'data': {
    'id': 35,
    'rating': 5,
    'comment': 'Amazing restaurant!',
    'created_at': '2026-11-06T20:17:58+03:00',
  },
};
