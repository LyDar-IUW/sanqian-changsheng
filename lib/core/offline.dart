import 'model.dart';
import 'realm.dart';
import 'sim.dart';

/// 一次离线结算的账单。
///
/// 「离线回来有故事」是增量游戏最缺的东西 —— 所以这份账单不只是数字，
/// 它会被渲染成一段「岁月流转」的小结。
class OfflineReport {
  const OfflineReport({
    required this.realSeconds,
    required this.days,
    required this.capped,
    required this.realmBefore,
    required this.realmAfter,
    required this.xiuweiGained,
    required this.demonDelta,
    required this.mindDelta,
    required this.xianliDelta,
  });

  final int realSeconds;
  final int days;
  final bool capped;
  final int realmBefore;
  final int realmAfter;
  final double xiuweiGained;
  final double demonDelta;
  final double mindDelta;
  final double xianliDelta;

  int get years => days ~/ 360;
  bool get meaningful => days >= 30;

  static const OfflineReport empty = OfflineReport(
    realSeconds: 0,
    days: 0,
    capped: false,
    realmBefore: 1,
    realmAfter: 1,
    xiuweiGained: 0,
    demonDelta: 0,
    mindDelta: 0,
    xianliDelta: 0,
  );

  String headline() {
    if (days < 30) return '不过盏茶工夫。';
    if (years < 1) return '你才离开 $days 日。';
    if (years < 10) return '山中无甲子，一去 $years 载。';
    if (years < 100) return '这一觉，睡去 $years 年。';
    return '世事已换了几轮。';
  }

  String realmLine() {
    if (realmAfter > realmBefore) {
      return '${Realm.name(realmBefore)} → ${Realm.name(realmAfter)}';
    }
    if (Realm.isBigEdge(realmAfter)) {
      return '修为已满，停在 ${Realm.name(realmAfter)}。下一步，要你自己定。';
    }
    return '仍在 ${Realm.name(realmAfter)}。';
  }
}

/// 离线结算器。
///
/// 规则：
///   1. 以存档时刻到现在的**真实秒数**推算修仙日；
///   2. 单次最多结算 [maxSeconds]（默认 12 小时真实时间），
///      防止关机一周后数值爆炸；
///   3. 走与在线完全相同的 [Sim.tick]，因此线上线下永远同一套逻辑。
///
/// 注意上限必须按真实时间定，不能按游戏年 —— 按 1× 档 12 修仙日/秒，
/// 真实 8 小时就是 960 游戏年，若按游戏年封顶等于只给 12 分钟。
class Offline {
  const Offline._();

  static const int daysPerSecond = 12; // 1× 档
  static const int maxSeconds = 12 * 3600; // 12 小时真实时间

  static OfflineReport settle(
    GameState s, {
    required int elapsedSeconds,
    required int speed,
    int max = maxSeconds,
  }) {
    if (elapsedSeconds <= 0 || s.isDead) return OfflineReport.empty;

    final bool capped = elapsedSeconds > max;
    final int sec = capped ? max : elapsedSeconds;
    final int days = sec * daysPerSecond * (speed < 1 ? 1 : speed);

    final int realmBefore = s.realm;
    final double xiuweiBefore = s.xiuwei;
    final double demonBefore = s.demon;
    final double mindBefore = s.mind;
    final double xianliBefore = s.xianli;

    Sim.tick(s, days);

    return OfflineReport(
      realSeconds: sec,
      days: days,
      capped: capped,
      realmBefore: realmBefore,
      realmAfter: s.realm,
      xiuweiGained: s.xiuwei - xiuweiBefore,
      demonDelta: s.demon - demonBefore,
      mindDelta: s.mind - mindBefore,
      xianliDelta: s.xianli - xianliBefore,
    );
  }
}
