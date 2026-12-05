import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/core/rng.dart';

void main() {
  test('同一种子产生同一序列（可复现）', () {
    final a = Rng(42);
    final b = Rng(42);
    for (var i = 0; i < 200; i++) {
      expect(a.d100(), b.d100());
    }
  });

  test('不同种子产生不同序列', () {
    final a = Rng(1);
    final b = Rng(2);
    var diff = 0;
    for (var i = 0; i < 100; i++) {
      if (a.d100() != b.d100()) diff++;
    }
    expect(diff, greaterThan(50));
  });

  test('取值落在闭区间内', () {
    final r = Rng(7);
    for (var i = 0; i < 500; i++) {
      final v = r.range(3, 9);
      expect(v, greaterThanOrEqualTo(3));
      expect(v, lessThanOrEqualTo(9));
    }
  });

  test('零权重永不被选中', () {
    final r = Rng(11);
    for (var i = 0; i < 300; i++) {
      expect(r.weightedIndex(<double>[0, 1, 0]), 1);
    }
  });
}
