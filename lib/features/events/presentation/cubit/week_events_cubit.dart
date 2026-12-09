import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';

enum WeekEventsStatus { initial, loading, ready, failure }

class WeekEventsState extends Equatable {
  const WeekEventsState({
    this.events = const [],
    this.status = WeekEventsStatus.initial,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<WeekEvent> events;
  final WeekEventsStatus status;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;

  WeekEventsState copyWith({
    List<WeekEvent>? events,
    WeekEventsStatus? status,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
  }) => WeekEventsState(
    events: events ?? this.events,
    status: status ?? this.status,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [events, status, total, hasMore, isLoadingMore];
}

/// Reads the public events of the current Damascus week.
class WeekEventsCubit extends Cubit<WeekEventsState> {
  WeekEventsCubit(this._repository) : super(const WeekEventsState());

  final EventRepository _repository;

  static const _perPage = 20;
  String _locale = 'en';

  Future<void> load(String locale) async {
    _locale = locale;
    emit(const WeekEventsState(status: WeekEventsStatus.loading));
    await _read(page: 1);
  }

  Future<void> refresh() => _read(page: 1);

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _read(page: state.events.length ~/ _perPage + 1, append: true);
    emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _read({required int page, bool append = false}) async {
    final result = await _repository.list(
      page: page,
      perPage: _perPage,
      locale: _locale,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: WeekEventsStatus.failure)),
      (pageResult) => emit(
        state.copyWith(
          events: append
              ? [...state.events, ...pageResult.events]
              : pageResult.events,
          status: WeekEventsStatus.ready,
          total: pageResult.total,
          hasMore: pageResult.hasMore,
        ),
      ),
    );
  }
}
