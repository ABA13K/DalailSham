import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/vendor_service_chat_conversation.dart';
import '../../domain/usecases/get_vendor_service_chat_conversations.dart';
import '../cubit/vendor_service_chat_conversations_cubit.dart';
import 'vendor_service_chat_page.dart';

/// The vendor's chat threads with readers, newest first.
class VendorServiceChatConversationsPage extends StatelessWidget {
  const VendorServiceChatConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) =>
          VendorServiceChatConversationsCubit(
            getIt<GetVendorServiceChatConversations>(),
          )..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.serviceChatsTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: CenteredContent(
          child: Builder(
            builder: (context) => PullToRefresh(
              onRefresh: () =>
                  context.read<VendorServiceChatConversationsCubit>().load(),
              child: BlocBuilder<
              VendorServiceChatConversationsCubit,
              VendorServiceChatConversationsState
            >(
              builder: (context, state) => switch (state.status) {
                VendorServiceChatConversationsStatus.initial ||
                VendorServiceChatConversationsStatus.loading =>
                  const _Shimmer(),
                VendorServiceChatConversationsStatus.failure => FillViewport(
                  child: _Message(
                    icon: AppIcons.cloud_off_rounded,
                    message: l10n.serviceChatError,
                    action: FilledButton.icon(
                      onPressed: () => context
                          .read<VendorServiceChatConversationsCubit>()
                          .load(),
                      icon: const Icon(AppIcons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                  ),
                ),
                VendorServiceChatConversationsStatus.ready =>
                  state.conversations.isEmpty
                      ? FillViewport(
                          child: _Message(
                            icon: AppIcons.forum_rounded,
                            message: l10n.serviceChatEmpty,
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount:
                              state.conversations.length +
                              (state.hasMore ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            if (index >= state.conversations.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: FilledButton.tonal(
                                  onPressed: state.isLoadingMore
                                      ? null
                                      : () => context
                                            .read<
                                              VendorServiceChatConversationsCubit
                                            >()
                                            .loadMore(),
                                  child: state.isLoadingMore
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.loadMore),
                                ),
                              );
                            }
                            return _ConversationCard(
                              conversation: state.conversations[index],
                            );
                          },
                        ),
              },
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.conversation});

  final VendorServiceChatConversation conversation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final time = conversation.lastMessageAt == null
        ? null
        : DateFormat.Hm(locale).format(conversation.lastMessageAt!.toLocal());

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(
          '/vendor/service-chat/${conversation.id}',
          extra: VendorServiceChatRouteArgs(
            id: conversation.id,
            userName: conversation.userName,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _Avatar(name: conversation.userName, imageUrl: conversation.userAvatar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (conversation.lastMessage != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        conversation.lastMessage!,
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
              if (time != null)
                Text(
                  time,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (conversation.unreadCount > 0) ...[
                const SizedBox(width: 8),
                Badge(
                  label: Text('${conversation.unreadCount}'),
                  backgroundColor: scheme.primary,
                ),
              ],
              const SizedBox(width: 4),
              const Icon(AppIcons.chevron_right_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// The customer's avatar, or their initial on a brand tile when they have none.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 44,
        height: 44,
        child: imageUrl == null
            ? ColoredBox(
                color: scheme.primaryContainer,
                child: Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: scheme.primaryContainer,
                  child: Center(
                    child: Text(
                      initial,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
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
            Icon(icon, size: 56, color: scheme.outline),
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
      itemBuilder: (_, _) => const ShimmerBox(height: 72, borderRadius: 12),
    );
  }
}
