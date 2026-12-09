import 'package:flutter/foundation.dart';

/// The first frame of the video stories, kept in memory so a clip can wear a
/// picture in the strip instead of a plain card, and so the viewer has
/// something to show while the decoder is still opening.
///
/// The frames are handed in by the clip's own player; the cache only keeps them
/// for the screens that draw a story before it is opened.
class StoryPosterCache extends ChangeNotifier {
  StoryPosterCache._();

  /// One cache for the app; every strip listens to it.
  static final StoryPosterCache instance = StoryPosterCache._();

  final Map<int, Uint8List> _frames = {};
  final Map<int, int> _counts = {};

  /// The saved frame of story [id], or null when it was never read.
  Uint8List? frameOf(int id) => _frames[id];

  /// How many stories a service has, once the app has seen its archive.
  int? countOf(int serviceId) => _counts[serviceId];

  /// Keeps [frame] for story [id]; the first one saved wins, so a later read
  /// does not redraw the strip for the same picture.
  void save(int id, Uint8List frame) {
    if (frame.isEmpty || _frames.containsKey(id)) return;
    _frames[id] = frame;
    notifyListeners();
  }

  /// Remembers how many stories a service has, so its ring can be cut into
  /// that many arcs even when the feed carries only its newest one.
  void saveCount(int serviceId, int count) {
    if (count <= (_counts[serviceId] ?? 0)) return;
    _counts[serviceId] = count;
    notifyListeners();
  }

  /// Forgets every saved frame, which tests do between cases.
  @visibleForTesting
  void clear() {
    if (_frames.isEmpty && _counts.isEmpty) return;
    _frames.clear();
    _counts.clear();
    notifyListeners();
  }
}
