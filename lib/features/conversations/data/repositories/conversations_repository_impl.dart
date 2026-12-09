import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/features/conversations/data/datasources/conversations_remote_datasource.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation.dart';
import 'package:dali_alsham/features/conversations/domain/entities/conversation_messages_page.dart';
import 'package:dali_alsham/features/conversations/domain/entities/send_message_result.dart';
import 'package:dali_alsham/features/conversations/domain/repositories/conversations_repository.dart';

class ConversationsRepositoryImpl implements ConversationsRepository {
  const ConversationsRepositoryImpl(this._remoteDataSource);

  final ConversationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<Conversation>> startConversation() =>
      _run(() => _remoteDataSource.startConversation());

  @override
  Future<Result<List<Conversation>>> getConversations() =>
      _run(() => _remoteDataSource.getConversations());

  @override
  Future<Result<ConversationMessagesPage>> getMessages({
    required int id,
    required int page,
    int perPage = 10,
  }) => _run(
    () => _remoteDataSource.getMessages(id: id, page: page, perPage: perPage),
  );

  @override
  Future<Result<SendMessageResult>> sendMessage({
    required int id,
    required String text,
  }) => _run(() => _remoteDataSource.sendMessage(id: id, text: text));

  @override
  Future<Result<void>> deleteConversation(int id) =>
      _run(() => _remoteDataSource.deleteConversation(id));

  Future<Result<T>> _run<T>(Future<T> Function() request) async {
    try {
      return Success(await request());
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }
}
