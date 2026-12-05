import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../game/controller.dart';
import '../glyph/glyphs.dart';
import '../theme/ink.dart';

/// 百艺：与道途正交的生活技艺。
///
/// 道途决定「你怎么修行」，百艺决定「你会做什么」。
/// 一个炼气的玩家，完全可以是九品炼丹师。
class ArtsScreen extends StatelessWidget {
  const ArtsScreen({Key? key, required this.controller}) : super(key: key);

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final List<ArtDef> arts = controller.content.arts;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.paper,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Palette.ink2),
        ),
        title: Text('百 艺', style: Palette.serif(15, height: 1.2).copyWith(letterSpacing: 4)),
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Palette.line),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
        itemCount: arts.length,
        separatorBuilder: (BuildContext _, int __) =>
            const Divider(height: 1, color: Palette.lineSoft),
        itemBuilder: (BuildContext ctx, int i) {
          final ArtDef a = arts[i];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GlyphIcon(id: a.glyph, size: 34, color: Palette.ink3),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(a.name,
                          style: Palette.serif(15, height: 1.3).copyWith(letterSpacing: 3)),
                      const SizedBox(height: 3),
                      Text(a.desc,
                          style: Palette.serif(11.5, color: Palette.muted, height: 1.7)),
                    ],
                  ),
                ),
                Text('未习', style: Palette.sans(9.5, color: Palette.line, letterSpacing: 1)),
              ],
            ),
          );
        },
      ),
    );
  }
}
