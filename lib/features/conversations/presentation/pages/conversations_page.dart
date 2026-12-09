import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/usecases/delete_conversation.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/start_conversation.dart';
import '../cubit/conversations_cubit.dart';
import '../widgets/assistant_logo.dart';

/// Every chat with the assistant, newest first, with the button that opens a
/// fresh one.
class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.select<TokenCubit, bool>(
      (cubit) => cubit.state != null,
    );

    return BlocProvider(
      create: (_) {
        final cubit = ConversationsCubit(
          getIt<StartConversation>(),
          getIt<GetConversations>(),
          getIt<DeleteConversation>(),
        );
        // A stranger has no chats to read; the page asks them to sign in first
        // and loads the list once the account is there.
        if (signedIn) cubit.load();
        return cubit;
      },
      // A context below the provider so the FAB can read the cubit it created.
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(l10n.conversationsTitle)),
          floatingActionButton: signedIn
              ? PressableScale(
                  child: FloatingActionButton(
                    key: const ValueKey('conversations-new'),
                    tooltip: l10n.newConversation,
                    onPressed: () => _start(context),
                    child: const Icon(AppIcons.add_rounded),
                  ),
                )
              : null,
          body: BlocListener<TokenCubit, String?>(
            // Signing in from this page replaces the gate with the list.
            listenWhen: (previous, current) => current != previous,
            listener: (context, token) {
              if (token != null) context.read<ConversationsCubit>().retry();
            },
            child: CenteredContent(
              child: PullToRefresh(
                onRefresh: () => signedIn
                    ? context.read<ConversationsCubit>().retry()
                    : Future<void>.value(),
                child: signedIn
                    ? BlocBuilder<ConversationsCubit, ConversationsState>(
                        builder: (context, state) => switch (state.status) {
                          ConversationsStatus.initial ||
                          ConversationsStatus.loading => const _Shimmer(),
                          ConversationsStatus.failure => FillViewport(
                            child: _Message(
                              icon: AppIcons.cloud_off_rounded,
                              message: l10n.conversationsError,
                              action: FilledButton.icon(
                                key: const ValueKey('conversations-retry'),
                                onPressed: () =>
                                    context.read<ConversationsCubit>().retry(),
                                icon: const Icon(AppIcons.refresh_rounded),
                                label: Text(l10n.retry),
                              ),
                            ),
                          ),
                          ConversationsStatus.ready =>
                            state.conversations.isEmpty
                                ? FillViewport(
                                    child: _Message(
                                      icon: AppIcons.forum_rounded,
                                      message: l10n.conversationsEmpty,
                                    ),
                                  )
                                : ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    itemCount: state.conversations.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final conversation =
                                          state.conversations[index];
                                      return _ConversationCard(
                                        conversation: conversation,
                                        onDelete: () => _confirmDelete(
                                          context,
                                          conversation,
                                        ),
                                      );
                                    },
                                  ),
                        },
                      )
                    : FillViewport(
                        child: _Message(
                          icon: AppIcons.lock_outline_rounded,
                          message: l10n.conversationsNeedLogin,
                          action: FilledButton.icon(
                            key: const ValueKey('conversations-login'),
                            onPressed: () => context.push('/login'),
                            icon: const Icon(AppIcons.login_rounded),
                            label: Text(l10n.signIn),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _start(BuildContext context) async {
    final cubit = context.read<ConversationsCubit>();
    final id = await cubit.start();
    if (id == null || !context.mounted) return;
    context.push('/chat/conversations/$id');
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Conversation conversation,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteConversationTitle),
        content: Text(l10n.deleteConversationBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('conversation-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ConversationsCubit>().delete(conversation.id);
    }
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.conversation, required this.onDelete});

  final Conversation conversation;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = conversation.title.isEmpty
        ? l10n.conversationsTitle
        : conversation.title;
    final preview = conversation.lastMessage;
    final createdAt = conversation.lastMessageAt;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/chat/conversations/${conversation.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const AssistantLogo(size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (preview != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        preview.replaceAll('\n', ' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (createdAt != null)
                    Text(
                      DateFormat.Hm(
                        Localizations.localeOf(context).languageCode,
                      ).format(createdAt.toLocal()),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (conversation.messagesCount > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${conversation.messagesCount}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 4),
              IconButton(
                key: ValueKey('conversation-delete-${conversation.id}'),
                tooltip: AppLocalizations.of(context).delete,
                icon: Icon(AppIcons.delete_outline_rounded, size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: scheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  const _Shimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, _) => const ShimmerBox(height: 74, borderRadius: 12),
    );
  }
}
