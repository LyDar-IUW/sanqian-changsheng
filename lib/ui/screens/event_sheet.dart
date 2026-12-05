import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../engine/event_engine.dart';
import '../../game/controller.dart';
import '../theme/ink.dart';

const Map<String, Color> kTypeColor = <String, Color>{
  '机缘': Palette.jade,
  '灾劫': Palette.red,
  '红尘': Palette.azure,
  '秘闻': Palette.gold,
  '交易': Palette.ink3,
};

Future<void> showEventSheet(
  BuildContext context,
  GameController controller,
  EventInstance instance,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Palette.ink.withOpacity(0.35),
    builder: (BuildContext _) => _EventSheet(controller: controller, instance: instance),
  );
}

class _EventSheet extends StatefulWidget {
  const _EventSheet({required this.controller, required this.instance});

  final GameController controller;
  final EventInstance instance;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  Resolution? _res;
  final Map<String, String> _cache = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final double h = MediaQuery.of(context).size.height;
    return Container(
      constraints: BoxConstraints(maxHeight: h * 0.9),
      decoration: const BoxDecoration(
        color: Palette.paper2,
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(width: 34, height: 2, color: Palette.line),
              ),
              const SizedBox(height: 18),
              _tag(),
              const SizedBox(height: 10),
              Text(widget.instance.title, style: Palette.serif(19, height: 1.4)),
              const SizedBox(height: 12),
              Text(widget.instance.body, style: Palette.serif(13.5, color: Palette.ink2, height: 1.95)),
              const SizedBox(height: 18),
              if (_res == null) ..._choices() else _result(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag() {
    final Color c = kTypeColor[widget.instance.def.type] ?? Palette.ink3;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      color: c,
      child: Text(
        widget.instance.def.type,
        style: Palette.sans(10, color: Palette.paper, letterSpacing: 2),
      ),
    );
  }

  List<Widget> _choices() {
    final List<Widget> out = <Widget>[];
    for (var i = 0; i < widget.instance.def.choices.length; i++) {
      final ChoiceDef c = widget.instance.def.choices[i];
      final bool afford = widget.controller.canAfford(c);
      out.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: afford ? () => _pick(c) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: afford ? Palette.paper : Palette.paper.withOpacity(0.4),
              border: Border.all(color: Palette.line),
            ),
            child: Row(
              children: <Widget>[
                Text('${const <String>['一','二','三','四','五'][i]}、', style: Palette.serif(13.5, color: Palette.muted)),
                Expanded(child: Text(c.text, style: Palette.serif(13.5, color: Palette.ink2))),
                Text(
                  c.check == null
                      ? '无判定'
                      : '难度 ${c.check!.dc}${c.costStones > 0 ? ' · ${c.costStones}石' : ''}',
                  style: Palette.sans(10, color: Palette.muted, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),
      ));
    }
    return out;
  }

  void _pick(ChoiceDef c) {
    final Resolution r = widget.controller.choose(widget.instance, c, _cache);
    setState(() => _res = r);
  }

  Widget _result() {
    final Resolution r = _res!;
    final Color vc = r.hasCheck
        ? (r.success ? Palette.jade : Palette.red)
        : Palette.ink3;
    final String verdict = r.hasCheck
        ? (r.success ? '判 定 成 功' : '判 定 失 败')
        : '已 作 选 择';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Palette.paper,
            border: Border.all(color: Palette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(verdict,
                  style: Palette.sans(10.5, color: vc, letterSpacing: 3)),
              const SizedBox(height: 8),
              Text(r.text, style: Palette.serif(13, color: Palette.ink2, height: 1.9)),
              if (r.effects.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: r.effects.map((Effect e) {
                    final bool up = e.value >= 0;
                    final Color c = e.kind == 'item' || e.kind == 'mark'
                        ? Palette.gold
                        : (up ? Palette.jade : Palette.red);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(border: Border.all(color: c.withOpacity(0.5))),
                      child: Text(e.label, style: Palette.sans(10, color: c, letterSpacing: 0.5)),
                    );
                  }).toList(),
                ),
              ],
              if (r.hasCheck) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  '投骰 ${r.roll} + 修正 ${r.mod}（${r.attrName}）= ${r.total}'
                  ' ${r.total >= r.dc ? '≥' : '<'} 难度 ${r.dc}'
                  '${r.critical.isEmpty ? '' : '　· ${r.critical}'}',
                  style: Palette.sans(9.5, color: Palette.muted, letterSpacing: 0.2),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              backgroundColor: Palette.ink,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              shape: const RoundedRectangleBorder(),
            ),
            child: Text('收 起', style: Palette.serif(12.5, color: Palette.paper, height: 1.2)),
          ),
        ),
      ],
    );
  }
}
