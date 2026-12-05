import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/core/model.dart';
import 'package:sanqian_changsheng/core/rng.dart';
import 'package:sanqian_changsheng/data/models.dart';
import 'package:sanqian_changsheng/engine/event_engine.dart';

EventDef _ev({
  required String id,
  required String type,
  required double weight,
  Cond? cond,
  required List<ChoiceDef> choices,
}) =>
    EventDef(
      id: id,
      type: type,
      weight: weight,
      cond: cond ?? Cond(),
      title: '{place}·试',
      body: '在{place}遇到{person}。',
      choices: choices,
    );

void main() {
  final lexicon = Lexicon(<String, List<String>>{
    'place': <String>['落霞城'],
    'person': <String>['李青莲'],
  });

  test('条件过滤：低境界抽不到高境界事件', () {
    final engine = EventEngine(
      events: <EventDef>[
        _ev(id: 'a', type: '机缘', weight: 10, choices: <ChoiceDef>[]),
        _ev(
          id: 'b',
          type: '灾劫',
          weight: 10,
          cond: Cond(realmMin: 20),
          choices: <ChoiceDef>[],
        ),
      ],
      lexicon: lexicon,
      rng: Rng(1),
    );
    final s = GameState(realm: 3);
    expect(engine.poolFor(s).length, 1);
    expect(engine.poolFor(s).first.id, 'a');

    s.realm = 25;
    expect(engine.poolFor(s).length, 2);
  });

  test('词库替换：同一事件内占位符一致', () {
    final engine = EventEngine(
      events: <EventDef>[],
      lexicon: lexicon,
      rng: Rng(1),
    );
    final cache = <String, String>{};
    final t = engine.fill('{place}与{place}', cache);
    expect(t, '落霞城与落霞城');
  });

  test('判定与效果落地', () {
    final engine = EventEngine(
      events: <EventDef>[],
      lexicon: lexicon,
      rng: Rng(9),
    );
    final choice = ChoiceDef(
      text: '取之',
      check: const CheckDef(attr: 'mind', dc: 40),
      ok: Outcome(text: '得手', effects: <Effect>[
        const Effect(kind: 'xianli', value: 100),
        const Effect(kind: 'item', id: 'dantai'),
      ]),
      fail: Outcome(text: '失手', effects: <Effect>[
        const Effect(kind: 'xianli', value: -50),
      ]),
    );

    final s = GameState(realm: 5, mind: 80, xianli: 200);
    final before = s.xianli;
    final r = engine.resolve(s, choice, <String, String>{});

    if (r.success) {
      expect(s.xianli, greaterThan(before));
      expect(s.bag['dantai'], 1);
    } else {
      expect(s.xianli, lessThan(before));
    }
    expect(r.total, r.roll + r.mod);
  });

  test('灵石不足由调用方拦截（cost 不被重复扣除）', () {
    final engine = EventEngine(events: <EventDef>[], lexicon: lexicon, rng: Rng(3));
    final choice = ChoiceDef(
      text: '买',
      costStones: 600,
      ok: Outcome(text: '成交', effects: <Effect>[
        const Effect(kind: 'stones', value: -600),
      ]),
    );
    final s = GameState(stones: 1000);
    engine.resolve(s, choice, <String, String>{});
    expect(s.stones, 400); // 只扣一次
  });

  test('心境低时灾劫权重上浮', () {
    final engine = EventEngine(
      events: <EventDef>[],
      lexicon: lexicon,
      rng: Rng(1),
    );
    final zai = _ev(id: 'z', type: '灾劫', weight: 10, choices: <ChoiceDef>[]);
    final calm = GameState(mind: 80);
    final dark = GameState(mind: 20);
    expect(engine.weightFor(zai, dark), greaterThan(engine.weightFor(zai, calm)));
  });
}
