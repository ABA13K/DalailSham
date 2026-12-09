import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';

enum VendorBookingsStatus { initial, loading, ready, failure }

class VendorBookingsState extends Equatable {
  const VendorBookingsState({
    this.bookings = const [],
    this.eventTitle = '',
    this.status = VendorBookingsStatus.initial,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<VendorEventBooking> bookings;
  final String eventTitle;
  final VendorBookingsStatus status;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;

  VendorBookingsState copyWith({
    List<VendorEventBooking>? bookings,
    String? eventTitle,
    VendorBookingsStatus? status,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
  }) => VendorBookingsState(
    bookings: bookings ?? this.bookings,
    eventTitle: eventTitle ?? this.eventTitle,
    status: status ?? this.status,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [
    bookings,
    eventTitle,
    status,
    total,
    hasMore,
    isLoadingMore,
  ];
}

/// Reads the people booked into one event.
class VendorBookingsCubit extends Cubit<VendorBookingsState> {
  VendorBookingsCubit(this._repository) : super(const VendorBookingsState());

  final VendorEventRepository _repository;

  static const _perPage = 20;
  int _eventId = 0;
  String _locale = 'en';

  Future<void> load({
    required int eventId,
    required String locale,
    String? title,
  }) async {
    _eventId = eventId;
    _locale = locale;
    emit(
      VendorBookingsState(
        status: VendorBookingsStatus.loading,
        eventTitle: title ?? '',
      ),
    );
    await _read(page: 1);
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _read(page: state.bookings.length ~/ _perPage + 1, append: true);
    emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _read({required int page, bool append = false}) async {
    final result = await _repository.bookings(
      id: _eventId,
      page: page,
      perPage: _perPage,
      locale: _locale,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: VendorBookingsStatus.failure)),
      (pageResult) => emit(
        state.copyWith(
          bookings: append
              ? [...state.bookings, ...pageResult.bookings]
              : pageResult.bookings,
          eventTitle: pageResult.eventTitle.isEmpty
              ? state.eventTitle
              : pageResult.eventTitle,
          status: VendorBookingsStatus.ready,
          total: pageResult.total,
          hasMore: pageResult.hasMore,
        ),
      ),
    );
  }
}
