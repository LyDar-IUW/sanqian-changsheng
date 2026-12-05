import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/mind.dart';
import '../../core/realm.dart';
import '../../core/offline.dart';
import '../../engine/event_engine.dart';
import '../../game/controller.dart';
import '../theme/ink.dart';
import '../widgets/attr_row.dart';
import 'arts_screen.dart';
import 'event_sheet.dart';
import 'gallery_screen.dart';
import 'offline_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key, required this.controller}) : super(key: key);

  final GameController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Timer? _timer;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 固定步长推进：250ms 一次，1× 档约 3 修仙日。
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final int d = (3 * widget.controller.state.speed);
      widget.controller.advance(d);
      // 每 20 秒自动存档一次
      _ticks++;
      if (_ticks % 80 == 0) {
        widget.controller.save();
      }
    });

    // 首帧后弹出离线账单
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final OfflineReport? r = widget.controller.pendingOffline;
      if (r != null && r.meaningful) {
        widget.controller.pendingOffline = null;
        showOfflineSheet(context, r);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      widget.controller.save();
    } else if (state == AppLifecycleState.resumed) {
      widget.controller.settleOffline().then((OfflineReport r) {
        if (!mounted) return;
        if (r.meaningful) showOfflineSheet(context, r);
        widget.controller.save();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    widget.controller.save();
    super.dispose();
  }

  GameController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: c,
          builder: (BuildContext ctx, Widget? _) {
            return Column(
              children: <Widget>[
                _header(),
                _speedRow(),
                const Divider(height: 1, thickness: 1, color: Palette.line),
                Expanded(child: _body()),
                _actions(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── 顶部 ──────────────────────────────────────────────
  Widget _header() {
    final bool edge = Realm.isBigEdge(c.state.realm);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(c.state.realmName,
                        style: Palette.serif(25, height: 1.2).copyWith(letterSpacing: 3)),
                    const SizedBox(height: 4),
                    Text(
                      '第 ${c.state.year} 年 · ${_season()}　·　${_pathName()}',
                      style: Palette.sans(10.5, color: Palette.muted, letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: c.togglePause,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                  decoration: BoxDecoration(border: Border.all(color: Palette.line)),
                  child: Text(
                    c.paused ? '行' : '止',
                    style: Palette.serif(12, color: Palette.ink3, height: 1.2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Text('修为', style: Palette.sans(10, color: Palette.muted, letterSpacing: 2)),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 3,
                  color: Palette.line,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: c.progress,
                    child: Container(color: Palette.gold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${(c.progress * 100).toStringAsFixed(0)}%',
                  style: Palette.sans(10, color: Palette.ink3, letterSpacing: 0.5)),
            ],
          ),
          if (edge) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '大境在望。成算 ${c.breakChanceText}${c.state.bag['pobudan'] != null ? '（含破境丹 +30%）' : ''}。',
                    style: Palette.serif(11.5, color: Palette.red, height: 1.5),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _breakthrough(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Palette.red,
                      border: Border.all(color: Palette.red),
                    ),
                    child: Text('破 境',
                        style: Palette.serif(12, color: Palette.paper, height: 1.2)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _speedRow() {
    const List<int> speeds = <int>[1, 2, 4, 8, 16, 64];
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
      child: Row(
        children: <Widget>[
          Text('流速', style: Palette.sans(10, color: Palette.muted, letterSpacing: 2)),
          const SizedBox(width: 10),
          ...speeds.map((int s) {
            final bool on = c.state.speed == s;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => c.setSpeed(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: on ? Palette.ink : Colors.transparent,
                    border: Border.all(color: on ? Palette.ink : Palette.line),
                  ),
                  child: Text('$s×',
                      style: Palette.sans(10, color: on ? Palette.paper : Palette.muted, letterSpacing: 0.5)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 主体 ──────────────────────────────────────────────
  Widget _body() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
      children: <Widget>[
        _sheet('身', <Widget>[
          AttrRow(
            glyphId: 'xianli',
            label: '仙力',
            value: '${_n(c.state.xianli)} / ${_n(c.state.xianliMax)}',
            ratio: c.state.xianli / c.state.xianliMax,
            color: Palette.red,
          ),
          AttrRow(
            glyphId: 'fali',
            label: '法力',
            value: '${_n(c.state.fali)} / ${_n(c.state.faliMax)}',
            ratio: c.state.fali / c.state.faliMax,
            color: Palette.azure,
          ),
          AttrRow(
            glyphId: 'qili',
            label: '精力',
            value: '${_n(c.state.jingli)} / ${_n(c.state.jingliMax)}',
            ratio: c.state.jingli / c.state.jingliMax,
            color: Palette.jade,
          ),
          AttrRow(
            glyphId: 'lingshi',
            label: '灵石',
            value: _n(c.state.stones),
            ratio: 0,
            showBar: false,
            color: Palette.gold,
          ),
        ]),
        const SizedBox(height: 14),
        _sheet('心', <Widget>[
          AttrRow(
            glyphId: 'xinjing',
            label: '心境',
            value: Mind.socialLabel(c.state.mind),
            ratio: c.state.mind / 100,
            numeric: false,
            color: Palette.azure,
          ),
          AttrRow(
            glyphId: 'shanghai',
            label: '心魔',
            value: _demonLabel(c.state.demon),
            ratio: c.state.demon / 100,
            numeric: false,
            color: Palette.red,
          ),
          AttrRow(
            glyphId: 'benyuan',
            label: '心身',
            value: Mind.healthLabel(c.state.innerHealth),
            ratio: c.state.innerHealth / 100,
            numeric: false,
            color: Palette.jade,
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(color: Palette.paper2, border: Border.all(color: Palette.line)),
          child: Text(c.sceneText, style: Palette.serif(13, color: Palette.ink2, height: 1.95)),
        ),
        if (c.log.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          Text('近 录', style: Palette.sans(10, color: Palette.muted, letterSpacing: 4)),
          const SizedBox(height: 8),
          ...c.log.take(4).map((String line) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(line,
                    style: Palette.serif(11.5, color: Palette.muted, height: 1.6)),
              )),
        ],
      ],
    );
  }

  Widget _sheet(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Palette.paper2,
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(title, style: Palette.serif(13, color: Palette.gold, height: 1.2)),
              const SizedBox(width: 10),
              const Expanded(child: Divider(height: 1, color: Palette.line)),
              const SizedBox(width: 10),
              Text(_subtitle(title),
                  style: Palette.sans(9.5, color: Palette.muted, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  String _subtitle(String s) {
    if (s == '身') return '仙力归零即死';
    if (s == '心') return '心魔由境生';
    return '';
  }

  // ── 底部 ──────────────────────────────────────────────
  Widget _actions() {
    final bool canTravel = c.state.jingli >= 6 && !c.state.isDead;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
      decoration: const BoxDecoration(
        color: Palette.paper,
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 2,
            child: _btn(
              '游 历',
              onTap: canTravel ? _travel : null,
              filled: true,
              hint: canTravel ? '精力 -6' : '精力不足',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _btn('百 艺', onTap: () {
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (BuildContext _) => ArtsScreen(controller: c),
              ));
            }),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _btn('图 鉴', onTap: () {
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (BuildContext _) => GalleryScreen(controller: c),
              ));
            }),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _btn(
              '转 生',
              onTap: c.state.realm >= 4 ? _reincarnate : null,
              ghostRed: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(String text,
      {VoidCallback? onTap, bool filled = false, bool ghostRed = false, String? hint}) {
    final bool enabled = onTap != null;
    final Color border = ghostRed ? Palette.red.withOpacity(0.6) : Palette.ink;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? (enabled ? Palette.ink : Palette.lineSoft) : Colors.transparent,
          border: Border.all(color: enabled ? border : Palette.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              text,
              style: Palette.serif(13,
                  color: filled
                      ? (enabled ? Palette.paper : Palette.muted)
                      : (enabled ? (ghostRed ? Palette.red : Palette.ink2) : Palette.muted),
                  height: 1.2),
            ),
            if (hint != null)
              Text(hint, style: Palette.sans(8.5, color: Palette.muted, letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }

  Future<void> _travel() async {
    final EventInstance? inst = c.drawEvent();
    if (inst == null) return;
    c.state.jingli -= 6;
    c.state.clampAll();
    c.refresh();
    await showEventSheet(context, c, inst);
  }

  Future<void> _breakthrough() async {
    final bool ok = c.attemptBreakthrough();
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: Palette.paper2,
        shape: const RoundedRectangleBorder(),
        title: Text(ok ? '破 境' : '功 败',
            style: Palette.serif(16, color: ok ? Palette.jade : Palette.red)),
        content: Text(
          ok
              ? '瓶颈应声而开。你在${c.state.realmName}，仙力与法力尽数回满。'
              : '气机逆冲，道基受损。修为折半，仙力重创，心魔趁虚而入。',
          style: Palette.serif(12.5, color: Palette.ink2, height: 1.9),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('知道了', style: Palette.serif(12.5, color: Palette.muted)),
          ),
        ],
      ),
    );
  }

  Future<void> _reincarnate() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: Palette.paper2,
        shape: const RoundedRectangleBorder(),
        title: Text('转 生', style: Palette.serif(16)),
        content: Text(
          '修为与资源尽散，唯本源、印记、前世录随你入轮回。\n\n'
          '此去，又是一世。',
          style: Palette.serif(12.5, color: Palette.ink2, height: 1.9),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('再等等', style: Palette.serif(12.5, color: Palette.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('入轮回', style: Palette.serif(12.5, color: Palette.red)),
          ),
        ],
      ),
    );
    if (ok == true) c.reincarnate();
  }

  // ── 小工具 ────────────────────────────────────────────
  String _season() {
    final int m = c.state.month;
    if (m <= 3) return '春';
    if (m <= 6) return '夏';
    if (m <= 9) return '秋';
    return '冬';
  }

  String _pathName() {
    const Map<String, String> names = <String, String>{
      'lianqi': '炼气',
      'lianzhen': '炼阵',
      'liandan': '炼丹',
      'lianti': '炼体',
      'lianwu': '炼物',
      'lianqi2': '炼器',
      'lianxin': '炼心',
      'lianmu': '炼墓',
    };
    return names[c.state.pathId] ?? '散修';
  }

  String _demonLabel(double d) {
    if (d < 10) return '未生';
    if (d < 30) return '微动';
    if (d < 60) return '缠身';
    if (d < 85) return '噬心';
    return '将溃';
  }

  String _n(double v) {
    if (v >= 10000) {
      return '${(v / 10000).toStringAsFixed(1)}万';
    }
    if (v == v.roundToDouble()) {
      final String s = v.round().toString();
      return _comma(s);
    }
    return v.toStringAsFixed(1);
  }

  String _comma(String s) {
    final StringBuffer b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}
