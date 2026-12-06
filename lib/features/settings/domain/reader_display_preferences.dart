/// Display defaults passed to a renderer when it opens a reflowable edition.
///
/// They are deliberately renderer-neutral. A future EPUB implementation maps
/// them to its CSS or native rendering options rather than exposing its own
/// preferences model throughout READEN.
enum ReaderColorTheme { followApp, light, dark, sepia }

enum ReaderFontFamily { system, serif, sansSerif }

class ReaderDisplayPreferences {
  const ReaderDisplayPreferences({
    required this.colorTheme,
    required this.fontFamily,
    required this.fontSize,
    required this.lineHeight,
    required this.horizontalMargin,
  });

  static const defaults = ReaderDisplayPreferences(
    colorTheme: ReaderColorTheme.followApp,
    fontFamily: ReaderFontFamily.system,
    fontSize: 18,
    lineHeight: 1.5,
    horizontalMargin: 24,
  );

  static const minFontSize = 14.0;
  static const maxFontSize = 30.0;
  static const minLineHeight = 1.2;
  static const maxLineHeight = 2.0;
  static const minHorizontalMargin = 12.0;
  static const maxHorizontalMargin = 48.0;

  final ReaderColorTheme colorTheme;
  final ReaderFontFamily fontFamily;
  final double fontSize;
  final double lineHeight;
  final double horizontalMargin;

  ReaderDisplayPreferences copyWith({
    ReaderColorTheme? colorTheme,
    ReaderFontFamily? fontFamily,
    double? fontSize,
    double? lineHeight,
    double? horizontalMargin,
  }) {
    return ReaderDisplayPreferences(
      colorTheme: colorTheme ?? this.colorTheme,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
    );
  }

  ReaderDisplayPreferences normalized() {
    return copyWith(
      fontSize: fontSize.clamp(minFontSize, maxFontSize).toDouble(),
      lineHeight: lineHeight.clamp(minLineHeight, maxLineHeight).toDouble(),
      horizontalMargin: horizontalMargin
          .clamp(minHorizontalMargin, maxHorizontalMargin)
          .toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ReaderDisplayPreferences &&
            other.colorTheme == colorTheme &&
            other.fontFamily == fontFamily &&
            other.fontSize == fontSize &&
            other.lineHeight == lineHeight &&
            other.horizontalMargin == horizontalMargin);
  }

  @override
  int get hashCode => Object.hash(
    colorTheme,
    fontFamily,
    fontSize,
    lineHeight,
    horizontalMargin,
  );
}
