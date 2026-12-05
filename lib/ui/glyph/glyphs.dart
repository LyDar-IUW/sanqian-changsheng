import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ink.dart';

typedef GlyphDraw = void Function(Canvas canvas, Paint paint);

/// 一个符形。
///
/// 图形语法：**形 = 类别，圈 = 品质，环 = 道途，色 = 异常**。
/// 常规物品一律墨线；只有特殊物品才用颜色勾勒，
/// 于是玩家能从满屏墨色里一眼看见「那件不一样的东西」。
class Glyph {
  const Glyph(this.id, this.name, this.en, this.draw);

  final String id;
  final String name;
  final String en;
  final GlyphDraw draw;
}

const double _kPi = math.pi;

// ── 基础图形 ────────────────────────────────────────────────
void _c(Canvas c, Paint p, double x, double y, double r) {
  c.drawCircle(Offset(x, y), r, p);
}

void _l(Canvas c, Paint p, double x1, double y1, double x2, double y2) {
  c.drawLine(Offset(x1, y1), Offset(x2, y2), p);
}

// ── 十二属性符 ──────────────────────────────────────────────

/// 仙力：气旋（四段渐开弧）
void _xianli(Canvas c, Paint p) {
  final path = Path()..moveTo(32, 35);
  path.arcToPoint(const Offset(32, 29), radius: const Radius.circular(3), clockwise: true);
  path.arcToPoint(const Offset(32, 41), radius: const Radius.circular(6), clockwise: true);
  path.arcToPoint(const Offset(32, 23), radius: const Radius.circular(9), clockwise: true);
  path.arcToPoint(const Offset(32, 47), radius: const Radius.circular(12), clockwise: true);
  c.drawPath(path, p);
}

/// 气力：折（雷纹）
void _qili(Canvas c, Paint p) {
  final path = Path()
    ..moveTo(34.5, 12)
    ..lineTo(21.5, 34.5)
    ..lineTo(30, 34.5)
    ..lineTo(26, 52)
    ..lineTo(42.5, 29)
    ..lineTo(34, 29)
    ..close();
  c.drawPath(path, p);
}

/// 法力：波（三行水纹）
void _fali(Canvas c, Paint p) {
  for (final double y in <double>[23, 32, 41]) {
    final path = Path()..moveTo(13, y);
    path.quadraticBezierTo(18.5, y - 7, 24, y);
    path.quadraticBezierTo(29.5, y + 7, 35, y);
    c.drawPath(path, p);
  }
}

/// 灵石：菱（晶体切面）
void _lingshi(Canvas c, Paint p) {
  final path = Path()
    ..moveTo(32, 11)
    ..lineTo(45.5, 25)
    ..lineTo(38, 51)
    ..lineTo(26, 51)
    ..lineTo(18.5, 25)
    ..close();
  c.drawPath(path, p);
  _l(c, p, 18.5, 25, 45.5, 25);
  _l(c, p, 32, 11, 32, 25);
  _l(c, p, 32, 25, 26, 51);
  _l(c, p, 32, 25, 38, 51);
}

/// 心境：心（一点灵台）
void _xinjing(Canvas c, Paint p) {
  final path = Path()
    ..moveTo(32, 47)
    ..cubicTo(18, 37, 15.5, 26.5, 22, 21.8)
    ..cubicTo(26.2, 18.6, 31, 21, 32, 24.4)
    ..cubicTo(33, 21, 37.8, 18.6, 42, 21.8)
    ..cubicTo(48.5, 26.5, 46, 37, 32, 47)
    ..close();
  c.drawPath(path, p);
}

/// 本源：轮（命轮，四向刻度）
void _benyuan(Canvas c, Paint p) {
  _c(c, p, 32, 32, 11);
  _l(c, p, 32, 13, 32, 18);
  _l(c, p, 32, 46, 32, 51);
  _l(c, p, 13, 32, 18, 32);
  _l(c, p, 46, 32, 51, 32);
  c.drawCircle(const Offset(32, 32), 3.2, Paint()..color = p.color);
}

/// 大道：卦（三爻，中断为阴）
void _dadao(Canvas c, Paint p) {
  _l(c, p, 20, 21, 44, 21);
  _l(c, p, 20, 32, 28, 32);
  _l(c, p, 36, 32, 44, 32);
  _l(c, p, 20, 43, 44, 43);
}

/// 仙器：剑
void _xianqi(Canvas c, Paint p) {
  final blade = Path()
    ..moveTo(32, 10)
    ..lineTo(36, 38)
    ..lineTo(32, 44)
    ..lineTo(28, 38)
    ..close();
  c.drawPath(blade, p);
  _l(c, p, 22, 44, 42, 44);
  _l(c, p, 32, 44, 32, 55);
  _l(c, p, 29, 48, 35, 48);
}

/// 丹药：葫芦
void _danyao(Canvas c, Paint p) {
  final path = Path()
    ..moveTo(32, 13)
    ..cubicTo(27.4, 13, 24.8, 16, 24.8, 19.6)
    ..cubicTo(24.8, 22.6, 26.8, 24.9, 29.4, 26)
    ..cubicTo(23, 28.4, 19, 33.6, 19, 39.6)
    ..cubicTo(19, 46.4, 25, 51, 32, 51)
    ..cubicTo(39, 51, 45, 46.4, 45, 39.6)
    ..cubicTo(45, 33.6, 41, 28.4, 34.6, 26)
    ..cubicTo(37.2, 24.9, 39.2, 22.6, 39.2, 19.6)
    ..cubicTo(39.2, 16, 36.6, 13, 32, 13)
    ..close();
  c.drawPath(path, p);
  _l(c, p, 25.5, 20, 38.5, 20);
}

