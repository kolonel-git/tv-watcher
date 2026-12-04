import 'package:flutter/material.dart';

import 'instrument_widgets.dart';

/// Design tokens: the "Instrument readout" theme.
///
/// Near-black greys, monospace type, 1px outlines, square corners, and two
/// signal colours with fixed roles:
/// - pink ([accent]) = action and attention: primary buttons, focus, the
///   current playhead, NEW badges, warnings.
/// - blue ([blue]) = state and data: selected chips, progress and watched
///   cells, slider and stepper values, switches, menu checks.
/// Everything else is grey. See DESIGN.md and DECISIONS.md (D35+).
class Ui {
  Ui._();

  // Surfaces, darkest to lightest.
  static const bg = Color(0xFF07080A);
  static const surface = Color(0xFF0F1114);
  static const surfaceHover = Color(0xFF0B0D10);
  static const selected = Color(0xFF14171B);

  /// Menus, dialogs and the player panel: solid, framed, no shadow.
  static const surfaceHigh = Color(0xFF090A0C);

  // Lines and text.
  static const outline = Color(0xFF3A3D42);
  static const text = Color(0xFFD9D9D6);
  static const muted = Color(0xFF8A8C90); // secondary text, >= 5.7:1 on bg
  static const dim = Color(0xFF7A7D82); // tertiary text, >= 4.5:1 on bg

  /// Pink: action and attention.
  static const accent = Color(0xFFE8508C);
  static const onAccent = Color(0xFF0B0D10);
  static const accentDeep = Color(0xFFA8325F);

  /// Blue: state and data. [blueDeep] is for tints and gradients only; it
  /// is too dark to read as a fill against the grey cell track.
  static const blue = Color(0xFF3D7BEA);
  static const blueBright = Color(0xFF8DB4F4);
  static const blueDeep = Color(0xFF26499A);
  static const blueTint = Color(0x1F3D7BEA);

  /// Warning and error panel background, and the separate destructive red.
  static const alert = Color(0xFF2A0E1C);
  static const danger = Color(0xFFFF5A3C);

  /// "Needs attention" is pink in this theme.
  static const attention = accent;

  /// Unfilled progress cells.
  static const track = Color(0xFF23262B);

  // Radii: everything is square.
  static const rSm = 0.0;
  static const rMd = 0.0;
  static const rLg = 0.0;

  /// How long an undo snackbar stays up.
  static const undoDuration = Duration(seconds: 8);

  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 24.0, s6 = 32.0;

  /// Scrim behind text that sits on artwork or video.
  static const scrim = Color(0xCC000000);

  static const fontFamily = 'IBM Plex Mono';
  static const displayFamily = 'Anton';

