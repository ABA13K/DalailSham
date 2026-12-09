import 'dart:convert';

import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/service_chat/data/datasources/vendor_service_chat_remote_datasource.dart';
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
  test('lists the vendor threads with their customers', () async {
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
          'id': 3,
          'status': 'active',
          'unread_count': 1,
          'user': {'id': 12, 'full_name': 'Ali', 'avatar': null},
          'last_message': {
            'preview': 'اهلا اي هنا',
            'sender': 'vendor',
            'at': '2026-11-16T20:35:22+03:00',
          },
          'created_at': '2026-11-16T20:30:13+03:00',
        },
      ],
    });
    final source = DalilVendorServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await source.getConversations(page: 1, perPage: 10);

    expect(adapter.captured?.path, ApiConstants.vendorServiceChatConversationsPath);
    expect(page.hasMore, isFalse);
    expect(page.conversations, hasLength(1));
    expect(page.conversations.single.id, 3);
    expect(page.conversations.single.userName, 'Ali');
    expect(page.conversations.single.lastMessage, 'اهلا اي هنا');
    expect(page.conversations.single.unreadCount, 1);
  });

  test('reads messages and marks the vendor lines as mine', () async {
    final adapter = _CapturingAdapter({
      'conversation_id': 3,
      'data': [
        {
          'id': 4,
          'sender_type': 'vendor',
          'content': 'اهلا اي هنا',
          'attachments': null,
          'is_read': false,
          'read_at': null,
          'created_at': '2026-11-16T20:35:22+03:00',
        },
        {
          'id': 3,
          'sender_type': 'user',
          'content': 'مرحبا، عندكم توصيل للمزة؟',
          'attachments': null,
          'is_read': false,
          'read_at': null,
          'created_at': '2026-11-16T20:33:53+03:00',
        },
      ],
    });
    final source = DalilVendorServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final messages = await source.getMessages(
      conversationId: 3,
      page: 1,
      perPage: 10,
    );

    expect(
      adapter.captured?.path,
      ApiConstants.vendorServiceChatConversationMessagesPath(3),
    );
    expect(messages, hasLength(2));
    expect(messages.first.isMine, isTrue); // vendor
    expect(messages.last.isMine, isFalse); // user
  });

  test('sends a reply and returns the vendor line', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم إرسال الرسالة',
      'data': {
        'id': 4,
        'sender_type': 'vendor',
        'content': 'اهلا اي هنا',
        'attachments': null,
        'is_read': false,
        'read_at': null,
        'created_at': '2026-11-16T20:35:22+03:00',
      },
    });
    final source = DalilVendorServiceChatRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await source.sendMessage(conversationId: 3, text: 'اهلا اي هنا');

    expect(adapter.captured?.method, 'POST');
    expect(
      adapter.captured?.path,
      ApiConstants.vendorServiceChatConversationSendPath(3),
    );
    expect(adapter.captured?.data, {'message': 'اهلا اي هنا'});
    expect(message.isMine, isTrue);
    expect(message.content, 'اهلا اي هنا');
  });
}
