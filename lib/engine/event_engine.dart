import '../core/model.dart';
import '../core/rng.dart';
import '../data/models.dart';

/// 一次已实例化的事件（词库已替换，可安全展示）
class EventInstance {
  EventInstance({
    required this.def,
    required this.title,
    required this.body,
  });

  final EventDef def;
  final String title;
  final String body;
}

/// 判定结果（含全部演算过程，用于向玩家「明示」）
class Resolution {
  Resolution({
    required this.success,
    required this.text,
    required this.effects,
    required this.roll,
    required this.mod,
    required this.total,
    required this.dc,
    required this.attrName,
    required this.critical,
  });

  final bool success;
  final String text;
  final List<Effect> effects;
  final int roll;
  final int mod;
  final int total;
  final int dc;
  final String attrName;
  final String critical; // '' / '大成功' / '大失败'

  bool get hasCheck => dc > 0;
}

/// 事件引擎：无 AI、无黑箱。
///
/// 四层结构 —— 模板 / 词库 / 条件 / 检定。
/// 内容量 = 模板数 × 词库熵 × 条件分支，所以作者只需写模板，玩家看到上千种面貌。
class EventEngine {
  EventEngine({
    required this.events,
    required this.lexicon,
    required Rng rng,
  }) : _rng = rng;

  final List<EventDef> events;
  final Lexicon lexicon;
  final Rng _rng;

  /// 最近一次抽取的可选事件数与权重和，供调试面板展示
  int lastPoolSize = 0;
  double lastWeightSum = 0;

  static const Map<String, String> attrNames = <String, String>{
    'mind': '心境',
    'jingli': '精力',
    'xianli': '仙力',
    'fali': '法力',
  };

  /// 动态权重：玩家读不出规则，但手感会「顺」。
  double weightFor(EventDef e, GameState s) {
    var w = e.weight;
    if (e.type == '机缘') {
      final drought = s.flags['drought'] ?? 0;
      if (drought > 40) w *= 1.6;
    }
    if (e.type == '灾劫' && s.mind < 30) {
      w *= 1.4;
    }
    if (e.type == '红尘' && s.mind >= 70) {
      w *= 1.25;
    }
    return w;
  }

  List<EventDef> poolFor(GameState s) =>
      events.where((EventDef e) => e.cond.accepts(s)).toList();

  EventDef? roll(GameState s) {
    final pool = poolFor(s);
    lastPoolSize = pool.length;
    if (pool.isEmpty) {
      lastWeightSum = 0;
      return null;
    }
    final weights = pool.map((EventDef e) => weightFor(e, s)).toList();
    lastWeightSum = weights.fold<double>(0, (double a, double b) => a + b);
    final idx = _rng.weightedIndex(weights);
    return pool[idx];
  }

  EventInstance? draw(GameState s) {
    final def = roll(s);
    if (def == null) return null;
    final cache = <String, String>{};
    return EventInstance(
      def: def,
      title: fill(def.title, cache),
      body: fill(def.body, cache),
    );
  }

  /// 词库替换。同一事件内，{place} 只会解析成同一个地名。
  String fill(String text, Map<String, String> cache) {
    return text.replaceAllMapped(RegExp(r'\{(\w+)\}'), (Match m) {
      final key = m.group(1) ?? '';
      if (cache.containsKey(key)) return cache[key]!;
      final bucket = lexicon.of(key);
      final value = bucket.isEmpty ? m.group(0)! : _rng.pick(bucket);
      cache[key] = value;
      return value;
    });
  }

  Resolution resolve(GameState s, ChoiceDef c, Map<String, String> cache) {
    final check = c.check;
    var roll = 0;
    var mod = 0;
    var total = 0;
    var dc = 0;
    var success = true;
    var critical = '';

    if (check != null) {
      dc = check.dc;
      roll = _rng.d100();
      mod = _modifier(s, check.attr);
      total = roll + mod;
      success = total >= dc;
      if (roll <= 5) {
        success = false;
        critical = '大失败';
      } else if (roll >= 96) {
        success = true;
        critical = '大成功';
      }
    }

    final outcome = success ? c.ok : (c.fail ?? c.ok);
    for (final Effect e in outcome.effects) {
      e.apply(s);
    }
    // costStones 只作「购买门槛」，真正的扣除由 effects 表达，
    // 避免同一笔灵石被扣两次。
    s.clampAll();

    return Resolution(
      success: success,
      text: fill(outcome.text, cache),
      effects: outcome.effects,
      roll: roll,
      mod: mod,
      total: total,
      dc: dc,
      attrName: attrNames[check?.attr ?? ''] ?? '',
      critical: critical,
    );
  }

  /// 修正 = floor(属性值 / 属性上限 × 20)
  int _modifier(GameState s, String attr) {
    double v;
    double max;
    switch (attr) {
      case 'mind':
        v = s.mind;
        max = 100;
        break;
      case 'jingli':
        v = s.jingli;
        max = s.jingliMax;
        break;
      case 'xianli':
        v = s.xianli;
        max = s.xianliMax;
        break;
      case 'fali':
        v = s.fali;
        max = s.faliMax;
        break;
      default:
        return 0;
    }
    if (max <= 0) return 0;
    return (v / max * 20).floor();
  }
}
