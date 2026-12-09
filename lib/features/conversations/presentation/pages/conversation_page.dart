import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../di/injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../services/domain/entities/service_summary.dart';
import '../../../services/presentation/open_service_profile.dart';
import '../../domain/entities/conversation_message.dart';
import '../../domain/entities/embedded_service.dart';
import '../../domain/usecases/get_conversation_messages.dart';
import '../../domain/usecases/send_conversation_message.dart';
import '../speech_locale.dart';
import '../cubit/conversation_cubit.dart';
import '../widgets/assistant_logo.dart';

/// One chat with the assistant: its messages, the services it recommends, and
/// the box that sends the next message.
class ConversationPage extends StatelessWidget {
  const ConversationPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => ConversationCubit(
        getIt<GetConversationMessages>(),
        getIt<SendConversationMessage>(),
      )..load(id),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.conversationsTitle)),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: CenteredContent(
                  child: BlocBuilder<ConversationCubit, ConversationState>(
                    builder: (context, state) => switch (state.status) {
                      ConversationStatus.initial ||
                      ConversationStatus.loading => const _ChatShimmer(),
                      ConversationStatus.failure => _ChatMessage(
                        icon: AppIcons.cloud_off_rounded,
                        message: l10n.chatError,
                        action: FilledButton.icon(
                          key: const ValueKey('conversation-retry'),
                          onPressed: () =>
                              context.read<ConversationCubit>().retry(),
                          icon: const Icon(AppIcons.refresh_rounded),
                          label: Text(l10n.retry),
                        ),
                      ),
                      ConversationStatus.ready =>
                        state.messages.isEmpty
                            ? _AssistantWelcome(message: l10n.conversationEmpty)
                            : _MessageList(
                                messages: state.messages,
                                isLoadingMore: state.isLoadingMore,
                                isSending: state.isSending,
                                streamingMessageId: state.streamingMessageId,
                              ),
                    },
                  ),
                ),
              ),
              const _Composer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.messages,
    required this.isLoadingMore,
    required this.isSending,
    required this.streamingMessageId,
  });

  /// Newest first; `reverse: true` puts the latest at the bottom.
  final List<ConversationMessage> messages;
  final bool isLoadingMore;
  final bool isSending;
  final int? streamingMessageId;

  @override
  Widget build(BuildContext context) {
    final lead = isSending ? 1 : 0;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Near the top of a reversed list = the oldest messages already shown.
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 240) {
          context.read<ConversationCubit>().loadMore();
        }
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        itemCount: lead + messages.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (isSending && index == 0) {
            return const _TypingIndicator();
          }
          final messageIndex = index - lead;
          if (messageIndex >= messages.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final message = messages[messageIndex];
          // Only the freshly received reply types itself out.
          final stream = !message.isMine && message.id == streamingMessageId;
          return _Bubble(message: message, stream: stream);
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.stream = false});

  final ConversationMessage message;

  /// Reveals the text word by word instead of showing it all at once.
  final bool stream;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final mine = message.isMine;
    final foreground = mine ? scheme.onPrimary : scheme.onSurface;
    final muted = mine
        ? scheme.onPrimary.withValues(alpha: 0.75)
        : scheme.onSurfaceVariant;
    final time = DateFormat.Hm(locale).format(message.createdAt.toLocal());

    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.82,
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
          if (stream)
            _TypewriterText(
              text: message.content,
              baseStyle: theme.textTheme.bodyMedium?.copyWith(
                color: foreground,
                height: 1.4,
              ),
              boldColor: foreground,
              onDone: () => context.read<ConversationCubit>().streamCompleted(),
            )
          else
            _MarkdownText(
              text: message.content,
              baseStyle: theme.textTheme.bodyMedium?.copyWith(
                color: foreground,
                height: 1.4,
              ),
              boldColor: foreground,
            ),
          if (!stream && message.attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            _Attachments(urls: message.attachments),
          ],
          if (!stream && message.services.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final service in message.services)
              _RecommendedService(service: service, locale: locale),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              time,
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );

    if (mine) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: bubble);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: AssistantLogo(size: 28),
        ),
        const SizedBox(width: 8),
        Flexible(child: bubble),
      ],
    );
  }
}

/// Renders the assistant's plain markdown: `**bold**`, `- ` bullets and line
/// breaks, without pulling in a full markdown package.
class _MarkdownText extends StatelessWidget {
  const _MarkdownText({
    required this.text,
    required this.baseStyle,
    required this.boldColor,
  });

  final String text;
  final TextStyle? baseStyle;
  final Color boldColor;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final rawLine in lines)
          Padding(
            padding: EdgeInsets.only(bottom: rawLine.isEmpty ? 4 : 2),
            child: _line(rawLine),
          ),
      ],
    );
  }

  Widget _line(String rawLine) {
    var line = rawLine.trimRight();
    final isBullet = line.startsWith('- ') || line.startsWith('• ');
    if (isBullet) line = line.substring(2);

    final spans = <TextSpan>[];
    final parts = line.split('**');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(
        TextSpan(
          text: parts[i],
          style: i.isOdd
              ? baseStyle?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: boldColor,
                )
              : baseStyle,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isBullet) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 1, end: 6),
            child: Text('•', style: baseStyle),
          ),
        ],
        Expanded(child: Text.rich(TextSpan(children: spans))),
      ],
    );
  }
}

/// Reveals a message a few characters at a time, so the assistant's answer
/// reads as if it is being typed.
class _TypewriterText extends StatefulWidget {
  const _TypewriterText({
    required this.text,
    required this.baseStyle,
    required this.boldColor,
    this.onDone,
  });

