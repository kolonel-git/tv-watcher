import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tv_watcher/data/database.dart';
import 'package:tv_watcher/library/scanner.dart';

/// Finds a [Text] by its content, ignoring case. Chrome labels (buttons,
/// chips, menu rows) are uppercase in the Instrument readout theme, but
/// tests should read as the words a person sees.
Finder ft(String s) => find.byWidgetPredicate((w) {
  if (w is! Text) return false;
  final t = w.data ?? w.textSpan?.toPlainText();
  return t != null && t.toLowerCase() == s.toLowerCase();
}, description: 'text "$s" (any case)');

/// Scan that does nothing: UI tests use fake library folders that are not on
/// the real disk, and a real scan would (rightly) remove them.
Future<ScanResult> noScan(AppDatabase db, LibraryFolder folder) async =>
    const ScanResult(added: 0, missing: 0, unsorted: 0);
