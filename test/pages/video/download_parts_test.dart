import 'package:PiliPlus/models_new/video/video_detail/episode.dart';
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/pages/video/download_panel/parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'cache all continues past a cached episode CID and skips duplicates',
    () {
      final episode = EpisodeItem(
        cid: 1,
        pages: [
          Part(cid: 1),
          Part(),
          Part(cid: 2),
          Part(cid: 2),
          Part(cid: 3),
        ],
      );
      final cached = {1};
      final queued = <int>[];
      bool run(bool all) => episode.enqueueParts(
        all: all,
        cached: cached,
        enqueue: (part) {
          queued.add(part.cid!);
          return cached.add(part.cid!);
        },
      );
      expect(run(false), isFalse);
      expect(queued, isEmpty);
      expect(run(true), isTrue);
      expect(run(true), isFalse);
      expect(queued, [2, 3]);
    },
  );

  test(
    'empty lists fall back to a single page without requiring a parent CID',
    () {
      final episode = EpisodeItem();
      final cached = <int>{};
      bool run() => episode.enqueueParts(
        all: false,
        cached: cached,
        enqueue: (part) => cached.add(part.cid!),
      );
      expect(run(), isFalse);
      episode
        ..pages = []
        ..page = Part(cid: 7);
      expect(run(), isTrue);
      expect(cached, {7});
      expect(episode.page?.page, 1);
    },
  );
}
