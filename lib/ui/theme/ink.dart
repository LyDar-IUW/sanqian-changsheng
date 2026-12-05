import 'package:flutter/material.dart';

/// 墨线符文 · 宣纸底
///
/// 不做位图。所有图形由 Canvas 路径绘制，因此换色即换肤、放大不失真、
/// 包体内零图片资源（约省下 20MB 素材）。
class Palette {
  const Palette._();

  static const Color paper = Color(0xFFF2ECE1);
  static const Color paper2 = Color(0xFFF8F3EA);
  static const Color paper3 = Color(0xFFECE5D8);
  static const Color ink = Color(0xFF1F1C18);
  static const Color ink2 = Color(0xFF3A352C);
  static const Color ink3 = Color(0xFF5A5346);
  static const Color muted = Color(0xFF8A8171);
  static const Color line = Color(0xFFDDD5C6);
  static const Color lineSoft = Color(0xFFE9E2D4);

  static const Color red = Color(0xFFA1392B);
  static const Color gold = Color(0xFF96702F);
  static const Color azure = Color(0xFF3D6F88);
  static const Color jade = Color(0xFF4A7D63);

  /// 五阶品质色：凡 / 下 / 中 / 上 / 极
  static const List<Color> quality = <Color>[
    Color(0xFF9A9182),
    Color(0xFF56626C),
    Color(0xFF3D6F88),
    Color(0xFF96702F),
    Color(0xFFA1392B),
  ];

  static const List<String> fontFallback = <String>[
    'Noto Serif CJK SC',
    'Source Han Serif SC',
    'Songti SC',
    'STSong',
    'serif',
  ];

  static const String family = 'InkSerif';

  static TextStyle serif(double size,
          {Color color = ink, FontWeight weight = FontWeight.w400, double height = 1.6}) =>
      TextStyle(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        fontFamily: family,
        fontFamilyFallback: fontFallback,
      );

  static TextStyle sans(double size, {Color color = muted, double letterSpacing = 0.6}) =>
      TextStyle(
        fontSize: size,
        color: color,
        letterSpacing: letterSpacing,
        height: 1.4,
        fontFamily: family,
        fontFamilyFallback: fontFallback,
      );

  static ThemeData theme() {
    final base = ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: paper,
      canvasColor: paper,
      splashColor: ink.withOpacity(0.04),
      highlightColor: ink.withOpacity(0.02),
      colorScheme: base.colorScheme.copyWith(primary: red, secondary: gold),
      textTheme: base.textTheme.apply(
        fontFamily: family,
        bodyColor: ink,
        displayColor: ink,
        fontSizeFactor: 1.0,
      ),
    );
  }
}
