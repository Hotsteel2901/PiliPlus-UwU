import 'package:PiliPlus/models_new/video/video_detail/episode.dart';
import 'package:PiliPlus/models_new/video/video_detail/page.dart';

extension DownloadParts on EpisodeItem {
  List<Part> get downloadParts {
    final parts = pages;
    if (parts != null && parts.isNotEmpty) return parts;
    return [?page];
  }

  // The episode CID can be the first part's CID. Check each part instead.
  bool enqueueParts({
    required bool all,
    required Set<int> cached,
    required bool Function(Part) enqueue,
  }) {
    final parts = downloadParts;
    if (!all && parts.length > 1) return false;
    var added = false;
    for (final (index, part) in parts.indexed) {
      final cid = part.cid;
      if (cid == null || cached.contains(cid)) continue;
      // PageInfo requires a one-based page number even for a lone page.
      part.page ??= index + 1;
      if (enqueue(part)) added = true;
    }
    return added;
  }
}
