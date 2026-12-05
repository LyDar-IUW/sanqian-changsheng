import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/core/realm.dart';

void main() {
  test('四十小境命名', () {
    expect(Realm.name(1), '练气初期');
    expect(Realm.name(4), '练气圆满');
    expect(Realm.name(5), '筑基初期');
    expect(Realm.name(8), '筑基圆满');
    expect(Realm.name(40), '真仙圆满');
  });

  test('大境之末才需要玩家决策', () {
    expect(Realm.isBigEdge(4), isTrue);
    expect(Realm.isBigEdge(8), isTrue);
    expect(Realm.isBigEdge(5), isFalse);
    expect(Realm.isBigEdge(40), isFalse); // 已至尽头
  });

  test('越界不崩', () {
    expect(Realm.name(0), '练气初期');
    expect(Realm.name(99), '真仙圆满');
  });
}
