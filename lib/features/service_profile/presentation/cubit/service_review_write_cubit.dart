import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/usecases/create_service_review.dart';
import '../../domain/usecases/delete_service_review.dart';
import '../../domain/usecases/update_service_review.dart';

class ServiceReviewWriteState extends Equatable {
  const ServiceReviewWriteState({this.isBusy = false});

  /// A create, update or delete is in flight, so no second one may start.
  final bool isBusy;

  @override
  List<Object?> get props => [isBusy];
}

/// Writes the signed-in reader's review: one per service, then rewritten or
/// removed by its own id.
///
/// Every call answers with the message to show, or null when it worked, so a
/// refusal — a second review of the same service, say — reaches the reader in
/// the backend's own words.
class ServiceReviewWriteCubit extends Cubit<ServiceReviewWriteState> {
  ServiceReviewWriteCubit(this._create, this._update, this._delete)
    : super(const ServiceReviewWriteState());

  final CreateServiceReview _create;
  final UpdateServiceReview _update;
  final DeleteServiceReview _delete;

  Future<String?> add({
    required String slug,
    required String locale,
    required int rating,
    String? comment,
  }) => _run(
    () => _create(
      CreateReviewParams(
        slug: slug,
        locale: locale,
        rating: rating,
        comment: comment,
      ),
    ),
  );

  Future<String?> edit({
    required int id,
    required String locale,
    required int rating,
    String? comment,
  }) => _run(
    () => _update(
      UpdateReviewParams(
        id: id,
        locale: locale,
        rating: rating,
        comment: comment,
      ),
    ),
  );

  Future<String?> remove({required int id}) =>
      _run(() => _delete(DeleteReviewParams(id: id)));

  Future<String?> _run<T>(Future<Result<T>> Function() action) async {
    if (state.isBusy) return null;
    emit(const ServiceReviewWriteState(isBusy: true));
    final result = await action();
    if (isClosed) return null;
    emit(const ServiceReviewWriteState());
    return result.fold((failure) => failure.message, (_) => null);
  }
}
