import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tv_watcher/data/database.dart';
import 'package:tv_watcher/library/scanner.dart';

void main() {
  late AppDatabase db;
  late LibraryFolder folder;
  const root = r'C:\media';

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.addFolder(root);
    folder = (await db.select(db.libraryFolders).get()).single;
  });
  tearDown(() => db.close());

  Future<ScanResult> scan(List<String> rel) => scanFolder(
    db,
    folder,
    listFiles: (_) async => [for (final r in rel) '$root\\$r'],
  );

  test('groups files into shows and unsorted', () async {
    final r = await scan([
      r'Breaking Bad\Season 1\Episode 1.mkv',
      r'Breaking Bad\Season 1\Episode 2.mkv',
      r'The.Office.US.S01E01.mkv',
      r'holiday.mp4',
    ]);
    expect(r.added, 4);
    expect(r.unsorted, 1);
    final shows = await db.watchShows().first;
    expect(shows.map((s) => s.show.name).toList(), [
      'Breaking Bad',
      'The Office US',
    ]);
    expect(shows.first.episodeCount, 2);
  });

  test('rescan is idempotent', () async {
    final files = [r'Show S01E01.mkv', r'Show S01E02.mkv'];
    await scan(files);
    final r2 = await scan(files);
    expect(r2.added, 0);
    expect(r2.missing, 0);
    expect((await db.select(db.episodes).get()).length, 2);
  });

  test('rescan picks up new files', () async {
    await scan([r'Show S01E01.mkv']);
    final r = await scan([r'Show S01E01.mkv', r'Show S01E02.mkv']);
    expect(r.added, 1);
  });

  test('vanished file marked missing, row kept, returns if back', () async {
    await scan([r'Show S01E01.mkv', r'Show S01E02.mkv']);
    final r = await scan([r'Show S01E01.mkv']);
    expect(r.missing, 1);
    expect((await db.select(db.episodes).get()).length, 2);
    expect((await db.watchShows().first).single.episodeCount, 1);

    await scan([r'Show S01E01.mkv', r'Show S01E02.mkv']);
    expect((await db.watchShows().first).single.episodeCount, 2);
  });

  test('manual assignment survives rescan', () async {
    await scan([r'holiday.mp4']);
    final ep = (await db.select(db.episodes).get()).single;
    expect(ep.showId, isNull);
    await db.assignEpisode(
      ep.id,
      showName: 'Holiday Show',
      showKey: 'holidayshow',
      season: 1,
      episode: 4,
    );

    await scan([r'holiday.mp4']);
    final after = (await db.select(db.episodes).get()).single;
    expect(after.showId, isNotNull);
    expect(after.season, 1);
    expect(after.episode, 4);
    expect(after.manual, isTrue);
  });

  test('unsorted stream excludes assigned', () async {
    await scan([r'a.mkv', r'b.mkv']);
    expect((await db.watchUnsorted().first).length, 2);
    final first = (await db.watchUnsorted().first).first;
    await db.assignEpisode(
      first.id,
      showName: 'X',
      showKey: 'x',
      season: 1,
      episode: 1,
    );
    expect((await db.watchUnsorted().first).length, 1);
  });

  test('removing folder deletes its rows and empty shows', () async {
    await scan([r'Show S01E01.mkv']);
    await db.removeFolder(folder.id);
    expect(await db.select(db.episodes).get(), isEmpty);
    expect(await db.select(db.shows).get(), isEmpty);
  });

  group('checkFolder', () {
    Future<FolderState> check(String path, Set<String> existing) =>
        checkFolder(path, dirExists: (d) async => existing.contains(d));

    test('present folder', () async {
      expect(await check(r'D:\TV\Show', {r'D:\TV\Show'}), FolderState.present);
    });
    test('deleted folder on a drive that is still there', () async {
      expect(await check(r'D:\TV\Show', {r'D:\TV'}), FolderState.deleted);
    });
    test('unplugged drive or offline share changes nothing', () async {
      expect(await check(r'E:\TV\Show', {r'D:\TV'}), FolderState.offline);
      expect(await check(r'E:\Show', <String>{}), FolderState.offline);
    });
    test('a drive root is never treated as deleted', () async {
      expect(await check(r'E:', <String>{}), FolderState.offline);
    });
  });

  group('deleted library folder (real disk)', () {
    late Directory tmp;
    setUp(() async => tmp = await Directory.systemTemp.createTemp('tvw_lib_'));
    tearDown(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
    });

    test('is removed with its shows; other folders stay', () async {
      final a = Directory(p.join(tmp.path, 'ShowA'))..createSync();
      final b = Directory(p.join(tmp.path, 'ShowB'))..createSync();
      File(p.join(a.path, 'Show A S01E01.mkv')).writeAsStringSync('x');
      File(p.join(b.path, 'Show B S01E01.mkv')).writeAsStringSync('x');
      await db.addFolder(a.path);
      await db.addFolder(b.path);
      for (final f in await db.select(db.libraryFolders).get()) {
        if (f.path.startsWith(tmp.path)) await scanFolder(db, f);
      }
      expect((await db.watchShows().first).length, 2);

      a.deleteSync(recursive: true);
      final fa = (await db.select(db.libraryFolders).get()).firstWhere(
        (f) => f.path == a.path,
      );
      final r = await scanFolder(db, fa);

      expect(r.folderRemoved, isTrue);
      final folders = await db.select(db.libraryFolders).get();
      expect(folders.any((f) => f.path == a.path), isFalse);
      expect((await db.watchShows().first).map((s) => s.show.name), ['Show B']);
    });

    test('unreachable drive leaves everything in place', () async {
      await db.addFolder(r'Q:\nowhere\Show');
      final f = (await db.select(db.libraryFolders).get()).firstWhere(
        (f) => f.path.startsWith('Q:'),
      );
      final r = await scanFolder(db, f);
      expect(r.skippedOffline, isTrue);
      expect(r.folderRemoved, isFalse);
      expect(
        (await db.select(db.libraryFolders).get()).any((x) => x.id == f.id),
        isTrue,
      );
    });
  });

  group('addFolder overlaps', () {
    test('a folder inside an existing one is not added again', () async {
      final id = await db.addFolder('$root\\Show A');
      expect(id, folder.id);
      expect((await db.select(db.libraryFolders).get()).length, 1);
    });

    test('same folder twice gives one row', () async {
      await db.addFolder(root);
      expect((await db.select(db.libraryFolders).get()).length, 1);
    });

    test('a parent absorbs the folders under it and keeps progress', () async {
      final childId = await db.addFolder(r'D:\TV\Show A');
      await db.addFolder(r'D:\TV\Show B');
      final child = (await db.select(db.libraryFolders).get()).firstWhere(
        (f) => f.id == childId,
      );
      await scanFolder(
        db,
        child,
        listFiles: (_) async => [r'D:\TV\Show A\Show A S01E01.mkv'],
      );
      final ep = (await db.select(db.episodes).get()).single;
      await (db.update(db.episodes)..where((e) => e.id.equals(ep.id))).write(
        const EpisodesCompanion(positionMs: Value(4242)),
      );

      final parentId = await db.addFolder(r'D:\TV');

      final folders = await db.select(db.libraryFolders).get();
      expect(folders.map((f) => f.path).toSet(), {root, r'D:\TV'});
      final moved = (await db.select(db.episodes).get()).single;
      expect(moved.folderId, parentId);
      expect(moved.positionMs, 4242);
    });
  });
}
