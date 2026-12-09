import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/week_event.dart';
import '../../domain/repositories/event_repository.dart';

class EventBookingState extends Equatable {
  const EventBookingState({this.isBusy = false});

  final bool isBusy;

  @override
  List<Object?> get props => [isBusy];
}

/// Books a seat in one event for the signed-in reader.
class EventBookingCubit extends Cubit<EventBookingState> {
  EventBookingCubit(this._repository) : super(const EventBookingState());

  final EventRepository _repository;

  /// Null when the booking was stored; otherwise the words to show — including
  /// the backend's "already booked" sentence.
  Future<String?> book({
    required int eventId,
    required int seats,
    String? notes,
    required String locale,
  }) async {
    emit(const EventBookingState(isBusy: true));
    final result = await _repository.book(
      eventId: eventId,
      seats: seats,
      notes: notes,
      locale: locale,
    );
    if (!isClosed) emit(const EventBookingState());
    return result.fold((failure) => failure.message, (_) => null);
  }
}

enum MyBookingsStatus { initial, loading, ready, failure }

class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.bookings = const [],
    this.status = MyBookingsStatus.initial,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<UserEventBooking> bookings;
  final MyBookingsStatus status;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;

  MyBookingsState copyWith({
    List<UserEventBooking>? bookings,
    MyBookingsStatus? status,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
  }) => MyBookingsState(
    bookings: bookings ?? this.bookings,
    status: status ?? this.status,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [bookings, status, total, hasMore, isLoadingMore];
}

/// Reads the signed-in reader's event bookings.
class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit(this._repository) : super(const MyBookingsState());

  final EventRepository _repository;

  static const _perPage = 20;
  String _locale = 'en';

  Future<void> load(String locale) async {
    _locale = locale;
    emit(const MyBookingsState(status: MyBookingsStatus.loading));
    await _read(page: 1);
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _read(page: state.bookings.length ~/ _perPage + 1, append: true);
    emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _read({required int page, bool append = false}) async {
    final result = await _repository.myBookings(
      page: page,
      perPage: _perPage,
      locale: _locale,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: MyBookingsStatus.failure)),
      (pageResult) => emit(
        state.copyWith(
          bookings: append
              ? [...state.bookings, ...pageResult.bookings]
              : pageResult.bookings,
          status: MyBookingsStatus.ready,
          total: pageResult.total,
          hasMore: pageResult.hasMore,
        ),
      ),
    );
  }
}
