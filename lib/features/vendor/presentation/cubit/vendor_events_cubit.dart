import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';

enum VendorEventsStatus { initial, loading, ready, failure }

class VendorEventsState extends Equatable {
  const VendorEventsState({
    this.events = const [],
    this.status = VendorEventsStatus.initial,
    this.statusFilter,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isBusy = false,
  });

  final List<VendorEvent> events;
  final VendorEventsStatus status;

  /// `pending`, `approved` or null for every event.
  final String? statusFilter;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;

  /// A delete is in flight.
  final bool isBusy;

  VendorEventsState copyWith({
    List<VendorEvent>? events,
    VendorEventsStatus? status,
    String? statusFilter,
    bool clearFilter = false,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isBusy,
  }) => VendorEventsState(
    events: events ?? this.events,
    status: status ?? this.status,
    statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isBusy: isBusy ?? this.isBusy,
  );

  @override
  List<Object?> get props => [
    events,
    status,
    statusFilter,
    total,
    hasMore,
    isLoadingMore,
    isBusy,
  ];
}

/// Reads the signed-in vendor's events, filters them and deletes one.
class VendorEventsCubit extends Cubit<VendorEventsState> {
  VendorEventsCubit(this._repository) : super(const VendorEventsState());

  final VendorEventRepository _repository;

  String _locale = 'en';
  static const _perPage = 20;

  Future<void> load(
    String locale, {
    String? status,
    bool clearFilter = false,
  }) async {
    _locale = locale;
    emit(
      state.copyWith(
        status: VendorEventsStatus.loading,
        statusFilter: status,
        clearFilter: clearFilter || status == null,
        events: const [],
      ),
    );
    await _read(page: 1, status: status);
  }

  Future<void> refresh() => _read(page: 1, status: state.statusFilter);

  Future<String?> delete(int id) async {
    _emit(state.copyWith(isBusy: true));
    final result = await _repository.delete(id: id, locale: _locale);
    _emit(state.copyWith(isBusy: false));
    return result.fold((failure) => failure.message, (_) async {
      await refresh();
      return null;
    });
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    _emit(state.copyWith(isLoadingMore: true));
    await _read(page: state.events.length ~/ _perPage + 1, append: true);
    _emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _read({
    required int page,
    String? status,
    bool append = false,
  }) async {
    final result = await _repository.list(
      status: status,
      page: page,
      perPage: _perPage,
      locale: _locale,
    );
    if (isClosed) return;

    result.fold(
      (failure) => _emit(state.copyWith(status: VendorEventsStatus.failure)),
      (pageResult) => _emit(
        state.copyWith(
          events: append
              ? [...state.events, ...pageResult.events]
              : pageResult.events,
          status: VendorEventsStatus.ready,
          total: pageResult.total,
          hasMore: pageResult.hasMore,
        ),
      ),
    );
  }

  void _emit(VendorEventsState next) {
    if (isClosed) return;
    emit(next);
  }
}
