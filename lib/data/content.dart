import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// 内容包：全部来自 assets/content/*.json。
///
/// 铁律 —— 内容层不许有逻辑，逻辑层不许有文本。
/// 策划改 JSON 即可增删事件、物品、百艺，不必碰 Dart 代码。
class Content {
  Content({
    required this.events,
    required this.lexicon,
    required this.arts,
    required this.items,
  });

  final List<EventDef> events;
  final Lexicon lexicon;
  final List<ArtDef> arts;
  final Map<String, ItemDef> items;

  ItemDef? item(String id) => items[id];

  static Future<Content> load() async {
    final List<EventDef> events = <EventDef>[];
    final raw = jsonDecode(await rootBundle.loadString('assets/content/events.json'));
    for (final dynamic e in (raw as Map<String, dynamic>)['events'] as List<dynamic>) {
      events.add(EventDef.fromJson(e as Map<String, dynamic>));
    }

    final lexicon = Lexicon.fromJson(
      jsonDecode(await rootBundle.loadString('assets/content/lexicon.json')) as Map<String, dynamic>,
    );

    final artsRaw = jsonDecode(await rootBundle.loadString('assets/content/arts.json')) as Map<String, dynamic>;
    final arts = (artsRaw['arts'] as List<dynamic>)
        .map((dynamic e) => ArtDef.fromJson(e as Map<String, dynamic>))
        .toList();

    final itemsRaw = jsonDecode(await rootBundle.loadString('assets/content/items.json')) as Map<String, dynamic>;
    final items = <String, ItemDef>{};
    for (final dynamic e in itemsRaw['items'] as List<dynamic>) {
      final def = ItemDef.fromJson(e as Map<String, dynamic>);
      items[def.id] = def;
    }

    return Content(events: events, lexicon: lexicon, arts: arts, items: items);
  }
}
