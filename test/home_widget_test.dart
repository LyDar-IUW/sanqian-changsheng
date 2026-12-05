import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/data/content.dart';
import 'package:sanqian_changsheng/data/models.dart';
import 'package:sanqian_changsheng/game/controller.dart';
import 'package:sanqian_changsheng/ui/screens/home_screen.dart';
import 'package:sanqian_changsheng/ui/theme/ink.dart';

Content _content() => Content(
      events: <EventDef>[],
      lexicon: Lexicon(<String, List<String>>{}),
      arts: <ArtDef>[],
      items: <String, ItemDef>{},
    );

void main() {
  testWidgets('主界面在手机视口内完整渲染，无溢出', (WidgetTester tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(1170, 2532); // 390x844 @3x
    tester.binding.window.devicePixelRatioTestValue = 3.0;
    addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
    addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);

    final controller = GameController(content: _content());
    await tester.pumpWidget(MaterialApp(
      theme: Palette.theme(),
      home: HomeScreen(controller: controller),
    ));
    await tester.pump();

    // 顶部
    expect(find.text('练气初期'), findsOneWidget);
    expect(find.text('修为'), findsOneWidget);
    // 身
    expect(find.text('仙力'), findsOneWidget);
    expect(find.text('法力'), findsOneWidget);
    expect(find.text('精力'), findsOneWidget);
    expect(find.text('灵石'), findsOneWidget);
    // 心
    expect(find.text('心境'), findsOneWidget);
    expect(find.text('心魔'), findsOneWidget);
    // 底
    expect(find.text('游 历'), findsOneWidget);
    expect(find.text('百 艺'), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('时间推进后境界与年份会变化', (WidgetTester tester) async {
    final controller = GameController(content: _content());
    await tester.pumpWidget(MaterialApp(home: HomeScreen(controller: controller)));
    await tester.pump();

    final before = controller.state.realm;
    controller.advance(100000);
    await tester.pump();
    expect(controller.state.realm, greaterThan(before));
    expect(controller.state.day, greaterThan(0));

    await tester.pumpWidget(const SizedBox());
  });
}