/// 仙法：卷
void _xianfa(Canvas c, Paint p) {
  final rect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(21, 15, 22, 34),
    const Radius.circular(2),
  );
  c.drawRRect(rect, p);
  _l(c, p, 26, 24, 38, 24);
  _l(c, p, 26, 32, 38, 32);
  _l(c, p, 26, 40, 33, 40);
}

/// 灵草：草（一茎双叶）
void _lingcao(Canvas c, Paint p) {
  _l(c, p, 32, 51, 32, 24);
  final left = Path()
    ..moveTo(32, 34)
    ..cubicTo(24, 35, 19.5, 30.5, 19.5, 24)
    ..cubicTo(26, 24, 32, 27.5, 32, 34)
    ..close();
  c.drawPath(left, p);
  final right = Path()
    ..moveTo(32, 43)
    ..cubicTo(40, 44, 44.5, 39.5, 44.5, 33)
    ..cubicTo(38, 33, 32, 36.5, 32, 43)
    ..close();
  c.drawPath(right, p);
}

/// 伤害：刃（三道爪痕）
void _shanghai(Canvas c, Paint p) {
  _l(c, p, 17, 16, 27, 48);
  _l(c, p, 28, 13, 38, 45);
  _l(c, p, 39, 16, 49, 48);
}

const List<Glyph> kGlyphs = <Glyph>[
  Glyph('xianli', '仙力', 'XIAN LI', _xianli),
  Glyph('qili', '气力', 'QI LI', _qili),
  Glyph('fali', '法力', 'FA LI', _fali),
  Glyph('lingshi', '灵石', 'LING SHI', _lingshi),
  Glyph('xinjing', '心境', 'XIN JING', _xinjing),
  Glyph('benyuan', '本源', 'BEN YUAN', _benyuan),
  Glyph('dadao', '大道', 'DA DAO', _dadao),
  Glyph('xianqi', '仙器', 'XIAN QI', _xianqi),
  Glyph('danyao', '丹药', 'DAN YAO', _danyao),
  Glyph('xianfa', '仙法', 'XIAN FA', _xianfa),
  Glyph('lingcao', '灵草', 'LING CAO', _lingcao),
  Glyph('shanghai', '伤害', 'SHANG HAI', _shanghai),
];

Glyph? glyphOf(String id) {
  for (final Glyph g in kGlyphs) {
    if (g.id == id) return g;
  }
  return null;
}

/// 符纹画笔。
///
/// 所有坐标写死在 64×64 的设计网格里，绘制时等比缩放 ——
/// 于是同一个符形在 24px 的列表项和 96px 的道具卡上完全一致。
class GlyphPainter extends CustomPainter {
  GlyphPainter({
    required this.glyph,
    this.quality = 0,
    this.color,
    this.strokeWidth = 1.55,
  });

  final Glyph? glyph;
  final int quality; // 0 = 无品质环（属性符）
  final Color? color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide / 64;
    canvas.save();
    canvas.scale(s);

    final Color c = color ?? (quality > 0 ? Palette.quality[quality - 1] : Palette.ink);
    final Paint p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    if (quality > 0) {
      _drawFrame(canvas, p);
    }
    final Glyph? g = glyph;
    if (g != null) g.draw(canvas, p);

    canvas.restore();
  }

  void _drawFrame(Canvas canvas, Paint p) {
    final Paint faint = Paint()
      ..color = p.color.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = p.strokeWidth * 0.6;

    if (quality == 1) {
      canvas.drawCircle(const Offset(32, 32), 27, faint);
      return;
    }
    canvas.drawCircle(const Offset(32, 32), 27.5, p);
    if (quality >= 2) {
      _dashedCircle(canvas, faint, const Offset(32, 32), 23.5);
    }
    if (quality >= 3) {
      final Path corners = Path()
        ..moveTo(8.5, 19.5)..lineTo(8.5, 8.5)..lineTo(19.5, 8.5)
        ..moveTo(55.5, 19.5)..lineTo(55.5, 8.5)..lineTo(44.5, 8.5)
        ..moveTo(8.5, 44.5)..lineTo(8.5, 55.5)..lineTo(19.5, 55.5)
        ..moveTo(55.5, 44.5)..lineTo(55.5, 55.5)..lineTo(44.5, 55.5);
      canvas.drawPath(corners, p);
    }
    if (quality >= 4) {
      canvas.drawCircle(const Offset(32, 32), 30.5, faint);
    }
  }

  void _dashedCircle(Canvas canvas, Paint p, Offset center, double r) {
    const int segments = 14;
    const double sweep = 2 * _kPi / segments;
    for (var i = 0; i < segments; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * sweep,
        sweep * 0.75,
        false,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(GlyphPainter old) =>
      old.glyph != glyph || old.quality != quality || old.color != color;
}

/// 便捷组件
class GlyphIcon extends StatelessWidget {
  const GlyphIcon({
    Key? key,
    required this.id,
    this.quality = 0,
    this.size = 40,
    this.color,
  }) : super(key: key);

  final String id;
  final int quality;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: GlyphPainter(glyph: glyphOf(id), quality: quality, color: color),
      ),
    );
  }
}
