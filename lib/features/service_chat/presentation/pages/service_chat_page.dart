import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../domain/entities/service_chat_message.dart';
import '../../domain/usecases/get_service_chat_messages.dart';
import '../../domain/usecases/send_service_chat_message.dart';
import '../cubit/service_chat_cubit.dart';

/// The payload the service-chat route carries: the room id, the service name
/// shown in its title, and the service slug used to open its profile.
class ServiceChatRouteArgs {
  const ServiceChatRouteArgs({required this.id, required this.title, this.slug});

  final int id;
  final String title;
  final String? slug;
}

/// One service chat room: the lines with the service, newest at the bottom, and
/// the field that sends a new one.
class ServiceChatPage extends StatelessWidget {
  const ServiceChatPage({
    super.key,
    required this.conversationId,
    required this.title,
    this.slug,
  });

  final int conversationId;
  final String title;

  /// The service's profile, opened when the name is pressed.
  final String? slug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) => ServiceChatCubit(
        getMessages: getIt<GetServiceChatMessages>(),
        sendMessage: getIt<SendServiceChatMessage>(),
        conversationId: conversationId,
      )..load(),
      child: Scaffold(
        appBar: AppBar(
          title: _Title(
            title: title,
            slug: slug,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ServiceChatCubit, ServiceChatState>(
                builder: (context, state) => switch (state.status) {
                  ServiceChatStatus.initial || ServiceChatStatus.loading =>
                    const Center(child: CircularProgressIndicator()),
                  ServiceChatStatus.failure => _ChatMessage(
                    icon: AppIcons.cloud_off_rounded,
                    message: l10n.serviceChatError,
                    action: FilledButton.icon(
                      onPressed: () =>
                          context.read<ServiceChatCubit>().load(),
                      icon: const Icon(AppIcons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                  ),
                  ServiceChatStatus.ready => state.messages.isEmpty
                      ? _ChatMessage(
                          icon: AppIcons.chat_bubble_outline_rounded,
                          message: l10n.serviceChatEmpty,
                        )
                      : _MessageList(messages: state.messages),
                },
              ),
            ),
            const _Composer(),
          ],
        ),
      ),
    );
  }
}

/// The service name in the app bar; pressing it opens the service profile.
class _Title extends StatelessWidget {
  const _Title({required this.title, this.slug});

  final String title;
  final String? slug;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (slug == null || slug!.isEmpty) return text;
    return InkWell(
      onTap: () => context.push('/service/$slug'),
      child: text,
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages});

  final List<ServiceChatMessage> messages;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: messages.length,
      itemBuilder: (context, index) => _Bubble(message: messages[index]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ServiceChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mine = message.isMine;
    final locale = Localizations.localeOf(context).languageCode;
    final time = DateFormat.Hm(locale).format(message.createdAt.toLocal());

    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: mine ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(16),
            topEnd: const Radius.circular(16),
            bottomStart: Radius.circular(mine ? 16 : 4),
            bottomEnd: Radius.circular(mine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: mine ? scheme.onPrimary : scheme.onSurface,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                time,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: mine
                      ? scheme.onPrimary.withValues(alpha: 0.75)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    context.read<ServiceChatCubit>().send(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sending = context.watch<ServiceChatCubit>().state.isSending;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('service-chat-input'),
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(hintText: l10n.chatHint),
              ),
            ),
            const SizedBox(width: 8),
            PressableScale(
              child: IconButton.filled(
                key: const ValueKey('service-chat-send'),
                onPressed: sending ? null : _send,
                icon: sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(AppIcons.send_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage extends StatelessWidget {
  const _ChatMessage({required this.icon, required this.message, this.action});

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
