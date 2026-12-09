import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/settings/domain/token_repository.dart';
import '../../data/datasources/push_token_source.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/mark_all_notifications_read.dart';
import '../../domain/usecases/mark_notification_read.dart';
import '../../domain/usecases/register_push_device.dart';
import '../../domain/usecases/unregister_push_device.dart';

enum NotificationsStatus { initial, loading, ready, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.recipients = const [],
    this.unread = 0,
    this.isGuest = false,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isBusy = false,
    this.failure,
  });

  final NotificationsStatus status;
  final List<NotificationRecipient> recipients;
  final int unread;
  final bool isGuest;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isBusy;
  final Failure? failure;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationRecipient>? recipients,
    int? unread,
    bool? isGuest,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isBusy,
  }) => NotificationsState(
    status: status ?? this.status,
    recipients: recipients ?? this.recipients,
    unread: unread ?? this.unread,
    isGuest: isGuest ?? this.isGuest,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isBusy: isBusy ?? this.isBusy,
    failure: null,
  );

  @override
  List<Object?> get props => [
    status,
    recipients,
    unread,
    isGuest,
    hasMore,
    isLoadingMore,
    isBusy,
    failure,
  ];
}

/// This install's deliveries: registers the push token, then reads the list
/// page by page and records reads back to the backend.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._registerDevice,
    this._unregisterDevice,
    this._getNotifications,
    this._markRead,
    this._markAllRead,
    this._source,
    this._tokens,
  ) : super(const NotificationsState()) {
    _tokenSubscription = _source.onTokenRefresh.listen(_onNewToken);
  }

  final RegisterPushDevice _registerDevice;
  final UnregisterPushDevice _unregisterDevice;
  final GetNotifications _getNotifications;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;
  final PushTokenSource _source;
  final TokenRepository _tokens;

  StreamSubscription<String>? _tokenSubscription;
  String? _deviceToken;

  /// The bearer token the device row was last registered under. A null-to-null
  /// read is a guest launch, so comparing it tells a real sign-in or sign-out
  /// apart from the first token the token cubit reads at startup.
  String? _registeredBearer;
  String _locale = 'en';
  int? _nextPage;
  int _requestId = 0;

  /// Asks FCM for this install's token, tells the backend about the device,
  /// then reads the first page. Runs once when the app starts.
  Future<void> bootstrap({required String locale}) async {
    _locale = locale;
    emit(const NotificationsState(status: NotificationsStatus.loading));
    final token = await _source.currentToken();
    if (isClosed) return;
    if (token == null || token.isEmpty) {
      debugPrint('Notifications unavailable: no FCM token');
      emit(
        const NotificationsState(
          status: NotificationsStatus.failure,
          failure: UnexpectedFailure('Push token unavailable'),
        ),
      );
      return;
    }
    _deviceToken = token;
    // Handy when checking a send from the Firebase console: the console
    // addresses this token, not the project id.
    if (kDebugMode) debugPrint('FCM token: $token');
    await _register(token);
    await load(locale: locale);
  }

  /// Called when a reader signs in or out: the same device is registered again
  /// so the row travels under the new bearer token, then the list is read from
  /// that account's path. A startup read of the stored token changes nothing,
  /// because the device was already registered under it by [bootstrap].
  Future<void> sessionChanged({required String locale}) async {
    _locale = locale;
    final token = _deviceToken;
    if (token == null) return bootstrap(locale: locale);
    final bearer = await _tokens.getToken();
    if (isClosed || bearer == _registeredBearer) return;
    await _register(token);
    await load(locale: locale);
  }

  Future<void> load({required String locale}) async {
    _locale = locale;
    _nextPage = null;
    final token = _deviceToken;
    if (token == null) {
      emit(
        const NotificationsState(
          status: NotificationsStatus.failure,
          failure: UnexpectedFailure('Push token unavailable'),
        ),
      );
      return;
    }
    final requestId = ++_requestId;
    emit(state.copyWith(status: NotificationsStatus.loading));
    await _fetch(requestId, token: token, page: 1, replace: true);
  }

  Future<void> loadMore() async {
    final next = _nextPage;
    final token = _deviceToken;
    if (next == null || token == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    await _fetch(++_requestId, token: token, page: next, replace: false);
  }

  Future<void> retry() {
    if (_deviceToken == null) return bootstrap(locale: _locale);
    return load(locale: _locale);
  }

  /// Re-reads the newest page in place without blanking the list, so a push
  /// that lands while the app is open slides in as it arrives. Nothing to do
  /// before the first token arrived.
  Future<void> refresh() {
    final token = _deviceToken;
    if (token == null) return Future.value();
    _nextPage = null;
    final requestId = ++_requestId;
    return _fetch(
      requestId,
      token: token,
      page: 1,
      replace: true,
      silent: true,
    );
  }

  /// Shows a push the moment it lands, before the backend list includes it.
  ///
  /// The row is local (a negative id) and is dropped as soon as the backend
  /// page carries the same title and body.
  void receivePush(IncomingPush push) {
    if (isClosed || !push.hasContent) return;
    final known = state.recipients.any(
      (row) =>
          row.notification.title == push.title &&
          row.notification.body == push.body,
    );
    if (known) return;

    final localId = -(push.id.hashCode & 0x7fffffff) - 1;
    emit(
      state.copyWith(
        status: NotificationsStatus.ready,
        recipients: [
          NotificationRecipient(
            recipientId: localId,
            createdAt: DateTime.now(),
            notification: AppNotification(
              id: localId,
              title: push.title,
              body: push.body,
              imageUrl: push.imageUrl,
            ),
          ),
          ...state.recipients,
        ],
        unread: state.unread + 1,
      ),
    );
  }

  /// Stops deliveries to this device. A signed-in reader also drops it from
  /// their account. Answers with the backend's message, or null when there was
  /// nothing to unregister. A refusal leaves the device registered so the
  /// caller can try again.
  Future<String?> unregisterDevice() async {
    final token = _deviceToken;
    if (token == null || state.isBusy) return null;
    emit(state.copyWith(isBusy: true));
    final authenticated = await _isAuthenticated();
    if (isClosed) return null;
    final result = await _unregisterDevice(
      UnregisterDeviceParams(
        token: token,
        locale: _locale,
        authenticated: authenticated,
      ),
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(isBusy: false));
        return failure.message;
      },
      (message) {
        _deviceToken = null;
        _nextPage = null;
        emit(const NotificationsState(status: NotificationsStatus.ready));
        return message.isEmpty ? null : message;
      },
    );
  }

  /// Marks one delivery read. Null on success, otherwise the message to show.
  Future<String?> markRead(int recipientId) async {
    final token = _deviceToken;
    if (token == null || state.isBusy) return null;
    final recipient = state.recipients
        .where((row) => row.recipientId == recipientId)
        .firstOrNull;
    if (recipient == null || recipient.isRead) return null;
    // A locally injected push has no backend row to mark.
    if (recipientId < 0) {
      _markLocalRead(recipientId);
      return null;
    }
    emit(state.copyWith(isBusy: true));
    final authenticated = await _isAuthenticated();
    if (isClosed) return null;
    final result = await _markRead(
      MarkNotificationReadParams(
        deviceToken: token,
        recipientId: recipientId,
        authenticated: authenticated,
      ),
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(isBusy: false));
        return failure.message;
      },
      (_) {
        emit(
          state.copyWith(
            isBusy: false,
            unread: state.unread > 0 ? state.unread - 1 : 0,
            recipients: [
              for (final row in state.recipients)
                if (row.recipientId == recipientId)
                  row.markedRead(DateTime.now())
                else
                  row,
            ],
          ),
        );
        return null;
      },
    );
  }

  void _markLocalRead(int recipientId) {
    emit(
      state.copyWith(
        unread: state.unread > 0 ? state.unread - 1 : 0,
        recipients: [
          for (final row in state.recipients)
            if (row.recipientId == recipientId)
              row.markedRead(DateTime.now())
            else
              row,
        ],
      ),
    );
  }

  /// Marks every delivery read. Null on success, otherwise the message to
  /// show; the backend's `marked` count needs no display of its own.
  Future<String?> markAllRead() async {
    final token = _deviceToken;
    if (token == null || state.isBusy || state.unread == 0) return null;
    emit(state.copyWith(isBusy: true));
    final authenticated = await _isAuthenticated();
    if (isClosed) return null;
    final result = await _markAllRead(
      MarkAllNotificationsReadParams(
        deviceToken: token,
        authenticated: authenticated,
      ),
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(isBusy: false));
        return failure.message;
      },
      (_) {
        final now = DateTime.now();
        emit(
          state.copyWith(
            isBusy: false,
            unread: 0,
            recipients: [
              for (final row in state.recipients)
                row.isRead ? row : row.markedRead(now),
            ],
          ),
        );
        return null;
      },
    );
  }

  Future<bool> _isAuthenticated() async =>
      (await _tokens.getToken())?.isNotEmpty ?? false;

  Future<void> _register(String token) async {
    final deviceId = await _source.deviceId();
    final deviceName = await _source.deviceName();
    if (isClosed) return;
    // A refused registration must not hide the list: reads still work with
    // the token alone.
    final result = await _registerDevice(
      RegisterDeviceParams(
        token: token,
        platform: _source.platform,
        deviceId: deviceId,
        deviceName: deviceName,
      ),
    );
    if (kDebugMode) {
      result.fold(
        (failure) => debugPrint('Push registration failed: ${failure.message}'),
        (device) => debugPrint('Push device registered: ${device.deviceId}'),
      );
    }
    // Remember the session the row was registered under, so a later sign-in or
    // sign-out is the only change that asks for another registration.
    _registeredBearer = await _tokens.getToken();
  }

  void _onNewToken(String token) {
    if (isClosed || token.isEmpty || token == _deviceToken) return;
    _deviceToken = token;
    unawaited(_register(token));
    unawaited(load(locale: _locale));
  }

  Future<void> _fetch(
    int requestId, {
    required String token,
    required int page,
    required bool replace,
    bool silent = false,
  }) async {
    final authenticated = await _isAuthenticated();
    if (isClosed || requestId != _requestId) return;
    final result = await _getNotifications(
      NotificationsParams(
        deviceToken: token,
        locale: _locale,
        page: page,
        authenticated: authenticated,
      ),
    );
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) {
        debugPrint('Notifications request failed: ${failure.message}');
        if (replace) {
          // A silent refresh that fails keeps the rows already on screen.
          if (!silent || state.recipients.isEmpty) {
            emit(
              NotificationsState(
                status: NotificationsStatus.failure,
                failure: failure,
              ),
            );
          }
        } else {
          emit(state.copyWith(isLoadingMore: false));
        }
      },
      (notifications) {
        _nextPage = notifications.hasMore ? notifications.nextPage : null;
        final backend = notifications.recipients;
        // Keep a local push the backend has not recorded yet, and drop it as
        // soon as the backend page carries the same title and body.
        final kept = [
          for (final row in state.recipients)
            if (row.recipientId < 0 &&
                !backend.any(
                  (other) =>
                      other.notification.title == row.notification.title &&
                      other.notification.body == row.notification.body,
                ))
              row,
        ];
        emit(
          state.copyWith(
            status: NotificationsStatus.ready,
            recipients: replace
                ? [...kept, ...backend]
                : [...state.recipients, ...backend],
            unread: replace ? notifications.unread + kept.length : state.unread,
            isGuest: notifications.isGuest,
            hasMore: _nextPage != null,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _tokenSubscription?.cancel();
    return super.close();
  }
}
