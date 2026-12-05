import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/core/model.dart';
import 'package:sanqian_changsheng/core/offline.dart';
import 'package:sanqian_changsheng/core/save.dart';

void main() {
  test('存档往返：状态完整还原', () {
    final s = GameState(realm: 13, xianli: 777, stones: 520, mind: 71, demon: 12);
    s.addItem('dantai', 3);
    s.marks.add('雷意');
    s.legacy.source = 2;

    final env = decodeSave(encodeSave(s, 1700000000000))!;
    final r = env.state;
    expect(env.version, kSaveVersion);
    expect(env.savedAtMs, 1700000000000);
    expect(r.realm, 13);
    expect(r.xianli, 777);
    expect(r.stones, 520);
    expect(r.mind, 71);
    expect(r.demon, 12);
    expect(r.bag['dantai'], 3);
    expect(r.marks, contains('雷意'));
    expect(r.legacy.source, 2);
  });

  test('坏档一律返回 null，绝不让游戏卡死', () {
    expect(decodeSave(''), isNull);
    expect(decodeSave('not json'), isNull);
    expect(decodeSave('{"version":1}'), isNull);
    // 校验和不匹配
    final good = encodeSave(GameState(), 1);
    final tampered = good.replaceFirst('"realm":1', '"realm":40');
    expect(decodeSave(tampered), isNull);
  });

  test('离线上限按真实时间封顶 12 小时', () {
    final s = GameState(realm: 1);
    final r = Offline.settle(s, elapsedSeconds: 3600 * 100, speed: 1);
    expect(r.capped, isTrue);
    expect(r.realSeconds, Offline.maxSeconds);
    expect(r.days, Offline.maxSeconds * 12);
  });

  test('离线 8 小时：修为增长、境界可能上升、账单可读', () {
    final s = GameState(realm: 1);
    final r = Offline.settle(s, elapsedSeconds: 8 * 3600, speed: 1);
    expect(r.capped, isFalse);
    expect(r.realSeconds, 8 * 3600);
    expect(r.days, 8 * 3600 * 12);
    expect(r.meaningful, isTrue);
    expect(r.realmAfter, greaterThanOrEqualTo(r.realmBefore));
    expect(r.headline(), isNotEmpty);
  });

  test('时间倒退或为零：不结算', () {
    final s = GameState();
    expect(Offline.settle(s, elapsedSeconds: 0, speed: 1).days, 0);
    expect(Offline.settle(s, elapsedSeconds: -500, speed: 1).days, 0);
  });

  test('倍速档位会放大离线天数', () {
    final a = GameState();
    final b = GameState();
    final ra = Offline.settle(a, elapsedSeconds: 3600, speed: 1);
    final rb = Offline.settle(b, elapsedSeconds: 3600, speed: 4);
    expect(rb.days, ra.days * 4);
  });

  test('存档后端：写入即读回', () async {
    final store = MemorySaveStore();
    expect(await store.read(), isNull);
    await store.write('abc');
    expect(await store.read(), 'abc');
    await store.clear();
    expect(await store.read(), isNull);
  });
}
