import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/story.dart';
import '../cubit/story_feed_cubit.dart';
import '../story_counts.dart';
import '../story_labels.dart';
import '../story_posters.dart';
import 'story_avatar.dart';

/// The stories services posted, as the horizontal strip on the home feed.
///
/// One card stands for one service: its avatar wears a ring cut into as many
/// arcs as the service has stories, grey where a story was already watched and
/// green where it was not. The card itself wears the newest story's picture.
class StoryStrip extends StatelessWidget {
  const StoryStrip({
    super.key,
    required this.status,
    required this.stories,
    required this.viewedIds,
    required this.onStoryTap,
  });

  final StoryFeedStatus status;

  /// The feed as it was fetched; the newest first.
  final List<Story> stories;

  /// Keys of already-watched stories; their arcs are shown in grey instead of
  /// green. Server-side seen state counts too, so a story the listing marks as
  /// read does not need watching again to grey out.
  final Set<String> viewedIds;

  /// Called with the index in [stories] of the newest story of the card tapped.
  final void Function(int index) onStoryTap;

  static const cardWidth = 112.0;
  static const cardHeight = 168.0;

  @override
  Widget build(BuildContext context) {
    if (status == StoryFeedStatus.initial || status == StoryFeedStatus.loading) {
      return const _StripShimmer();
    }
    if (status != StoryFeedStatus.ready || stories.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final groups = _groupByService(stories);
    final locale = Localizations.localeOf(context).languageCode;

    // The feed may carry only a service's newest story; its ring is still cut
    // for the whole archive, so ask how many it has before it is opened.
    for (var index = 0; index < groups.length && index < 6; index++) {
      final serviceId = groups[index].lead.service?.id;
      if (serviceId == null ||
          StoryPosterCache.instance.countOf(serviceId) != null) {
        continue;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        StoryCountProbe.instance.probe(serviceId, locale);
      });
    }

    return ListenableBuilder(
      listenable: StoryPosterCache.instance,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
            child: Text(
              l10n.storiesTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(
            height: cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: groups.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final group = groups[index];
                final cover = _coverFor(group);
                final seen = [
                  for (final story in group.stories)
                    story.isSeen || viewedIds.contains(story.seenKey),
                ];
                // The archive, when it was seen, knows more stories than the
                // feed carried; the ring is cut for all of them.
                final serviceId = group.lead.service?.id;
                final known = serviceId == null
                    ? 0
                    : StoryPosterCache.instance.countOf(serviceId) ?? 0;
                final total = math.max(seen.length, known);
                // A service the reader opened is read as a whole: every arc
                // turns grey, not only the one story the feed happened to show.
                final watched = seen.any((value) => value);
                return _StoryCard(
                  group: group,
                  coverUrl: cover.url,
                  poster: cover.bytes,
                  viewed: [
                    for (var arc = 0; arc < total; arc++)
                      watched || (arc < seen.length && seen[arc]),
                  ],
                  onTap: () => onStoryTap(group.index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Where a card takes its cover from: the first story of the service that has a
/// picture, or the first frame kept for one of its clips.
({String? url, Uint8List? bytes}) _coverFor(_StoryGroup group) {
  for (final story in group.stories) {
    final frame = StoryPosterCache.instance.frameOf(story.id);
    if (frame != null) return (url: null, bytes: frame);
    final url = story.imageUrl;
    if (url != null && url.isNotEmpty) return (url: url, bytes: null);
  }
  return (url: null, bytes: null);
}

/// One service's stories, in the order the feed gave them, and where its first
/// story sits in that feed.
class _StoryGroup {
  _StoryGroup({required this.stories, required this.index});

  final List<Story> stories;
  final int index;

  Story get lead => stories.first;
}

/// Gathers the stories of one service into one card. Stories that name no
/// service keep a card of their own, in feed order.
List<_StoryGroup> _groupByService(List<Story> stories) {
  final groups = <_StoryGroup>[];
  final slotOf = <int, int>{};
  for (var i = 0; i < stories.length; i++) {
    final story = stories[i];
    final serviceId = story.service?.id;
    if (serviceId == null) {
      groups.add(_StoryGroup(stories: [story], index: i));
      continue;
    }
    final slot = slotOf[serviceId];
    if (slot == null) {
      slotOf[serviceId] = groups.length;
      groups.add(_StoryGroup(stories: [story], index: i));
    } else {
      groups[slot].stories.add(story);
    }
  }
  return groups;
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.group,
    required this.coverUrl,
    required this.poster,
    required this.viewed,
    required this.onTap,
  });

  final _StoryGroup group;

  /// The card's picture: the first story of the service that has one, or the
  /// first frame kept from one of its clips.
  final String? coverUrl;
  final Uint8List? poster;

  /// One flag per story of the service, in the same order.
  final List<bool> viewed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final story = group.lead;
    final imageUrl = coverUrl;
    final frame = poster;

    final card = SizedBox(
      width: StoryStrip.cardWidth,
      height: StoryStrip.cardHeight,
      child: Material(
        key: ValueKey('story-card-${story.id}'),
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.brand, AppTheme.brandDeep],
                  ),
                ),
                child: Center(
                  child: Icon(
                    storyTypeIcon(story.type),
                    size: 42,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
              ),
              if (imageUrl != null && imageUrl.isNotEmpty)
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const SizedBox.shrink(),
                )
              else if (frame != null)
                // A clip's first frame stands in for the picture it has none
                // of, once the reader has opened it a first time.
                Image.memory(
                  frame,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),

              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.55, 1.0],
                    colors: [
                      const Color(0x00000000),
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 10,
                child: Text(
                  storyCaptionFor(story, l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),

              // Top-left avatar inside the ring cut per story.
              Positioned(
                top: 8,
                left: 8,
                child: StoryRing(
                  key: ValueKey('story-ring-${story.id}'),
                  viewed: viewed,
                  child: StoryAvatar(
                    service: story.service,
                    size: 44,
                    fallbackIcon: storyTypeIcon(story.type),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    child: Text(
                      storyTypeName(l10n, story.type),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return card;
  }
}

/// The avatar ring of a service: one arc per story it has, grey where the
/// story was already watched and green where it was not.
class StoryRing extends StatelessWidget {
  const StoryRing({
    super.key,
    required this.viewed,
    required this.child,
    this.size = 52,
    this.strokeWidth = 3,
  });

  static const activeColor = Color(0xFF2F63BC);
  static const viewedColor = Color(0xFFBDBDBD);

  final List<bool> viewed;
  final Widget child;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StoryRingPainter(
              viewed: viewed,
              strokeWidth: strokeWidth,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(strokeWidth + 1),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _StoryRingPainter extends CustomPainter {
  const _StoryRingPainter({required this.viewed, required this.strokeWidth});

  final List<bool> viewed;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final count = viewed.isEmpty ? 1 : viewed.length;
    // A gap between arcs, so a service with several stories reads as several
    // segments rather than one continuous ring.
    final gap = count > 1 ? 0.32 : 0.0;
    final sweep = (2 * math.pi / count) - gap;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    for (var i = 0; i < count; i++) {
      paint.color = viewed.length > i && viewed[i]
          ? StoryRing.viewedColor
          : StoryRing.activeColor;
      final start = -math.pi / 2 + i * (2 * math.pi / count) + gap / 2;
      canvas.drawArc(rect, start, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_StoryRingPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth ||
      !listEquals(oldDelegate.viewed, viewed);
}

class _StripShimmer extends StatelessWidget {
  const _StripShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
          child: ShimmerBox(width: 120, height: 18, borderRadius: 9),
        ),
        SizedBox(
          height: StoryStrip.cardHeight,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                const ShimmerBox(
                  width: StoryStrip.cardWidth,
                  height: StoryStrip.cardHeight,
                  borderRadius: 20,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
