import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'core/save.dart';
import 'data/content.dart';
import 'game/controller.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/ink.dart';

class SanqianApp extends StatelessWidget {
  const SanqianApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '三千长生·叠世录',
      debugShowCheckedModeBanner: false,
      theme: Palette.theme(),
      home: const _Boot(),
    );
  }
}

/// 启动：载入内容 → 建档 → 读档 → 结算离线。
class _Boot extends StatefulWidget {
  const _Boot({Key? key}) : super(key: key);

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late final Future<GameController> _future;

  @override
  void initState() {
    super.initState();
    _future = _prepare();
  }

  Future<GameController> _prepare() async {
    final Content content = await Content.load();

    // Web 预览没有应用私有目录，退化为内存存档，保证能跑起来。
    SaveStore store;
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      store = FileSaveStore(dir);
    } catch (_) {
      store = MemorySaveStore();
    }

    final GameController c = GameController(content: content, store: store);
    final bool loaded = await c.load();
    if (loaded) {
      c.pendingOffline = await c.settleOffline();
      await c.save();
    }
    return c;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GameController>(
      future: _future,
      builder: (BuildContext ctx, AsyncSnapshot<GameController> snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('启动失败\n${snap.error}',
                    style: Palette.serif(14, color: Palette.red)),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 1.2, color: Palette.muted),
              ),
            ),
          );
        }
        return HomeScreen(controller: snap.data!);
      },
    );
  }
}
