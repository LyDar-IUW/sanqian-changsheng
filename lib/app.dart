import 'package:flutter/material.dart';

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

class _Boot extends StatefulWidget {
  const _Boot({Key? key}) : super(key: key);

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late final Future<Content> _future;
  GameController? _controller;

  @override
  void initState() {
    super.initState();
    _future = Content.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Content>(
      future: _future,
      builder: (BuildContext ctx, AsyncSnapshot<Content> snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('内容载入失败\n${snap.error}', style: Palette.serif(14, color: Palette.red)),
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
        _controller ??= GameController(content: snap.data!);
        return HomeScreen(controller: _controller!);
      },
    );
  }
}
