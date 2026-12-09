import 'dart:convert';

import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/service_chat/data/datasources/service_chat_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.payload);

  final Map<String, dynamic> payload;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('starts a chat with a service over POST', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم فتح المحادثة',
      'data': null,
    });
    final source = DalilServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await source.start(serviceId: 5);

    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.path, ApiConstants.serviceChatStartPath);
    expect(adapter.captured?.data, {'service_id': 5});
  });

  test('lists the conversations with their services', () async {
    final adapter = _CapturingAdapter({
      'count': 1,
      'pagination': {
        'current_page': 1,
        'per_page': 20,
        'total': 1,
        'has_more': false,
      },
      'data': [
        {
          'id': 1,
          'status': 'active',
          'unread_count': 2,
          'service': {
            'id': 5,
            'name': 'al amran',
            'slug': 'al-amran-PiA8',
            'image': 'https://dalildimashq.com/x.png',
          },
          'last_message': {
            'preview': 'مرحبا، عندكم توصيل للمزة؟',
            'sender': 'user',
            'at': '2026-11-16T18:01:26+03:00',
          },
          'created_at': '2026-11-16T17:41:57+03:00',
        },
      ],
    });
    final source = DalilServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await source.getConversations(page: 1, perPage: 10);

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.serviceChatConversationsPath);
    expect(adapter.captured?.queryParameters['page'], 1);
    expect(adapter.captured?.queryParameters['per_page'], 10);
    expect(page.hasMore, isFalse);
    expect(page.conversations, hasLength(1));
    expect(page.conversations.single.id, 1);
    expect(page.conversations.single.serviceId, 5);
    expect(page.conversations.single.serviceName, 'al amran');
    expect(page.conversations.single.lastMessage, 'مرحبا، عندكم توصيل للمزة؟');
    expect(page.conversations.single.unreadCount, 2);
  });

  test('reads one conversation messages', () async {
    final adapter = _CapturingAdapter({
      'conversation_id': 1,
      'data': [
        {
          'id': 1,
          'sender_type': 'user',
          'content': 'مرحبا، عندكم توصيل للمزة؟',
          'attachments': null,
          'is_read': false,
          'read_at': null,
          'created_at': '2026-11-16T18:01:26+03:00',
        },
        {
          'id': 2,
          'sender_type': 'service',
          'content': 'أهلاً، نعم نوصل',
          'attachments': null,
          'is_read': true,
          'read_at': '2026-11-16T18:02:00+03:00',
          'created_at': '2026-11-16T18:02:00+03:00',
        },
      ],
    });
    final source = DalilServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final messages = await source.getMessages(
      conversationId: 1,
      page: 1,
      perPage: 10,
    );

    expect(
      adapter.captured?.path,
      ApiConstants.serviceChatConversationMessagesPath(1),
    );
    expect(messages, hasLength(2));
    expect(messages.first.isMine, isTrue);
    expect(messages.first.content, 'مرحبا، عندكم توصيل للمزة؟');
    expect(messages.last.isMine, isFalse);
    expect(messages.last.content, 'أهلاً، نعم نوصل');
  });

  test('sends a message and returns the stored line', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم إرسال الرسالة',
      'data': {
        'id': 3,
        'sender_type': 'user',
        'content': 'شكراً',
        'attachments': null,
        'is_read': false,
        'read_at': null,
        'created_at': '2026-11-16T18:03:00+03:00',
      },
    });
    final source = DalilServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await source.sendMessage(conversationId: 1, text: 'شكراً');

    expect(adapter.captured?.method, 'POST');
    expect(
      adapter.captured?.path,
      ApiConstants.serviceChatConversationSendPath(1),
    );
    expect(adapter.captured?.data, {'message': 'شكراً'});
    expect(message.id, 3);
    expect(message.isMine, isTrue);
    expect(message.content, 'شكراً');
  });
}
