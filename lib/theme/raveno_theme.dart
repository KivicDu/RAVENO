import 'package:material_ui/material_ui.dart';

/// Colours from the RAVENO mobile design system.
abstract final class RavenoColors {
  /// The single ground shared by film, marque fields, gallery walls and the
  /// bottom index. One black avoids a seam at every chapter boundary.
  static const ground = Color(0xFF050607);
  static const midnight = Color(0xFF0B0E10);
  static const graphite = Color(0xFF171B1E);
  static const elevated = Color(0xFF22272A);
  static const ivory = Color(0xFFF1EDE4);
  static const muted = Color(0xFFAFB0AB);
  static const gold = Color(0xFFC8B28B);
  static const ink = Color(0xFF131617);
  static const line = Color(0xFF363C3E);
  static const lineStrong = Color(0xFF6B7376);
  static const error = Color(0xFFE7A596);
}

/// Spacing scale: 4 · 8 · 12 · 16 · 24 · 32 · 40.
abstract final class Gap {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;

  /// Horizontal screen gutter.
  static const gutter = 24.0;
}

/// Cormorant Garamond is reserved for short editorial headings; Inter carries
/// paragraphs, controls and dense vehicle details.
abstract final class RavenoText {
  static const _serif = TextStyle(
    fontFamily: 'Cormorant',
    fontWeight: FontWeight.w500,
    color: RavenoColors.ivory,
  );

  static const _sans = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    color: RavenoColors.ivory,
  );

  static final wordmark = _serif.copyWith(
    fontSize: 28,
    height: 1.2,
    letterSpacing: 4,
  );

  /// Use for brief, intentional statements (ideally no more than two lines).
  static final display = _serif.copyWith(fontSize: 38, height: 44 / 38);

  /// Screen and section headings; use body styles for longer copy.
  static final headline = _serif.copyWith(fontSize: 32, height: 36 / 32);

  /// Short card and content titles.
  static final title = _serif.copyWith(fontSize: 26, height: 32 / 26);

  static final body = _sans.copyWith(
    fontSize: 15,
    height: 23 / 15,
    color: RavenoColors.muted,
  );
  static final label = _sans.copyWith(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  );
  static final caption = _sans.copyWith(
    fontSize: 13,
    height: 19 / 13,
    color: RavenoColors.muted,
  );
  static final eyebrow = _sans.copyWith(
    fontSize: 12,
    height: 18 / 12,
    color: RavenoColors.gold,
  );
}

ThemeData buildRavenoTheme() {
  const radius = BorderRadius.all(Radius.circular(2));

  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: color),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: RavenoColors.midnight,
    colorScheme: const ColorScheme.dark(
      primary: RavenoColors.gold,
      onPrimary: RavenoColors.ink,
      secondary: RavenoColors.gold,
      surface: RavenoColors.midnight,
      onSurface: RavenoColors.ivory,
      error: RavenoColors.error,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: RavenoColors.gold,
      selectionHandleColor: RavenoColors.gold,
    ),
    dividerTheme: const DividerThemeData(
      color: RavenoColors.line,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: RavenoColors.graphite,
      hintStyle: RavenoText.body,
      errorStyle: RavenoText.caption.copyWith(color: RavenoColors.error),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Gap.xl - 2,
        vertical: 17,
      ),
      enabledBorder: border(RavenoColors.line),
      focusedBorder: border(RavenoColors.gold),
      errorBorder: border(RavenoColors.error),
      focusedErrorBorder: border(RavenoColors.error),
    ),
  );
}
