/// 心境：长生者独有的心灵境界（0..100）。
///
/// 它不是一个装饰性的数字，而是四个系统的总开关：
///   一、心魔   —— 低心境滋生心魔，心魔满则触发心魔劫
///   二、修炼   —— 心境决定灵气吸纳效率
///   三、处世观 —— 影响 NPC 初始态度、抉择的判定修正
///   四、内心健康度 —— 派生值，长期低心境会不可逆地损伤
class Mind {
  const Mind._();

  /// 修炼效率倍率：0.60 ~ 1.15
  static double cultivationFactor(double mind, double demon) {
    final m = (0.60 + mind / 100 * 0.55);
    final d = 1 - demon / 160; // 心魔最高削减 62.5%
    return (m * d).clamp(0.15, 1.15).toDouble();
  }

  /// 心魔每日滋生速率。心境 50 以上几乎不生，以下加速。
  static double demonGrowthPerDay(double mind) {
    if (mind >= 55) return -0.004; // 高心境缓慢消解心魔
    return (55 - mind) / 55 * 0.05;
  }

  /// 处世观修正：-1.0（冷漠孤僻）~ +1.0（温厚可亲）
  static double socialBias(double mind) => ((mind - 50) / 50).clamp(-1.0, 1.0).toDouble();

  /// 内心健康度（派生，0..100）。心境高而心魔重，也会致病。
  static double innerHealth(double mind, double demon) =>
      (mind * 0.82 + 18 - demon * 0.65).clamp(0, 100).toDouble();

  /// 处世观的文字表达（朦胧数值的呈现方式）
  static String socialLabel(double mind) {
    if (mind >= 85) return '澄明';
    if (mind >= 70) return '平和';
    if (mind >= 55) return '如常';
    if (mind >= 40) return '微澜';
    if (mind >= 25) return '郁结';
    return '枯寂';
  }

  static String healthLabel(double health) {
    if (health >= 80) return '安泰';
    if (health >= 60) return '尚可';
    if (health >= 40) return '疲敝';
    if (health >= 20) return '沉疴';
    return '濒溃';
  }
}
