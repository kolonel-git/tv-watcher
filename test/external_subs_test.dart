import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tv_watcher/tracks/external_subs.dart';

ExternalSub? m(String video, String sub) =>
    matchSubtitleName(videoBase: video, path: '/x/$sub');

void main() {
  group('matchSubtitleName', () {
    const v = 'Show.S01E01.1080p';

    test('exact name, no language', () {
      final s = m(v, 'Show.S01E01.1080p.srt')!;
      expect(s.language, isNull);
      expect(s.title, isNull);
    });
    test('language suffix', () {
      expect(m(v, 'Show.S01E01.1080p.en.srt')!.language, 'en');
      expect(m(v, 'Show.S01E01.1080p.eng.srt')!.language, 'en');
      expect(m(v, 'Show.S01E01.1080p.English.srt')!.language, 'en');
      expect(m(v, 'Show.S01E01.1080p.jpn.ass')!.language, 'ja');
    });
    test('flags become the title', () {
      final s = m(v, 'Show.S01E01.1080p.en.forced.srt')!;
      expect(s.language, 'en');
      expect(s.title, 'Forced');
      expect(m(v, 'Show.S01E01.1080p.en.sdh.srt')!.title, 'SDH');
    });
    test('separators and brackets', () {
      expect(m(v, 'Show.S01E01.1080p_fr.srt')!.language, 'fr');
      expect(m(v, 'Show.S01E01.1080p [German].srt')!.language, 'de');
    });
    test('another episode does not match', () {
      expect(m(v, 'Show.S01E02.1080p.en.srt'), isNull);
      expect(m('Show S01E1', 'Show S01E10.srt'), isNull);
    });
    test('non-subtitle files are ignored', () {
      expect(m(v, 'Show.S01E01.1080p.nfo'), isNull);
      expect(m(v, 'Show.S01E01.1080p.mkv'), isNull);
    });
    test('case-insensitive', () {
      expect(m('show s01e01', 'SHOW S01E01.EN.SRT')!.language, 'en');
    });
  });

  group('matchSubtitleEpisode', () {
    final key = episodeKeyOf('/tv/Show/Season 1/Show.S01E01.1080p.WEB.mkv')!;
    ExternalSub? e(String rel) =>
        matchSubtitleEpisode(videoKey: key, path: '/tv/Show/Season 1/$rel');

    test('same episode, different naming', () {
      expect(e('Show - 1x01 - Pilot.en.srt')!.language, 'en');
      expect(e('show_s01e01_eng.srt')!.language, 'en');
      expect(e('S01E01.srt'), isNotNull);
      expect(e('Show.S01E01.720p.HDTV.srt')!.language, isNull);
    });
    test('language only read from the end, so titles are not languages', () {
      expect(e('Show - S01E01 - It Begins.srt')!.language, isNull);
      expect(e('Show - S01E01 - It Begins.fr.forced.srt')!.language, 'fr');
      expect(e('Show - S01E01 - It Begins.fr.forced.srt')!.title, 'Forced');
    });
    test('other episodes, seasons and non-subtitles do not match', () {
      expect(e('Show - 1x02.en.srt'), isNull);
      expect(e('Show.S02E01.en.srt'), isNull);
      expect(e('Show.S01E10.en.srt'), isNull);
      expect(e('Show - 1x01.nfo'), isNull);
      expect(e('notes.srt'), isNull);
    });
    test('Episode N names use the season folder', () {
      final k = episodeKeyOf('/tv/Show/Season 2/Episode 3.mkv')!;
      expect(
        matchSubtitleEpisode(
          videoKey: k,
          path: '/tv/Show/Season 2/Show S02E03.en.srt',
        ),
        isNotNull,
      );
    });
  });

  test('loose names inside Subs/<video>/', () {
    expect(matchLooseSubtitleName('/x/2_English.srt')!.language, 'en');
    expect(matchLooseSubtitleName('/x/Spanish.srt')!.language, 'es');
    expect(matchLooseSubtitleName('/x/readme.txt'), isNull);
  });

  group('findExternalSubtitles (real folder, read-only)', () {
    late Directory tmp;
    setUp(() async => tmp = await Directory.systemTemp.createTemp('tvw_subs_'));
    tearDown(() => tmp.delete(recursive: true));

    Future<void> touch(String rel) async {
      final f = File(p.join(tmp.path, rel));
      await f.create(recursive: true);
      await f.writeAsString('1\n00:00:01,000 --> 00:00:02,000\nhi\n');
    }

    test(
      'finds beside-the-video, Subs folder and Subs/<name> folder',
      () async {
        await touch('Show.S01E01.mkv');
        await touch('Show.S01E01.en.srt');
        await touch('Show.S01E01.fr.srt');
        await touch('Show.S01E02.en.srt'); // other episode
        await touch('Subs/Show.S01E01.de.srt');
        await touch('Subs/Show.S01E01/3_Spanish.srt');
        await touch('Subs/Show.S01E02/2_English.srt'); // other episode
        await touch('notes.txt');

        final subs = await findExternalSubtitles(
          p.join(tmp.path, 'Show.S01E01.mkv'),
        );
        expect(subs.map((s) => s.language).toSet(), {'en', 'fr', 'de', 'es'});
        expect(subs.length, 4);
      },
    );

    test('finds differently named subtitles for the same episode', () async {
      await touch('Show/Season 1/Show.S01E01.1080p.WEB.mkv');
      await touch('Show/Season 1/Show - 1x01 - Pilot.en.srt');
      await touch('Show/Season 1/Show - 1x02 - Second.en.srt'); // other ep
      await touch('Show/Season 1/Subs/Show S01E01.es.srt');
      await touch('Show/Season 1/Subs/Show.S01E01.720p/2_French.srt');
      await touch('Show/Season 1/Subs/Show.S01E02.720p/2_French.srt');

      final subs = await findExternalSubtitles(
        p.join(tmp.path, 'Show', 'Season 1', 'Show.S01E01.1080p.WEB.mkv'),
      );
      expect(subs.map((s) => s.language).toList(), ['en', 'es', 'fr']);
    });

    test('does not modify or create files', () async {
      await touch('A.mkv');
      await touch('A.en.srt');
      final before = tmp.listSync(recursive: true).map((e) => e.path).toList()
        ..sort();
      await findExternalSubtitles(p.join(tmp.path, 'A.mkv'));
      final after = tmp.listSync(recursive: true).map((e) => e.path).toList()
        ..sort();
      expect(after, before);
    });

    test('missing folder gives empty list', () async {
      expect(
        await findExternalSubtitles(p.join(tmp.path, 'nope', 'x.mkv')),
        isEmpty,
      );
    });
  });
}
