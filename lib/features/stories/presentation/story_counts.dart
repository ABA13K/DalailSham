import 'package:dali_alsham/di/injection.dart';
import 'package:flutter/foundation.dart';

import '../domain/entities/story_feed.dart';
import '../domain/usecases/get_service_story_feed.dart';
import 'story_posters.dart';

/// Reads how many stories each service has, so the ring in the strip can be cut
/// for all of them before the service has ever been opened.
class StoryCountProbe {
  StoryCountProbe._();

  static final StoryCountProbe instance = StoryCountProbe._();

  /// Services the probe already asked about, so a rebuild does not ask again.
  final _asked = <int>{};

  /// Pages through the archive of [serviceId] (a few pages at most) and keeps
  /// its story count. A service that cannot be read leaves its ring whole.
  Future<void> probe(int serviceId, String locale) async {
    if (StoryPosterCache.instance.countOf(serviceId) != null) return;
    if (!_asked.add(serviceId)) return;

    var counted = 0;
    var page = 1;
    var hasMore = true;
    for (var taken = 0; hasMore && taken < 3; taken++) {
      final result = await getIt<GetServiceStoryFeed>()(
        ServiceStoryFeedParams(
          serviceId: serviceId,
          locale: locale,
          page: page,
          perPage: 50,
        ),
      );
      StoryFeed? feed;
      result.fold((_) {}, (value) => feed = value);
      if (feed == null) break;
      counted += feed!.stories.length;
      hasMore = feed!.hasMore;
      page = feed!.nextPage ?? page + 1;
    }

    if (counted > 0) {
      StoryPosterCache.instance.saveCount(serviceId, counted);
    }
  }

  /// Forgets what was asked, which tests do between cases.
  @visibleForTesting
  void clear() => _asked.clear();
}
