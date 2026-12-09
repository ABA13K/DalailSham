import 'dart:async';

import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/service_profile/presentation/cubit/service_nearby_cubit.dart';
import 'package:dali_alsham/features/services/domain/entities/service_page.dart';
import 'package:dali_alsham/features/services/domain/entities/service_summary.dart';
import 'package:dali_alsham/features/services/domain/usecases/get_nearby_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetNearbyServices extends Mock implements GetNearbyServices {}

const _near = ServiceSummary(
  id: 2,
  name: 'عمران',
  slug: 'amran-1',
  distanceKm: 0.72,
);

NearbyServicesParams _singleRequest(GetNearbyServices usecase) =>
    verify(() => usecase.call(captureAny())).captured.single
        as NearbyServicesParams;

void main() {
  late _MockGetNearbyServices getNearby;
  late ServiceNearbyCubit cubit;

  setUpAll(
    () => registerFallbackValue(
      const NearbyServicesParams(slug: 'amran', locale: 'en'),
    ),
  );

  setUp(() {
    getNearby = _MockGetNearbyServices();
    cubit = ServiceNearbyCubit(getNearby);
  });

  tearDown(() => cubit.close());

  test('loads the places around the service with the location', () async {
    when(() => getNearby.call(any())).thenAnswer(
      (_) async =>
          const Success(ServicePage(services: [_near], hasMore: false)),
    );

    await cubit.load(
      slug: 'amran',
      locale: 'ar',
      authenticated: true,
      userLat: 33.505,
      userLng: 36.285,
    );

    final params = _singleRequest(getNearby);
    expect(params.slug, 'amran');
    expect(params.locale, 'ar');
    expect(params.page, 1);
    expect(params.authenticated, isTrue);
    expect(params.userLat, 33.505);
    expect(params.userLng, 36.285);
    expect(cubit.state.status, ServiceNearbyStatus.ready);
    expect(cubit.state.services, [_near]);
  });

  test('the next page appends to the places already shown', () async {
    when(() => getNearby.call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(services: [_near], hasMore: true, nextPage: 2),
      ),
    );

    await cubit.load(slug: 'amran', locale: 'en');
    expect(cubit.state.hasMore, isTrue);

    when(() => getNearby.call(any())).thenAnswer(
      (_) async => const Success(
        ServicePage(
          services: [ServiceSummary(id: 3, name: 'الاسد')],
          hasMore: false,
        ),
      ),
    );
    await cubit.loadMore();

    expect(cubit.state.services.map((service) => service.id), [2, 3]);
    expect(cubit.state.hasMore, isFalse);
    expect(cubit.state.isLoadingMore, isFalse);
  });

  test('a failure leaves the section empty and retryable', () async {
    when(
      () => getNearby.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await cubit.load(slug: 'amran', locale: 'en');

    expect(cubit.state.status, ServiceNearbyStatus.failure);
    expect(cubit.state.services, isEmpty);

    when(() => getNearby.call(any())).thenAnswer(
      (_) async =>
          const Success(ServicePage(services: [_near], hasMore: false)),
    );
    await cubit.retry();

    expect(cubit.state.status, ServiceNearbyStatus.ready);
    expect(cubit.state.services, [_near]);
    final retried =
        verify(() => getNearby.call(captureAny())).captured.last
            as NearbyServicesParams;
    expect(retried.slug, 'amran');
  });

  test('ignores an older response that arrives last', () async {
    final stale = Completer<Result<ServicePage>>();
    var calls = 0;
    when(() => getNearby.call(any())).thenAnswer((_) {
      calls++;
      return calls == 1
          ? stale.future
          : Future.value(
              const Success(ServicePage(services: [], hasMore: false)),
            );
    });

    final pending = cubit.load(slug: 'amran', locale: 'en');
    await cubit.load(slug: 'amran', locale: 'ar');
    stale.complete(
      const Success(ServicePage(services: [_near], hasMore: false)),
    );
    await pending;

    expect(cubit.state.services, isEmpty);
  });
}
