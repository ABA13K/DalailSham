import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/conversation_messages_page.dart';
import '../../domain/entities/send_message_result.dart';
import '../models/conversation_message_model.dart';
import '../models/conversation_model.dart';
import '../models/embedded_service_model.dart';

abstract interface class ConversationsRemoteDataSource {
  Future<Conversation> startConversation();

  Future<List<Conversation>> getConversations();

  Future<ConversationMessagesPage> getMessages({
    required int id,
    required int page,
    required int perPage,
  });

  Future<SendMessageResult> sendMessage({
    required int id,
    required String text,
  });

  Future<void> deleteConversation(int id);
}

/// Remote data source backed by the Dalil Dimashq chat endpoints.
class DalilConversationsRemoteDataSource
    implements ConversationsRemoteDataSource {
  DalilConversationsRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<Conversation> startConversation() async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.chatConversationsPath,
      );
      final data = _data(response.data);
      return ConversationModel(
        id: (data['conversation_id'] as num?)?.toInt() ?? 0,
        title: '',
      );
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  @override
  Future<List<Conversation>> getConversations() async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.chatConversationsPath,
      );
      return [
        for (final row in _list(response.data))
          if (row is Map<String, dynamic>) ConversationModel.fromJson(row),
      ];
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  @override
  Future<ConversationMessagesPage> getMessages({
    required int id,
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.chatConversationMessagesPath(id),
        queryParameters: <String, dynamic>{'page': page, 'per_page': perPage},
      );
      final map = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final pagination = map['pagination'];
      return ConversationMessagesPage(
        messages: [
          for (final row in _list(map))
            if (row is Map<String, dynamic>)
              ConversationMessageModel.fromJson(row),
        ],
        currentPage: pagination is Map<String, dynamic>
            ? (pagination['current_page'] as num?)?.toInt() ?? page
            : page,
        lastPage: pagination is Map<String, dynamic>
            ? (pagination['last_page'] as num?)?.toInt() ?? page
            : page,
        total: pagination is Map<String, dynamic>
            ? (pagination['total'] as num?)?.toInt() ?? 0
            : 0,
      );
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  @override
  Future<SendMessageResult> sendMessage({
    required int id,
    required String text,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.chatConversationMessagesPath(id),
        data: <String, dynamic>{'message': text},
      );
      final data = _data(response.data);
      final services = data['services'];
      return SendMessageResult(
        reply: (data['reply'] as String?) ?? '',
        services: [
          for (final row in (services is List ? services : const []))
            if (row is Map<String, dynamic>) EmbeddedServiceModel.fromJson(row),
        ],
      );
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  @override
  Future<void> deleteConversation(int id) async {
    try {
      await _dio.delete<dynamic>('${ApiConstants.chatConversationsPath}/$id');
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  static Map<String, dynamic> _data(Object? body) {
    if (body is! Map<String, dynamic>) return const {};
    final data = body['data'];
    return data is Map<String, dynamic> ? data : const {};
  }

  static List<dynamic> _list(Object? body) {
    final map = body is Map<String, dynamic> ? body : const {};
    final data = map['data'];
    return data is List ? data : const [];
  }

  AppException _map(DioException error) {
    if (error.type == DioExceptionType.badResponse) {
      final body = error.response?.data;
      final message = body is Map<String, dynamic> ? body['message'] : null;
      return ServerException(
        message is String && message.isNotEmpty
            ? message
            : 'HTTP ${error.response?.statusCode}',
      );
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      _ => ServerException(error.message ?? 'Request failed'),
    };
  }
}
