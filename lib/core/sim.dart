import 'balance.dart';
import 'mind.dart';
import 'model.dart';
import 'realm.dart';

/// 修炼结果
class TickResult {
  TickResult({required this.brokeThrough, this.newRealm = 0, this.death = false});

  final bool brokeThrough;
  final int newRealm;
  final bool death;
}

/// 纯函数模拟器：state + Δt → state。
///
/// 不依赖 UI、不依赖真实时间、不隐藏随机源。
/// 离线结算就是「用同一个 tick 跑一大批天数」，
/// 因此线上与离线永远同一套逻辑 —— 这是增量游戏最容易出 bug 的地方。
class Sim {
  const Sim._();

  /// 推进 [days] 个修仙日。
  ///
  /// [autoBreak] 为 true 时，小境圆满自动突破（默认，避免突破疲劳）；
  /// 大境之末不自动突破，交由玩家决策。
  static TickResult tick(GameState s, int days, {bool autoBreak = true}) {
    if (days <= 0 || s.isDead) return TickResult(brokeThrough: false);

    final rate = Balance.xiuweiPerDay(s.realm) * s.cultivationFactor;
    s.xiuwei += rate * days;
    s.day += days;

    // 法力自回（随境界上限比例恢复，约 30 日回满）
    s.fali = (s.fali + s.faliMax / 30 * days).clamp(0, s.faliMax).toDouble();
    // 精力恢复（约 6 日回满）
    s.jingli = (s.jingli + s.jingliMax / 6 * days).clamp(0, s.jingliMax).toDouble();

    // 心魔滋长 / 消解
    s.demon += Mind.demonGrowthPerDay(s.mind) * days;
    s.demon = s.demon.clamp(0, 100).toDouble();

    // 心魔满溢：反噬仙力
    if (s.demon >= 100) {
      s.xianli -= s.xianliMax * 0.12;
      s.demon = 88;
      s.mind = (s.mind - 3).clamp(0, 100).toDouble();
    }

    var broke = false;
    var newRealm = s.realm;

    while (autoBreak && !Realm.isMax(s.realm) && s.xiuwei >= s.xiuweiNeed) {
      // 大境之末不自动突破
      if (Realm.isBigEdge(s.realm)) break;
      s.xiuwei -= s.xiuweiNeed;
      s.realm += 1;
      s.xianli = s.xianliMax;
      s.fali = s.faliMax;
      broke = true;
      newRealm = s.realm;
    }

    s.clampAll();
    return TickResult(
      brokeThrough: broke,
      newRealm: newRealm,
      death: s.isDead,
    );
  }

  /// 离线结算：单次最多结算 [maxDays] 天，防止放置过夜后数值爆炸。
  static TickResult settleOffline(GameState s, int elapsedDays, {int maxDays = 8760}) {
    final d = elapsedDays.clamp(0, maxDays);
    return tick(s, d);
  }
}
