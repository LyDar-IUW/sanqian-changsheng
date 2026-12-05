import 'package:flutter/foundation.dart';

import '../core/balance.dart';
import '../core/model.dart';
import '../core/realm.dart';
import '../core/rng.dart';
import '../core/sim.dart';
import '../data/content.dart';
import '../engine/event_engine.dart';
import '../data/models.dart';

/// 一局游戏的运行时。
///
/// 只做三件事：推进时间、抽事件、记流水。
/// 所有数值演算都在 [Sim] 与 [EventEngine] 里，便于单测与回放。
class GameController extends ChangeNotifier {
  GameController({required this.content, int seed = 20261206}) {
    _rng = Rng(seed);
    _engine = EventEngine(events: content.events, lexicon: content.lexicon, rng: _rng);
    state = GameState(
      xianli: 120,
      fali: 120,
      jingli: 40,
      stones: 20,
      mind: 55,
      day: 0,
    );
    state.clampAll();
  }

  final Content content;
  late final Rng _rng;
  late final EventEngine _engine;
  late GameState state;

  bool paused = false;
  final List<String> log = <String>[];
  int deathCount = 0;

  EventEngine get engine => _engine;
  Rng get rng => _rng;

  static const int daysPerSecond = 12; // 1× 档：真实 1 秒 = 12 修仙日

  /// 推进 [days] 个修仙日
  void advance(int days) {
    if (paused || state.isDead) return;
    final before = state.realm;
    final r = Sim.tick(state, days);
    if (r.brokeThrough) {
      _push('${Realm.name(before)} → ${Realm.name(state.realm)}，仙力回满。');
    }
    if (r.death) {
      deathCount++;
      _push('仙力归零。此世终。');
      paused = true;
    }
    notifyListeners();
  }

  void setSpeed(int s) {
    state.speed = s.clamp(1, 64);
    notifyListeners();
  }

  void togglePause() {
    paused = !paused;
    notifyListeners();
  }

  EventInstance? drawEvent() {
    final e = _engine.draw(state);
    if (e != null) {
      final isFortune = e.def.type == '机缘';
      state.flags['drought'] = isFortune ? 0 : (state.flags['drought'] ?? 0) + 1;
    }
    return e;
  }

  Resolution choose(EventInstance e, ChoiceDef c, Map<String, String> cache) {
    final r = _engine.resolve(state, c, cache);
    _push('${r.success ? '○' : '×'} ${e.title}·${c.text}');
    if (state.isDead) paused = true;
    notifyListeners();
    return r;
  }

  bool canAfford(ChoiceDef c) => state.stones >= c.costStones;

  /// 转生：保留本源 +1、大道印记、前世录；修为与资源清零。
  void reincarnate() {
    final legacy = Legacy(
      source: state.legacy.source + 1,
      marks: List<String>.from(state.marks),
      ancestors: <String>[
        ...state.legacy.ancestors,
        '第 ${state.legacy.ancestors.length + 1} 世 · ${state.realmName}坐化',
      ],
    );
    state = GameState(
      realm: 1,
      xianli: 120,
      fali: 120,
      jingli: 40,
      stones: 20,
      mind: (state.mind * 0.6 + 20).clamp(0, 100).toDouble(),
      demon: state.demon * 0.4,
      day: state.day,
      speed: state.speed,
      pathId: state.pathId,
      pathCoef: state.pathCoef,
      marks: <String>[],
      legacy: legacy,
    );
    state.clampAll();
    paused = false;
    _push('转生。墓藏未尽，故人已远。');
    notifyListeners();
  }

  String get sceneText {
    final int y = state.year;
    final int bi = Realm.bigIndex(state.realm);
    const List<String> seasonal = <String>[
      '山中无甲子，寒尽不知年。',
      '窗外一树花开了又谢，你才想起已许久未曾出门。',
      '夜半有风穿堂，灯焰摇了三摇，没有灭。',
      '雪落了一夜，晨起时，院里的脚印都被填平了。',
    ];
    final String season = seasonal[(state.day ~/ 90) % 4];
    final String stage;
    if (bi <= 0) {
      stage = '你尚在练气，吐纳之间，灵气如细丝入体。';
    } else if (bi <= 2) {
      stage = '丹田中的那点光，比昨日又亮了一分。';
    } else if (bi <= 4) {
      stage = '举手投足，已有几分天地相随之势。';
    } else if (bi <= 6) {
      stage = '你开始分不清，是你在呼吸，还是天地在呼吸。';
    } else if (bi <= 8) {
      stage = '劫云在千里之外聚散，像在等你。';
    } else {
      stage = '你已站在这一界的尽头。再往前，就没有路了。';
    }
    return '第 $y 年。$season\n$stage';
  }

  /// 供界面在外部改动状态后刷新（notifyListeners 为受保护成员）
  void refresh() => notifyListeners();

  void _push(String line) {
    log.insert(0, line);
    if (log.length > 60) log.removeLast();
  }

  // ── 调试 / 测试用 ──
  double get progress => (state.xiuwei / state.xiuweiNeed).clamp(0, 1).toDouble();
  String get breakChanceText {
    final p = Balance.breakthroughChance(
      mind: state.mind,
      demon: state.demon,
      realm: state.realm,
    );
    return '${(p * 100).toStringAsFixed(0)}%';
  }
}
