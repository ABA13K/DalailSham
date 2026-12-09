import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../../../services/domain/usecases/get_nearby_services.dart';

enum ServiceNearbyStatus { initial, loading, ready, failure }

class ServiceNearbyState extends Equatable {
  const ServiceNearbyState({
    this.status = ServiceNearbyStatus.initial,
    this.services = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final ServiceNearbyStatus status;
  final List<ServiceSummary> services;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? failure;

  ServiceNearbyState copyWith({
    ServiceNearbyStatus? status,
    List<ServiceSummary>? services,
    bool? hasMore,
    bool? isLoadingMore,
  }) => ServiceNearbyState(
    status: status ?? this.status,
    services: services ?? this.services,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: null,
  );

  @override
  List<Object?> get props => [
    status,
    services,
    hasMore,
    isLoadingMore,
    failure,
  ];
}

/// The places around one service, read page by page. The signed-in variant can
/// also say which of them the reader already favorited.
class ServiceNearbyCubit extends Cubit<ServiceNearbyState> {
  ServiceNearbyCubit(this._getNearby) : super(const ServiceNearbyState());

  final GetNearbyServices _getNearby;

  String _slug = '';
  String _locale = 'en';
  bool _authenticated = false;
  double? _userLat;
  double? _userLng;
  int? _nextPage;
  int _requestId = 0;

  Future<void> load({
    required String slug,
    required String locale,
    bool authenticated = false,
    double? userLat,
    double? userLng,
  }) async {
    _slug = slug;
    _locale = locale;
    _authenticated = authenticated;
    _userLat = userLat;
    _userLng = userLng;
    _nextPage = null;
    final requestId = ++_requestId;
    emit(const ServiceNearbyState(status: ServiceNearbyStatus.loading));
    await _fetch(requestId, page: 1, replace: true);
  }

  Future<void> loadMore() async {
    final next = _nextPage;
    if (next == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _fetch(++_requestId, page: next, replace: false);
  }

  Future<void> retry() => load(
    slug: _slug,
    locale: _locale,
    authenticated: _authenticated,
    userLat: _userLat,
    userLng: _userLng,
  );

  Future<void> _fetch(
    int requestId, {
    required int page,
    required bool replace,
  }) async {
    final result = await _getNearby(
      NearbyServicesParams(
        slug: _slug,
        locale: _locale,
        page: page,
        authenticated: _authenticated,
        userLat: _userLat,
        userLng: _userLng,
      ),
    );
    if (isClosed || requestId != _requestId) return;

    result.fold(
      (failure) {
        if (replace) {
          emit(
            ServiceNearbyState(
              status: ServiceNearbyStatus.failure,
              failure: failure,
            ),
          );
        } else {
          emit(state.copyWith(isLoadingMore: false));
        }
      },
      (pageResult) {
        _nextPage = pageResult.hasMore ? pageResult.nextPage : null;
        emit(
          state.copyWith(
            status: ServiceNearbyStatus.ready,
            services: replace
                ? pageResult.services
                : [...state.services, ...pageResult.services],
            hasMore: _nextPage != null,
            isLoadingMore: false,
          ),
        );
      },
    );
  }
}
