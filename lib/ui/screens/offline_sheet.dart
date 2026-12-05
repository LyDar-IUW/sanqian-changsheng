import 'package:flutter/material.dart';

import '../../core/offline.dart';
import '../glyph/glyphs.dart';
import '../theme/ink.dart';

/// 「岁月流转」：离线归来时的小结。
///
/// 这是增量游戏最容易被忽略、却最影响留存的界面 ——
/// 玩家关掉游戏去睡觉，回来时应该看到「发生了什么」，而不只是几个数字。
Future<void> showOfflineSheet(BuildContext context, OfflineReport r) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Palette.ink.withOpacity(0.4),
    builder: (BuildContext _) => _OfflineSheet(report: r),
  );
}

class _OfflineSheet extends StatelessWidget {
  const _OfflineSheet({required this.report});

  final OfflineReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Palette.paper2,
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(child: Container(width: 34, height: 2, color: Palette.line)),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  const GlyphIcon(id: 'benyuan', size: 30, color: Palette.gold),
                  const SizedBox(width: 12),
                  Text('岁 月 流 转',
                      style: Palette.serif(19, height: 1.3).copyWith(letterSpacing: 6)),
                ],
              ),
              const SizedBox(height: 14),
              Text(report.headline(),
                  style: Palette.serif(15, color: Palette.ink2, height: 1.9)),
              const SizedBox(height: 4),
              Text(report.realmLine(),
                  style: Palette.serif(13.5, color: Palette.muted, height: 1.9)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Palette.paper,
                  border: Border.all(color: Palette.line),
                ),
                child: Column(
                  children: <Widget>[
                    _row('修仙日', '${report.days}'),
                    _row('修为', '+${report.xiuweiGained.toStringAsFixed(0)}'),
                    if (report.xianliDelta.abs() > 0.5)
                      _row('仙力', _signed(report.xianliDelta)),
                    if (report.mindDelta.abs() > 0.5)
                      _row('心境', _signed(report.mindDelta)),
                    if (report.demonDelta.abs() > 0.5)
                      _row('心魔', _signed(report.demonDelta)),
                  ],
                ),
              ),
              if (report.capped) ...<Widget>[
                const SizedBox(height: 12),
                Text('你离开得太久，只结算了前 ${(report.realSeconds / 3600).toStringAsFixed(0)} 个时辰。',
                    style: Palette.serif(11.5, color: Palette.muted, height: 1.8)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: Palette.ink,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: Text('收 下',
                      style: Palette.serif(13, color: Palette.paper, height: 1.2)
                          .copyWith(letterSpacing: 6)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(k, style: Palette.sans(10.5, color: Palette.muted, letterSpacing: 2)),
          Text(v, style: Palette.serif(13.5, color: Palette.ink, height: 1.2)),
        ],
      ),
    );
  }

  String _signed(double v) =>
      v >= 0 ? '+${v.toStringAsFixed(1)}' : v.toStringAsFixed(1);
}
