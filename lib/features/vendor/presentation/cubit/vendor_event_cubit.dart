import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor_event.dart';
import '../../domain/repositories/vendor_event_repository.dart';

class VendorEventState extends Equatable {
  const VendorEventState({this.isBusy = false});

  final bool isBusy;

  @override
  List<Object?> get props => [isBusy];
}

/// Adds or rewrites one event of the signed-in vendor's week.
class VendorEventCubit extends Cubit<VendorEventState> {
  VendorEventCubit(this._repository) : super(const VendorEventState());

  final VendorEventRepository _repository;

  /// [id] is null for a new event; otherwise the row is rewritten.
  /// Null answers when the event was stored; otherwise the words to show.
  Future<String?> save({
    required VendorEventEdit edit,
    required String locale,
    int? id,
  }) async {
    if (isClosed) return null;
    emit(const VendorEventState(isBusy: true));
    final result = id == null
        ? await _repository.create(edit: edit, locale: locale)
        : await _repository.update(id: id, edit: edit, locale: locale);
    if (!isClosed) emit(const VendorEventState());

    return result.fold((failure) => failure.message, (_) => null);
  }
}
