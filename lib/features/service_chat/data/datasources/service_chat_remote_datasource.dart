import 'package:dio/dio.dart';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_conversations_page.dart';
import 'package:dali_alsham/features/service_chat/domain/entities/service_chat_message.dart';

import '../models/service_chat_conversation_model.dart';
import '../models/service_chat_message_model.dart';

abstract interface class ServiceChatRemoteDataSource {
  Future<void> start({required int serviceId});

  Future<ServiceChatConversationsPage> getConversations({
    required int page,
    required int perPage,
  });

  Future<List<ServiceChatMessage>> getMessages({
    required int conversationId,
    required int page,
    required int perPage,
  });

  Future<ServiceChatMessage> sendMessage({
    required int conversationId,
    required String text,
  });
}

/// Remote data source backed by the Dalil Dimashq service chat endpoints.
class DalilServiceChatRemoteDataSource implements ServiceChatRemoteDataSource {
  DalilServiceChatRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> start({required int serviceId}) async {
    try {
      await _dio.post<dynamic>(
        ApiConstants.serviceChatStartPath,
        data: <String, dynamic>{'service_id': serviceId},
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<ServiceChatConversationsPage> getConversations({
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.serviceChatConversationsPath,
        queryParameters: <String, dynamic>{'page': page, 'per_page': perPage},
      );
      final map = _asMap(response.data);
      final pagination = _asMap(map['pagination']);
      final currentPage = (pagination['current_page'] as num?)?.toInt() ?? page;
      final hasMore = pagination['has_more'] == true;
      return ServiceChatConversationsPage(
        conversations: [
          for (final row in _asList(map['data']))
            if (row is Map<String, dynamic>)
              ServiceChatConversationModel.fromJson(row),
        ],
        hasMore: hasMore,
        nextPage: hasMore ? currentPage + 1 : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<List<ServiceChatMessage>> getMessages({
    required int conversationId,
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiConstants.serviceChatConversationMessagesPath(conversationId),
        queryParameters: <String, dynamic>{'page': page, 'per_page': perPage},
      );
      final map = _asMap(response.data);
      return [
        for (final row in _asList(map['data']))
          if (row is Map<String, dynamic>) ServiceChatMessageModel.fromJson(row),
      ];
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<ServiceChatMessage> sendMessage({
    required int conversationId,
    required String text,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.serviceChatConversationSendPath(conversationId),
        data: <String, dynamic>{'message': text},
      );
      final map = _asMap(response.data);
      return ServiceChatMessageModel.fromJson(_asMap(map['data']));
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  static Map<String, dynamic> _asMap(Object? value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};

  static List<dynamic> _asList(Object? value) =>
      value is List ? value : const [];

  AppException _mapError(DioException error) {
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
