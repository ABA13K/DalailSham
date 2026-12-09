import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:dali_alsham/core/settings/presentation/token_cubit.dart';
import 'package:dali_alsham/core/theme/app_theme.dart';
import 'package:dali_alsham/di/injection.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:v_story_viewer/v_story_viewer.dart';

import '../../../places/presentation/cubit/stories_seen_cubit.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/record_story_view.dart';
import '../../domain/usecases/vote_story_poll.dart';
import '../story_posters.dart';
import 'service_story_list_page.dart';

/// Payload for opening the service-story viewer at a specific story.
class ServiceStoriesArgs {
  const ServiceStoriesArgs({required this.stories, this.initialIndex = 0});

  final List<Story> stories;
  final int initialIndex;
}

/// The stories one service posted, played by the shared story viewer.
class ServiceStoriesPage extends StatefulWidget {
  const ServiceStoriesPage({
    super.key,
    required this.stories,
    this.initialIndex = 0,
  });

  final List<Story> stories;
  final int initialIndex;

  @override
  State<ServiceStoriesPage> createState() => _ServiceStoriesPageState();
}

class _ServiceStoriesPageState extends State<ServiceStoriesPage> {
  late final List<Story> _stories;
  VStoryGroup? _group;

  /// What each item of the viewer stands for in the app's own model.
  final Map<VStoryItem, Story> _storiesOf = {};

  /// Stories this visit already told the server about.
  final Set<int> _viewsSent = {};

  @override
  void initState() {
    super.initState();
    final all = widget.stories;
    final start = all.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, all.length - 1);
    // The tapped story opens first, then the rest of the set after it.
    _stories = [...all.sublist(start), ...all.sublist(0, start)];
    final service = all.isEmpty ? null : all.first.service;

