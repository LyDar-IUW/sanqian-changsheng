import 'package:flutter/material.dart';

import '../../core/balance.dart';
import '../../core/offline.dart';
import '../../engine/event_engine.dart';
import '../../game/controller.dart';
import '../glyph/glyphs.dart';
import '../theme/ink.dart';
import '../widgets/attr_row.dart';
import 'event_sheet.dart';
import 'offline_sheet.dart';

/// 图鉴：美术规范的可执行版本。
///
/// 样式不写在文档里，样式就是代码。这里展示的每一样东西，
/// 都是游戏里真正在用的那个 Widget —— 改这里就是改全篇。
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({Key? key, required this.controller}) : super(key: key);

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.paper,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Palette.ink2),
        ),
        title: Text('图 鉴',
            style: Palette.serif(15, height: 1.2).copyWith(letterSpacing: 6)),
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Palette.line),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 40),
        children: <Widget>[
          _h('形', '十二属性符 · 墨线'),
          _glyphGrid(),
          const SizedBox(height: 26),
          _h('圈', '五阶品质环'),
          _qualityRow(),
          const SizedBox(height: 26),
          _h('色', '墨与纸'),
          _palette(),
          const SizedBox(height: 26),
          _h('字', '字号阶梯'),
          _typeScale(),
          const SizedBox(height: 26),
          _h('物', '道具卡'),
          _itemCard(),
          const SizedBox(height: 26),
          _h('器', '调试工具'),
          _debug(context),
        ],
      ),
    );
  }

  Widget _h(String seal, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(border: Border.all(color: Palette.red)),
            child: Text(seal, style: Palette.serif(11.5, color: Palette.red, height: 1.1)),
          ),
          const SizedBox(width: 10),
          Text(title, style: Palette.serif(14, height: 1.2).copyWith(letterSpacing: 3)),
          const SizedBox(width: 12),
          const Expanded(child: Divider(height: 1, color: Palette.line)),
        ],
      ),
    );
  }

  Widget _glyphGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 6,
      childAspectRatio: 0.86,
      children: kGlyphs
          .map((Glyph g) => Column(
                children: <Widget>[
                  GlyphIcon(id: g.id, size: 46),
                  const SizedBox(height: 6),
                  Text(g.name, style: Palette.serif(12, height: 1.2)),
                  Text(g.en, style: Palette.sans(7.5, color: Palette.muted, letterSpacing: 0.6)),
                ],
              ))
          .toList(),
    );
  }

  Widget _qualityRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List<Widget>.generate(5, (int i) {
        return Column(
          children: <Widget>[
            GlyphIcon(id: 'xianqi', quality: i + 1, size: 48),
            const SizedBox(height: 6),
            Text(Balance.qualityNames[i],
                style: Palette.serif(11.5, color: Palette.quality[i], height: 1.2)),
          ],
        );
      }),
    );
  }

  Widget _palette() {
    const List<List<dynamic>> swatches = <List<dynamic>>[
      <dynamic>['宣纸', Palette.paper, 'F2ECE1'],
      <dynamic>['素笺', Palette.paper2, 'F8F3EA'],
      <dynamic>['墨', Palette.ink, '1F1C18'],
      <dynamic>['淡墨', Palette.ink3, '5A5346'],
      <dynamic>['朱砂', Palette.red, 'A1392B'],
      <dynamic>['赭金', Palette.gold, '96702F'],
      <dynamic>['靛青', Palette.azure, '3D6F88'],
      <dynamic>['苍绿', Palette.jade, '4A7D63'],
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: swatches.map((List<dynamic> s) {
        final Color c = s[1] as Color;
        return Container(
          width: 74,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(border: Border.all(color: Palette.line)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(height: 30, color: c),
              const SizedBox(height: 5),
              Text(s[0] as String, style: Palette.serif(11, height: 1.2)),
              Text(s[2] as String, style: Palette.sans(8, color: Palette.muted, letterSpacing: 0.4)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _typeScale() {
    const List<List<dynamic>> rows = <List<dynamic>>[
      <dynamic>['25', '境界 · 练气初期'],
      <dynamic>['19', '事件标题 · 古井生烟'],
      <dynamic>['15', '正文 · 你途经落霞城'],
      <dynamic>['13', '属性 · 仙力 412 / 800'],
      <dynamic>['11.5', '注疏 · 投骰 43 + 修正 12'],
      <dynamic>['10', '标签 · 机 缘'],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows.map((List<dynamic> r) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              SizedBox(
                width: 34,
                child: Text(r[0] as String,
                    style: Palette.sans(9, color: Palette.muted, letterSpacing: 0.5)),
              ),
              Expanded(
                child: Text(r[1] as String,
                    style: Palette.serif(double.parse(r[0] as String), height: 1.35)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _itemCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Palette.paper2,
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const GlyphIcon(id: 'xianqi', quality: 1, size: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('青铜墓铲',
                    style: Palette.serif(16, height: 1.3).copyWith(letterSpacing: 3)),
                const SizedBox(height: 3),
                Text('下品 · 本命墓器 · 不可更换',
                    style: Palette.sans(9.5, color: Palette.gold, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text('攻击 120　破禁 +35%\n探墓时效果翻倍；随转生次数进化',
                    style: Palette.serif(11.5, color: Palette.ink2, height: 1.75)),
                const SizedBox(height: 6),
                Text('「铲上铜绿，是上一世留下的」',
                    style: Palette.serif(11, color: Palette.muted, height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _debug(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('仅供预览验证，不代表正式界面。',
            style: Palette.serif(11.5, color: Palette.muted, height: 1.7)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _dbg(context, '离线 8 小时', () async {
              final OfflineReport r = await controller.debugOffline(8 * 3600);
              if (r.meaningful) showOfflineSheet(context, r);
            }),
            _dbg(context, '离线 3 天', () async {
              final OfflineReport r = await controller.debugOffline(3 * 24 * 3600);
              if (r.meaningful) showOfflineSheet(context, r);
            }),
            _dbg(context, '快进一年', () => controller.advance(360)),
            _dbg(context, '快进十年', () => controller.advance(3600)),
            _dbg(context, '触发事件', () async {
              final EventInstance? e = controller.drawEvent();
              if (e != null) await showEventSheet(context, controller, e);
            }),
            _dbg(context, '重开一局', () async {
              await controller.wipe();
              controller.reincarnate();
            }),
          ],
        ),
        const SizedBox(height: 14),
        const AttrRow(
          glyphId: 'lingshi',
          label: '灵石',
          value: '1,240',
          ratio: 0,
          showBar: false,
          color: Palette.gold,
        ),
      ],
    );
  }

  Widget _dbg(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(border: Border.all(color: Palette.line)),
        child: Text(label, style: Palette.serif(11.5, color: Palette.ink2, height: 1.2)),
      ),
    );
  }
}
