import 'package:flutter/material.dart';

import '../glyph/glyphs.dart';
import '../theme/ink.dart';

/// 属性行。
///
/// 明暗双轨：核心资源给数字（可计算），玄学资源只给词（可感受）。
class AttrRow extends StatelessWidget {
  const AttrRow({
    Key? key,
    required this.glyphId,
    required this.label,
    required this.value,
    required this.ratio,
    this.numeric = true,
    this.color = Palette.ink3,
    this.showBar = true,
  }) : super(key: key);

  final String glyphId;
  final String label;
  final String value;
  final double ratio;
  final bool numeric;
  final Color color;
  final bool showBar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          GlyphIcon(id: glyphId, size: 26, color: color),
          const SizedBox(width: 10),
          SizedBox(
            width: 46,
            child: Text(label, style: Palette.serif(13, color: Palette.ink2, height: 1.2)),
          ),
          Expanded(
            child: showBar
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ClipRect(
                      child: Container(
                        height: 3,
                        color: Palette.line,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: ratio.clamp(0.0, 1.0),
                          child: Container(color: color),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          SizedBox(
            width: 78,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: numeric
                  ? Palette.serif(13, color: Palette.ink, height: 1.2)
                  : Palette.sans(12.5, color: color, letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}
