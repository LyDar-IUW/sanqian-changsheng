/// 境界体系：十重大境 × 四小境 = 40 阶。
///
/// 原设定在此处自相矛盾（「真仙之后才分四小境」vs 示例「练气初期」），
/// 本项目定为：**每一重大境都分初期 / 中期 / 后期 / 圆满**。
class Realm {
  const Realm._();

  static const List<String> big = <String>[
    '练气', '筑基', '金丹', '元婴', '化神',
    '合道', '大乘', '渡劫天尊', '仙', '真仙',
  ];

  static const List<String> sub = <String>['初期', '中期', '后期', '圆满'];

  static const int max = 40;

  /// 1..40 -> 「筑基后期」
  static String name(int n) {
    final i = (n - 1).clamp(0, max - 1);
    return '${big[i ~/ 4]}${sub[i % 4]}';
  }

  /// 大境序号（0 起）
  static int bigIndex(int n) => ((n - 1).clamp(0, max - 1)) ~/ 4;

  /// 是否处于大境之末（圆满），突破后进入下一重大境
  static bool isBigEdge(int n) => n % 4 == 0 && n < max;

  static bool isMax(int n) => n >= max;
}
