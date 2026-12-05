/// 确定性伪随机源（xorshift128）。
///
/// 全游戏共用同一个 Rng：同一种子 + 同一操作序列 = 同一结果。
/// 这让「战斗重放」「Bug 复现」「玩家间分享种子」成为可能，
/// 也是无 AI 方案可测试性的基础。
class Rng {
  late int _x;
  late int _y;
  late int _z;
  late int _w;

  Rng(int seed) {
    final mix = (seed & 0xFFFFFFFF) == 0 ? 1 : (seed & 0xFFFFFFFF);
    _x = mix;
    _y = (mix * 1812433253 + 1) & 0xFFFFFFFF;
    _z = (mix * 1812433253 + 2) & 0xFFFFFFFF;
    _w = (mix * 1812433253 + 3) & 0xFFFFFFFF;
    for (var i = 0; i < 16; i++) {
      _next();
    }
  }

  int _next() {
    var t = _x;
    final s = _w;
    _x = _y;
    _y = _z;
    _z = s;
    t ^= (t << 11) & 0xFFFFFFFF;
    t ^= t >> 8;
    _w = (t ^ s ^ (s >> 19)) & 0xFFFFFFFF;
    return _w;
  }

  /// [0,1)
  double nextDouble() => _next() / 4294967296.0;

  /// 闭区间 [min,max]
  int range(int min, int max) {
    if (max <= min) return min;
    return min + (nextDouble() * (max - min + 1)).floor();
  }

  /// 1..100
  int d100() => range(1, 100);

  bool chance(double p) => nextDouble() < p;

  T pick<T>(List<T> list) {
    if (list.isEmpty) {
      throw ArgumentError('Rng.pick 收到空列表');
    }
    return list[(nextDouble() * list.length).floor() % list.length];
  }

  /// 按权重抽取，返回下标。权重非负，全 0 时退化为均匀。
  int weightedIndex(List<double> weights) {
    var total = 0.0;
    for (final w in weights) {
      total += w < 0 ? 0 : w;
    }
    if (total <= 0) {
      return range(0, weights.length - 1);
    }
    var roll = nextDouble() * total;
    for (var i = 0; i < weights.length; i++) {
      final w = weights[i] < 0 ? 0.0 : weights[i];
      roll -= w;
      if (roll <= 0) return i;
    }
    return weights.length - 1;
  }
}
