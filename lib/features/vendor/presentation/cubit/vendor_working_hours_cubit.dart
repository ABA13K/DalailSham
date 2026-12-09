import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/vendor_working_hours.dart';
import '../../domain/repositories/vendor_working_hours_repository.dart';

enum VendorWorkingHoursStatus { initial, loading, ready, failure }

class VendorWorkingHoursState extends Equatable {
  const VendorWorkingHoursState({
    this.hours = const VendorWorkingHours.empty(),
    this.status = VendorWorkingHoursStatus.initial,
    this.isBusy = false,
  });

  final VendorWorkingHours hours;
  final VendorWorkingHoursStatus status;

  /// A write is in flight, so no second one should start.
  final bool isBusy;

  VendorWorkingHoursState copyWith({
    VendorWorkingHours? hours,
    VendorWorkingHoursStatus? status,
    bool? isBusy,
  }) => VendorWorkingHoursState(
    hours: hours ?? this.hours,
    status: status ?? this.status,
    isBusy: isBusy ?? this.isBusy,
  );

  @override
  List<Object?> get props => [hours, status, isBusy];
}

/// Reads and edits the working hours of the signed-in vendor's service.
///
/// Every write answers with the message to show, or null when it worked, so a
/// rejected request still reaches the vendor with the words the backend used.
class VendorWorkingHoursCubit extends Cubit<VendorWorkingHoursState> {
  VendorWorkingHoursCubit(this._repository, {String locale = 'en'})
    : _locale = locale,
      super(const VendorWorkingHoursState());

  final VendorWorkingHoursRepository _repository;

  String _locale;

  Future<void> load(String locale) async {
    _locale = locale;
    emit(
      const VendorWorkingHoursState(status: VendorWorkingHoursStatus.loading),
    );
    await _read();
  }

  Future<String?> saveDays(List<VendorWorkingDayEdit> days) =>
      _write(() => _repository.saveDays(days: days, locale: _locale));

  Future<String?> applyAll({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
  }) => _write(
    () => _repository.applyAll(
      openTime: openTime,
      closeTime: closeTime,
      isClosed: isClosed,
      locale: _locale,
    ),
  );

  Future<String?> updateDay({
    required int id,
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
  }) => _write(
    () => _repository.updateDay(
      id: id,
      openTime: openTime,
      closeTime: closeTime,
      isClosed: isClosed,
      locale: _locale,
    ),
  );

  Future<String?> _write(Future<Result<Object?>> Function() request) async {
    _emit(state.copyWith(isBusy: true));
    final result = await request();
    return result.fold(
      (failure) {
        _emit(state.copyWith(isBusy: false));
        return failure.message;
      },
      (_) async {
        _emit(state.copyWith(isBusy: false));
        // The week the server stored is the truth, so the page re-reads it
        // rather than trusting what the write echoed back.
        await _read();
        return null;
      },
    );
  }

  /// Reads the week, keeping whatever is already on screen meanwhile.
  Future<void> _read() async {
    final result = await _repository.load(locale: _locale);
    if (isClosed) return;
    result.fold(
      (failure) =>
          _emit(state.copyWith(status: VendorWorkingHoursStatus.failure)),
      (hours) => _emit(
        state.copyWith(hours: hours, status: VendorWorkingHoursStatus.ready),
      ),
    );
  }

  /// A write can answer after the page that started it is gone.
  void _emit(VendorWorkingHoursState next) {
    if (isClosed) return;
    emit(next);
  }
}
