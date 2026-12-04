import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finds a [Text] by its content, ignoring case. Chrome labels (buttons,
/// chips, menu rows) are uppercase in the Instrument readout theme, but
/// tests should read as the words a person sees.
Finder ft(String s) => find.byWidgetPredicate((w) {
  if (w is! Text) return false;
  final t = w.data ?? w.textSpan?.toPlainText();
  return t != null && t.toLowerCase() == s.toLowerCase();
}, description: 'text "$s" (any case)');
