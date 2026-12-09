import 'dart:convert';

import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/conversations/data/datasources/conversations_remote_datasource.dart';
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
  test('starts a conversation over POST and reads its id', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم بدء محادثة جديدة',
      'data': {'conversation_id': 4, 'created_at': '2026-11-14T16:49:09+03:00'},
    });
    final source = DalilConversationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final conversation = await source.startConversation();

    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.path, ApiConstants.chatConversationsPath);
    expect(conversation.id, 4);
  });

  test('lists the conversations from the data array', () async {
    final adapter = _CapturingAdapter({
      'message': 'محادثاتك',
      'data': [
        {
          'id': 4,
          'title': 'محادثة',
          'messages_count': 0,
          'last_message_at': '2026-11-14T16:49:09+03:00',
          'last_message': null,
        },
        {
          'id': 1,
          'title': 'بدي مطعم في مشروع دمر',
          'messages_count': 76,
          'last_message_at': '2026-11-14T16:46:53+03:00',
          'last_message': 'عذراً',
        },
      ],
    });
    final source = DalilConversationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final conversations = await source.getConversations();

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.chatConversationsPath);
    expect(conversations, hasLength(2));
    expect(conversations.first.id, 4);
    expect(conversations.first.title, 'محادثة');
    expect(conversations.last.title, 'بدي مطعم في مشروع دمر');
    expect(conversations.last.messagesCount, 76);
  });

  test('reads one conversation messages with page and per_page', () async {
    final adapter = _CapturingAdapter({
      'conversation': {
        'id': 1,
        'title': 'بدي مطعم',
        'created_at': '2026-11-10T15:39:43+03:00',
      },
      'pagination': {
        'current_page': 2,
        'per_page': 10,
        'total': 75,
        'last_page': 8,
      },
      'data': [
        {
          'id': 1,
          'role': 'user',
          'content': 'مرحبا',
          'attachments': null,
          'services': null,
          'created_at': '2026-11-14T16:46:53+03:00',
        },
        {
          'id': 2,
          'role': 'assistant',
          'content': 'أهلاً',
          'attachments': ['https://dalildimashq.com/a.png'],
          'services': [
            {
              'id': 4,
              'slug': 'ali',
              'name_ar': 'علي',
              'name_en': 'ali',
              'address_ar': 'مشروع دمر',
              'rating': 4,
              'reviews': 12,
              'region': 'مشروع دمر',
              'category': 'مطاعم',
              'main_image': 'https://dalildimashq.com/x.png',
              'lat': null,
              'lng': null,
            },
          ],
          'created_at': '2026-11-14T16:46:54+03:00',
        },
      ],
    });
    final source = DalilConversationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await source.getMessages(id: 1, page: 2, perPage: 10);

    expect(adapter.captured?.method, 'GET');
    expect(
      adapter.captured?.path,
      ApiConstants.chatConversationMessagesPath(1),
    );
    expect(adapter.captured?.queryParameters['page'], 2);
    expect(adapter.captured?.queryParameters['per_page'], 10);
    expect(page.currentPage, 2);
    expect(page.lastPage, 8);
    expect(page.total, 75);
    expect(page.hasOlder, isTrue);
    expect(page.previousPage, 1);
    expect(page.messages, hasLength(2));
    expect(page.messages.first.isMine, isTrue);
    expect(page.messages.first.services, isEmpty);
    expect(page.messages.last.isMine, isFalse);
    expect(page.messages.last.attachments, ['https://dalildimashq.com/a.png']);
    expect(page.messages.last.services, hasLength(1));
    expect(page.messages.last.services.single.slug, 'ali');
    expect(page.messages.last.services.single.region, 'مشروع دمر');
  });

  test(
    'sends a message and returns the assistant reply with its services',
    () async {
      final adapter = _CapturingAdapter({
        'message': 'تم إرسال الرسالة',
        'data': {
          'conversation_id': 4,
          'reply': 'عثرت على مطعم',
          'services': [
            {
              'id': 4,
              'slug': 'ali',
              'name_ar': 'علي',
              'name_en': 'ali',
              'region': 'مشروع دمر',
              'category': 'مطاعم',
            },
          ],
        },
      });
      final source = DalilConversationsRemoteDataSource(
        Dio()..httpClientAdapter = adapter,
      );

      final result = await source.sendMessage(id: 4, text: 'مرحبا');

      expect(adapter.captured?.method, 'POST');
      expect(
        adapter.captured?.path,
        ApiConstants.chatConversationMessagesPath(4),
      );
      expect(adapter.captured?.data, {'message': 'مرحبا'});
      expect(result.reply, 'عثرت على مطعم');
      expect(result.services, hasLength(1));
      expect(result.services.single.slug, 'ali');
    },
  );

  test('deletes a conversation over DELETE', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم حذف المحادثة',
      'data': null,
    });
    final source = DalilConversationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    await source.deleteConversation(2);

    expect(adapter.captured?.method, 'DELETE');
    expect(adapter.captured?.path, '${ApiConstants.chatConversationsPath}/2');
  });
}