  /// Section titles on the home page ("Continue watching", "All shows"):
  /// a step above chrome labels so they clearly lead their section.
  static const sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    letterSpacing: 2.2,
    color: text,
  );

  /// Chrome labels (buttons, chips, menu rows, headings) are uppercase;
  /// user content such as show names is not.
  static String caps(String s) => s.toUpperCase();
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final scheme =
      const ColorScheme.dark(
        primary: Ui.accent,
        onPrimary: Ui.onAccent,
        secondary: Ui.blue,
        onSecondary: Ui.onAccent,
        surface: Ui.surface,
        onSurface: Ui.text,
        onSurfaceVariant: Ui.muted,
        outline: Ui.outline,
        outlineVariant: Ui.outline,
        error: Ui.danger,
      ).copyWith(
        surfaceContainerLowest: Ui.bg,
        surfaceContainerLow: Ui.surface,
        surfaceContainer: Ui.surface,
        surfaceContainerHigh: Ui.surfaceHigh,
        surfaceContainerHighest: Ui.surfaceHigh,
      );

  final text = base.textTheme
      .apply(
        fontFamily: Ui.fontFamily,
        bodyColor: Ui.text,
        displayColor: Ui.text,
      )
      .copyWith(
        // The one loud element: the show title on the show page.
        displaySmall: const TextStyle(
          fontFamily: Ui.displayFamily,
          fontSize: 80,
          fontWeight: FontWeight.w400,
          height: 0.92,
          letterSpacing: 0,
        ),
        titleLarge: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          letterSpacing: 3.2,
        ),
        titleMedium: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
        titleSmall: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
        bodyLarge: const TextStyle(fontSize: 14, height: 1.55),
        bodyMedium: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 13,
          height: 1.55,
          letterSpacing: 0.3,
        ),
        bodySmall: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 12,
          height: 1.5,
          letterSpacing: 0.3,
        ),
        labelLarge: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.4,
        ),
        labelSmall: const TextStyle(
          fontFamily: Ui.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.1,
        ),
      )
      .apply(bodyColor: Ui.text, displayColor: Ui.text);

  const square = RoundedRectangleBorder(side: BorderSide(color: Ui.outline));

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: Ui.bg,
    canvasColor: Ui.surface,
    textTheme: text,
    primaryTextTheme: text,
    splashFactory: NoSplash.splashFactory,
    hoverColor: const Color(0x0FFFFFFF),
    highlightColor: Colors.transparent,
    focusColor: Colors.transparent,
    dividerTheme: const DividerThemeData(
      color: Ui.outline,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: Ui.text, size: 22),
    ),
    // Menus: solid framed box, anchored below their button, no shadow.
    popupMenuTheme: PopupMenuThemeData(
      color: Ui.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      shape: square,
      position: PopupMenuPosition.under,
      menuPadding: const EdgeInsets.symmetric(vertical: Ui.s2),
      textStyle: text.labelLarge,
      labelTextStyle: WidgetStatePropertyAll(text.labelLarge),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Ui.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: square,
      titleTextStyle: text.labelLarge?.copyWith(color: Ui.muted),
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Ui.surfaceHigh,
      contentTextStyle: text.bodyMedium,
      actionTextColor: Ui.accent,
      width: 460,
      shape: square,
      elevation: 0,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border.fromBorderSide(BorderSide(color: Ui.outline)),
      ),
      textStyle: text.bodySmall,
      waitDuration: const Duration(milliseconds: 500),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: Ui.text,
        hoverColor: const Color(0x14FFFFFF),
        shape: const RoundedRectangleBorder(),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Ui.accent,
        foregroundColor: Ui.onAccent,
        textStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: const RoundedRectangleBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Ui.text,
        side: const BorderSide(color: Ui.outline),
        textStyle: text.labelLarge,
        shape: const RoundedRectangleBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Ui.text,
        textStyle: text.labelLarge,
        shape: const RoundedRectangleBorder(),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: Ui.blueTint,
      side: const BorderSide(color: Ui.outline),
      labelStyle: text.labelLarge,
      secondaryLabelStyle: text.labelLarge?.copyWith(color: Ui.blue),
      checkmarkColor: Ui.blue,
      shape: const RoundedRectangleBorder(),
      showCheckmark: false,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Ui.blue : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Ui.onAccent),
      side: const BorderSide(color: Ui.muted, width: 1.5),
      shape: const RoundedRectangleBorder(),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Ui.onAccent : Ui.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Ui.blue : Ui.track,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Ui.outline),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Ui.blue,
      inactiveTrackColor: Ui.track,
      thumbColor: Ui.accent,
      overlayColor: Colors.transparent,
      trackHeight: 10,
      trackShape: const CellSliderTrackShape(),
      thumbShape: const BarThumbShape(),
      showValueIndicator: ShowValueIndicator.never,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Ui.accent,
      linearTrackColor: Ui.track,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: const WidgetStatePropertyAll(Ui.outline),
      radius: Radius.zero,
      thickness: const WidgetStatePropertyAll(6),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Ui.accent,
      selectionColor: Color(0x55E8508C),
      selectionHandleColor: Ui.accent,
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: Ui.accent,
      textColor: Ui.onAccent,
      textStyle: text.labelSmall,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Ui.muted,
      textColor: Ui.text,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}

/// A chrome label (button, chip, menu row): uppercase, inheriting the
/// surrounding text style. Content such as show names never uses this.
class Caps extends StatelessWidget {
  const Caps(this.text, {super.key, this.style, this.maxLines, this.overflow});

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: style,
    maxLines: maxLines,
    overflow: overflow,
  );
}
