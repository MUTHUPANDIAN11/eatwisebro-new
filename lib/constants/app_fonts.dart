/// Single source of truth for all font family strings.
/// Use with GoogleFonts or TextStyle fontFamily parameter.
class AppFonts {
  AppFonts._();

  /// Primary app font — Poppins from Google Fonts.
  static const String primary = 'Poppins';

  // ─── Font weight shorthands ───────────────────────────────────────────────
  // Use these with GoogleFonts.poppins(fontWeight: ...) calls
  // or import them as const references to avoid scattered magic values.

  /// Regular: 400
  static const int weightRegular = 400;

  /// Medium: 500
  static const int weightMedium = 500;

  /// SemiBold: 600
  static const int weightSemiBold = 600;

  /// Bold: 700
  static const int weightBold = 700;
}