    if (service != null) {
      // The strip's ring is cut for the whole archive, which this visit knows.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        StoryPosterCache.instance.saveCount(service.id, all.length);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_group != null) return;
    final l10n = AppLocalizations.of(context);
    final service = _stories.isEmpty ? null : _stories.first.service;
    final name = (service?.name.trim().isNotEmpty ?? false)
        ? service!.name
        : l10n.storiesTitle;
    _group = VStoryGroup(
      user: VStoryUser(
        id: '${service?.id ?? 0}',
        name: name,
        imageUrl: service?.imageUrl ?? '',
      ),
      stories: [for (final story in _stories) _itemFor(story)],
    );

    // Opening the service's stories reads them: the strip's ring for it turns
    // grey whole, even for a clip the server no longer has.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final item in _group!.stories) {
        _viewed(item);
      }
    });
  }

  VStoryItem _itemFor(Story story) {
    final createdAt = DateTime.now();
    final VStoryItem item = switch (story.type) {
      StoryType.image => VImageStory(
        url: story.imageUrl ?? '',
        caption: story.caption,
        duration: const Duration(seconds: 5),
        createdAt: createdAt,
        isSeen: story.isSeen,
      ),
      StoryType.video => VVideoStory(
        url: story.videoUrl ?? '',
        caption: story.caption,
        createdAt: createdAt,
        isSeen: story.isSeen,
      ),
      StoryType.poll => VCustomStory(
        createdAt: createdAt,
        isSeen: story.isSeen,
        // The poll is an overlay: the viewer's navigation layer sits above the
        // content, so a vote tapped in the content would also move the story
        // on. The overlay sits above that layer instead.
        contentBuilder: (context, paused, muted, onLoaded, onError) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => onLoaded(const Duration(seconds: 5)),
          );
          return const SizedBox.expand();
        },
        overlayBuilder: (context) =>
            Positioned.fill(child: _PollStoryView(story: story)),
      ),
    };
    _storiesOf[item] = story;
    return item;
  }

  void _viewed(VStoryItem item) {
    final story = _storiesOf[item];
    if (story == null) return;
    context.read<StoriesSeenCubit>().markViewed(story.seenKey);
    _recordView(story);
  }

  /// Says of this story that the signed-in reader watched it. A reader who is
  /// not signed in has nothing to say, and one story is said once a visit.
  void _recordView(Story story) {
    if (!_viewsSent.add(story.id)) return;
    if (context.read<TokenCubit>().state == null) return;
    getIt<RecordStoryView>()(
      StoryViewParams(
        storyId: story.id,
        locale: Localizations.localeOf(context).languageCode,
      ),
    );
  }

  void _openArchive(VStoryItem item) {
    final service = _storiesOf[item]?.service;
    if (service == null || !mounted) return;
    context.push(
      '/service-stories/list',
      extra: ServiceStoryListArgs(
        serviceId: service.id,
        serviceName: service.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return VStoryViewer(
      storyGroups: [_group!],
      config: VStoryConfig(
        showReplyField: false,
        showEmojiButton: false,
        showMenuButton: false,
        showBackButton: false,
        hideStatusBar: true,
        enableCaching: true,
        // A media file the server no longer has is not worth three retries:
        // the reader can move on with a tap.
        maxRetries: 1,
        unseenGradient: const [
          Color(0xFF1E458B),
          Color(0xFF2F63BC),
        ],
        seenColor: const Color(0xFFBDBDBD),
        progressColor: Colors.white,
        progressBackgroundColor: Colors.white.withValues(alpha: 0.3),
        texts: VStoryTexts(closeLabel: l10n.storiesClose),
      ),
      onLoad: (group, item) => _viewed(item),
      onStoryViewed: (group, item) => _viewed(item),
      onClose: (group, item) => Navigator.of(context).maybePop(),
      onComplete: (group, item) => Navigator.of(context).maybePop(),
      onUserTap: (group, item) async {
        _openArchive(item);
        return true;
      },
    );
  }
}

/// A poll on its own slide: the question, its answers and the share each took,
/// with the reader's vote going to the endpoint.
class _PollStoryView extends StatefulWidget {
  const _PollStoryView({required this.story});

  final Story story;

  @override
  State<_PollStoryView> createState() => _PollStoryViewState();
}

class _PollStoryViewState extends State<_PollStoryView> {
  late StoryPoll _poll = widget.story.poll!;
  bool _sending = false;

  Future<void> _vote(int optionId) async {
    if (_sending || _poll.myVoteOptionId != null) return;
    final l10n = AppLocalizations.of(context);
    if (context.read<TokenCubit>().state == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.favoritesNeedLogin),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() => _sending = true);
    final outcome = await getIt<VoteStoryPoll>()(
      StoryPollVoteParams(
        storyId: widget.story.id,
        optionId: optionId,
        locale: Localizations.localeOf(context).languageCode,
      ),
    );
    if (!mounted) return;

    outcome.fold(
      (_) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.storyVoteFailed),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
      },
      (_) => setState(() {
        _sending = false;
        _poll = _poll.withVote(optionId);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final caption = widget.story.caption;
    // A guest never answers a poll, so they see the tally instead of the
    // choices; a signed-in reader who already answered sees it too.
    final signedIn = context.watch<TokenCubit>().state != null;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.brand, AppTheme.brandDeep],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PollCard(
                  poll: _poll,
                  canVote: signedIn && _poll.myVoteOptionId == null,
                  sending: _sending,
                  onVote: _vote,
                ),
                if (caption != null && caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(color: Colors.black26, blurRadius: 6),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The poll as the listing hands it over: the question, every answer on offer
/// and the share of the votes each took. A signed-in reader picks one; the
/// tally is what everybody else sees.
class _PollCard extends StatelessWidget {
  const _PollCard({
    required this.poll,
    required this.canVote,
    required this.sending,
    required this.onVote,
  });

  final StoryPoll poll;
  final bool canVote;
  final bool sending;
  final ValueChanged<int> onVote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    // One answer at a time, and none while the last one is still on its way.
    final tappable = canVote && !sending;

    return Container(
      key: ValueKey('story-poll-${poll.id}'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poll.question,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          if (canVote)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  if (sending)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Icon(
                      AppIcons.how_to_vote_rounded,
                      size: 15,
                      color: Colors.white70,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.storyVoteHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          for (final option in poll.options) ...[
            _PollOptionRow(
              option: option,
              poll: poll,
              showTally: !canVote,
              isMyVote: option.id == poll.myVoteOptionId,
              onTap: tappable ? () => onVote(option.id) : null,
            ),
            const SizedBox(height: 8),
          ],
          if (poll.totalVotes > 0)
            Row(
              children: [
                const Icon(AppIcons.groups_rounded, size: 15, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  '${poll.totalVotes}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            )
          else
            Text(
              l10n.storyNoVotes,
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            ),
        ],
      ),
    );
  }
}

class _PollOptionRow extends StatelessWidget {
  const _PollOptionRow({
    required this.option,
    required this.poll,
    required this.showTally,
    required this.isMyVote,
    required this.onTap,
  });

  final StoryPollOption option;
  final StoryPoll poll;

  /// Whether the row carries its share of the votes. A reader who still has an
  /// answer to give sees the choices, not the counts.
  final bool showTally;

  /// Whether this reader's own answer is the one on this row.
  final bool isMyVote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = poll.shareOf(option);

    return ClipRRect(
      key: ValueKey('story-poll-option-${option.id}'),
      borderRadius: BorderRadius.circular(12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Semantics(
          button: onTap != null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: isMyVote
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.24),
              ),
            ),
            child: Stack(
              children: [
                if (showTally)
                  Positioned.fill(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: share,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      if (isMyVote) ...[
                        const Icon(
                          AppIcons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                      ] else if (!showTally) ...[
                        const Icon(
                          AppIcons.radio_button_unchecked_rounded,
                          size: 16,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          option.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (showTally) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${(share * 100).round()}%',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

