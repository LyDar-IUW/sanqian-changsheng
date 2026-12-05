import 'package:flutter_test/flutter_test.dart';
import 'package:sanqian_changsheng/core/balance.dart';

void main() {
  test('基准曲线：四小境 = 一重大境 = 2.5 倍', () {
    expect(Balance.curve(1), closeTo(1.0, 1e-9));
    expect(Balance.curve(5), closeTo(2.5, 1e-9));
    expect(Balance.curve(9), closeTo(6.25, 1e-9));
  });

  test('仙力上限单调递增，且练气初期为 100', () {
    expect(Balance.xianliMax(1, 1.0), closeTo(100, 0.01));
    var prev = 0.0;
    for (var n = 1; n <= 40; n++) {
      final v = Balance.xianliMax(n, 1.0);
      expect(v, greaterThan(prev));
      prev = v;
    }
  });

  test('伤害只随法力消耗与品阶增长，不再二次乘境界', () {
    expect(Balance.damage(100, 0), closeTo(100, 1e-9));
    expect(Balance.damage(100, 4), closeTo(1000, 1e-9));
    // 同一门法术在不同境界的伤害差，应完全来自法力上限（∝ curve）
    final double low = Balance.damage(50, 2);
    final double high = Balance.damage(50 * Balance.curve(40), 2);
    expect(high / low, closeTo(Balance.curve(40), 1e-6));
  });

  test('突破成功率被夹在 5% ~ 92%', () {
    expect(
      Balance.breakthroughChance(mind: 100, demon: 0, realm: 1),
      lessThanOrEqualTo(0.92),
    );
    expect(
      Balance.breakthroughChance(mind: 0, demon: 100, realm: 40),
      greaterThanOrEqualTo(0.05),
    );
  });

  test('危险预警星级随敌我战力比上升', () {
    final weak = DangerForecast.assess(
        playerPower: 1000, threatPower: 300, jingli: 40, jingliMax: 40);
    final deadly = DangerForecast.assess(
        playerPower: 1000, threatPower: 2600, jingli: 40, jingliMax: 40);
    expect(weak.stars, lessThan(deadly.stars));
    expect(deadly.escapeChance, lessThan(weak.escapeChance));
  });
}
