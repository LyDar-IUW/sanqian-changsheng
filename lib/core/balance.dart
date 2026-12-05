import 'dart:math' as math;

/// 一条曲线，三处引用。
///
/// 原设定最大的结构性问题是「多量纲并存」：仙力上限恒为 500，
/// 而亘古墓人是 10,000，两者共用同一套敌人与仙器，无法同表比较。
/// 这里只保留一个锚点 —— 境界基准值 B(n)，其余数值都是它的倍数。
///
/// B(n) = 2.5^((n-1)/4)   // n = 1..40，每四小境 = 一重大境 = ×2.5
class Balance {
  const Balance._();

  /// 40 小境的基准曲线。练气初期 = 1，真仙圆满 ≈ 6,900。
  static double curve(int realm) =>
      math.pow(2.5, (realm - 1) / 4).toDouble();

  // ── 品质 ──────────────────────────────────────────────
  static const List<String> qualityNames = <String>['凡品', '下品', '中品', '上品', '极品'];
  static const List<double> qualityMult = <double>[1.0, 1.8, 3.2, 5.6, 10.0];

  // ── 三围上限 ──────────────────────────────────────────
  static double xianliMax(int realm, double pathCoef) =>
      _round(100 * curve(realm) * pathCoef);

  static double faliMax(int realm, double pathCoef) =>
      _round(100 * curve(realm) * pathCoef);

  /// 精力：不随境界暴涨，只做小幅成长，避免行动点膨胀。
  static double jingliMax(int realm) =>
      _round((40 + 10 * math.pow(curve(realm), 0.18)).toDouble());

  // ── 修为 ──────────────────────────────────────────────
  /// 每日灵气产出（未计心境与道途修正）
  static double xiuweiPerDay(int realm) => math.pow(curve(realm), 0.5).toDouble();

  /// 按 1× 流速（12 修仙日 / 秒）折算，填满一境约需 45·1.09^(n-1) 秒。
  /// 首轮 40 小境合计约 4 小时，随转生加成逐步缩短。
  static double daysToNext(int realm) =>
      540 * math.pow(1.09, (realm - 1).toDouble()).toDouble();

  static double xiuweiNeed(int realm) => xiuweiPerDay(realm) * daysToNext(realm);

  // ── 战斗 ──────────────────────────────────────────────
  /// 伤害 = 法力消耗 × 品阶系数。
  ///
  /// 注意：**这里不再乘境界系数**。因为法力上限本身 ∝ curve(n)，
  /// 若伤害再乘一次，会变成平方增长，导致高境界一击必杀。
  /// 让境界通过「法力上限」这一个入口生效，血线与伤害才能同速增长。
  static double damage(double faliCost, int quality) {
    final q = quality.clamp(0, qualityMult.length - 1);
    return faliCost * qualityMult[q];
  }

  /// 综合战力，用于危险预警（不是精确值，只用于给玩家判断依据）
  static double combatPower({
    required double xianli,
    required double fali,
    required int realm,
  }) =>
      xianli * 0.55 + fali * 0.25 + 10 * curve(realm);

  // ── 突破 ──────────────────────────────────────────────
  /// 大境突破成功率。小境自动成功，不调用此函数。
  static double breakthroughChance({
    required double mind,
    required double demon,
    required int realm,
    double itemBonus = 0,
    double markBonus = 0,
  }) {
    final base = 0.46 + (mind - 50) * 0.004 + itemBonus + markBonus;
    final penalty = demon * 0.0035 + (realm - 1) * 0.004;
    return (base - penalty).clamp(0.05, 0.92);
  }

  static double _round(double v) => (v * 10).roundToDouble() / 10;
}

/// 进入危险节点前的预警信息。
///
/// 即死规则下，玩家可以死，但不能死得莫名其妙。
/// 因此所有致死判定必须事前可见 —— 这是用「信息透明」替代 GM 的仁慈。
class DangerForecast {
  const DangerForecast({
    required this.stars,
    required this.powerMin,
    required this.powerMax,
    required this.escapeChance,
    required this.advice,
  });

  final int stars; // 1..5
  final double powerMin;
  final double powerMax;
  final double escapeChance;
  final String advice;

  static DangerForecast assess({
    required double playerPower,
    required double threatPower,
    required double jingli,
    required double jingliMax,
  }) {
    final ratio = threatPower / (playerPower <= 0 ? 1 : playerPower);
    var stars = 1;
    if (ratio >= 0.8) stars = 2;
    if (ratio >= 1.15) stars = 3;
    if (ratio >= 1.6) stars = 4;
    if (ratio >= 2.4) stars = 5;

    final escape = (0.92 - (ratio - 1) * 0.35 + (jingli / jingliMax) * 0.1)
        .clamp(0.05, 0.95)
        .toDouble();

    String advice;
    if (stars <= 2) {
      advice = '可战。';
    } else if (stars == 3) {
      advice = '势均，胜负在术法与丹药。';
    } else if (stars == 4) {
      advice = '凶险。若无十足把握，留退路。';
    } else {
      advice = '九死一生。退，不丢人。';
    }

    return DangerForecast(
      stars: stars,
      powerMin: threatPower * 0.85,
      powerMax: threatPower * 1.15,
      escapeChance: escape,
      advice: advice,
    );
  }
}