  final String text;
  final TextStyle? baseStyle;
  final Color boldColor;
  final VoidCallback? onDone;

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  Timer? _timer;
  int _visible = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 36), (_) {
      if (!mounted) return;
      setState(() => _visible += 3);
      if (_visible >= widget.text.length) {
        _visible = widget.text.length;
        _timer?.cancel();
        widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final revealed = widget.text.substring(
      0,
      _visible.clamp(0, widget.text.length),
    );
    return _MarkdownText(
      text: revealed,
      baseStyle: widget.baseStyle,
      boldColor: widget.boldColor,
    );
  }
}

/// The bubble shown while the assistant is still answering.
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: AssistantLogo(size: 28),
        ),
        const SizedBox(width: 8),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(16),
              topEnd: Radius.circular(16),
              bottomStart: Radius.circular(4),
              bottomEnd: Radius.circular(16),
            ),
          ),
          child: const _TypingDots(),
        ),
      ],
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> {
  Timer? _timer;
  int _count = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      setState(() => _count = _count % 3 + 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      List.filled(_count, '•').join(),
      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 18),
    );
  }
}

class _Attachments extends StatelessWidget {
  const _Attachments({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final url in urls)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: 120,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}

class _RecommendedService extends StatelessWidget {
  const _RecommendedService({required this.service, required this.locale});

  final EmbeddedService service;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = ServiceSummary(
      id: service.id,
      name: service.nameIn(locale),
      slug: service.slug,
      regionName: service.region,
      categoryName: service.category,
      rating: service.rating,
      reviewsCount: service.reviews,
      imageUrl: service.mainImage,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: service.slug.isEmpty
              ? null
              : () => openServiceProfile(context, summary),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: service.mainImage == null
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  scheme.primary,
                                  scheme.primaryContainer,
                                ],
                              ),
                            ),
                            child: Icon(
                              AppIcons.storefront_rounded,
                              size: 24,
                              color: scheme.onPrimary,
                            ),
                          )
                        : Image.network(
                            service.mainImage!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                              ),
                              child: Icon(
                                AppIcons.broken_image_rounded,
                                size: 24,
                                color: scheme.outline,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (service.region != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          service.region!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (service.rating > 0) ...[
                        const SizedBox(height: 3),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              AppIcons.star_rounded,
                              size: 14,
                              color: Color(0xFFFFB300),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              service.rating.toStringAsFixed(1),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (service.slug.isNotEmpty)
                  Icon(
                    AppIcons.chevron_right_rounded,
                    size: 20,
                    color: scheme.outline,
                  ),
              ],
            ),
          ),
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
  final SpeechToText _speech = SpeechToText();
  bool _listening = false;
  bool _speechAvailable = false;
  List<LocaleName> _locales = const [];

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  @override
  void dispose() {
    _speech.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (mounted) setState(() => _listening = status == 'listening');
        },
        onError: (error) {
          if (mounted) setState(() => _listening = false);
        },
      );
      final locales = available
          ? await _speech.locales()
          : const <LocaleName>[];
      if (!mounted) return;
      setState(() {
        _speechAvailable = available;
        _locales = locales;
      });
    } catch (_) {
      if (mounted) setState(() => _speechAvailable = false);
    }
  }

  /// Picks a recognizer locale matching the app language, or the device default.
  String? _pickLocale(String languageCode) =>
      pickSpeechLocale(supported: _locales, languageCode: languageCode);

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      return;
    }
    // Read before any await so the context is only used while mounted.
    final languageCode = Localizations.localeOf(context).languageCode;
    if (!_speechAvailable) {
      await _initSpeech();
    }
    if (!mounted) return;
    if (!_speechAvailable) {
      _snack(AppLocalizations.of(context).speechUnavailable);
      return;
    }
    if (_locales.isEmpty) {
      try {
        final locales = await _speech.locales();
        if (mounted && locales.isNotEmpty) {
          setState(() => _locales = locales);
        }
      } catch (_) {
        // Keep the explicit Arabic request below.
      }
    }
    if (!mounted) return;
    try {
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenMode: ListenMode.dictation,
          localeId: _pickLocale(languageCode),
        ),
        onResult: _onResult,
      );
      if (mounted) setState(() => _listening = true);
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        _snack(AppLocalizations.of(context).speechError);
      }
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Fills the field as the words are recognised, so the reader watches the
  /// text appear while they speak.
  void _onResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    setState(() {
      _controller.text = result.recognizedWords;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      if (result.finalResult) _listening = false;
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<ConversationCubit>().send(text);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final sending = context.select<ConversationCubit, bool>(
      (cubit) => cubit.state.isSending,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Row(
        children: [
          PressableScale(
            child: IconButton(
              key: const ValueKey('conversation-mic'),
              tooltip: l10n.chatSpeak,
              icon: Icon(
                _listening ? AppIcons.stop_rounded : AppIcons.mic_rounded,
                color: _listening ? scheme.error : null,
              ),
              onPressed: _toggleListening,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              key: const ValueKey('conversation-input'),
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(hintText: l10n.chatHint),
            ),
          ),
          const SizedBox(width: 8),
          PressableScale(
            child: IconButton.filled(
              key: const ValueKey('conversation-send'),
              tooltip: l10n.chatSend,
              onPressed: sending || _controller.text.trim().isEmpty
                  ? null
                  : _send,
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
    );
  }
}

class _AssistantWelcome extends StatelessWidget {
  const _AssistantWelcome({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AssistantLogo(size: 88),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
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

class _ChatShimmer extends StatelessWidget {
  const _ChatShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ShimmerBox(width: 200, height: 48, borderRadius: 16),
        SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ShimmerBox(width: 160, height: 48, borderRadius: 16),
        ),
        SizedBox(height: 8),
        ShimmerBox(width: 220, height: 48, borderRadius: 16),
      ],
    );
  }
}
