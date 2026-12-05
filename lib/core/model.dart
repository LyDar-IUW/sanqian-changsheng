import 'balance.dart';
import 'mind.dart';
import 'realm.dart';

/// 一次转生所需保留的「遗产」。
class Legacy {
  Legacy({
    required this.source,
    required this.marks,
    required this.ancestors,
  });

  int source; // 仙道本源（命数）
  List<String> marks; // 大道印记
  List<String> ancestors; // 前世录（故人姓名 + 一句评语）

  Map<String, dynamic> toJson() => <String, dynamic>{
        'source': source,
        'marks': marks,
        'ancestors': ancestors,
      };

  static Legacy fromJson(Map<String, dynamic> j) => Legacy(
        source: (j['source'] as num?)?.toInt() ?? 1,
        marks: (j['marks'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
        ancestors: (j['ancestors'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      );
}

/// 全局玩家状态。纯数据，不含任何 UI 依赖，可被模拟器直接推进。
class GameState {
  GameState({
    this.realm = 1,
    this.xiuwei = 0,
    this.xianli = 100,
    this.fali = 100,
    this.jingli = 40,
    this.stones = 20,
    this.mind = 50,
    this.demon = 0,
    this.day = 0,
    this.speed = 1,
    this.pathId = 'lianqi',
    this.pathCoef = 1.0,
    Map<String, int>? bag,
    List<String>? marks,
    Legacy? legacy,
    Map<String, int>? flags,
  })  : bag = bag ?? <String, int>{},
        marks = marks ?? <String>[],
        legacy = legacy ?? Legacy(source: 1, marks: <String>[], ancestors: <String>[]),
        flags = flags ?? <String, int>{};

  int realm;
  double xiuwei;

  double xianli;
  double fali;
  double jingli;
  double stones;

  double mind;
  double demon;

  int day;
  int speed;
  String pathId;
  double pathCoef;

  final Map<String, int> bag;
  final List<String> marks;
  final Legacy legacy;

  /// 事件系统用的杂项计数器（距上次机缘、某事件是否发生过……）
  final Map<String, int> flags;

  // ── 派生 ───────────────────────────────────────────────
  double get xianliMax => Balance.xianliMax(realm, pathCoef);
  double get faliMax => Balance.faliMax(realm, pathCoef);
  double get jingliMax => Balance.jingliMax(realm);
  double get xiuweiNeed => Balance.xiuweiNeed(realm);
  double get cultivationFactor => Mind.cultivationFactor(mind, demon);
  double get innerHealth => Mind.innerHealth(mind, demon);
  double get power => Balance.combatPower(xianli: xianli, fali: fali, realm: realm);
  String get realmName => Realm.name(realm);
  bool get isDead => xianli <= 0;

  int get year => day ~/ 360 + 1;
  int get month => (day % 360) ~/ 30 + 1;
  int get dayOfMonth => day % 30 + 1;

  // ── 变更 ───────────────────────────────────────────────
  void clampAll() {
    xianli = xianli.clamp(0, xianliMax).toDouble();
    fali = fali.clamp(0, faliMax).toDouble();
    jingli = jingli.clamp(0, jingliMax).toDouble();
    mind = mind.clamp(0, 100).toDouble();
    demon = demon.clamp(0, 100).toDouble();
    if (stones < 0) stones = 0;
  }

  void addItem(String id, [int count = 1]) {
    bag[id] = (bag[id] ?? 0) + count;
    if (bag[id]! <= 0) bag.remove(id);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': 1,
        'realm': realm,
        'xiuwei': xiuwei,
        'xianli': xianli,
        'fali': fali,
        'jingli': jingli,
        'stones': stones,
        'mind': mind,
        'demon': demon,
        'day': day,
        'speed': speed,
        'pathId': pathId,
        'pathCoef': pathCoef,
        'bag': bag,
        'marks': marks,
        'legacy': legacy.toJson(),
        'flags': flags,
      };

  static GameState fromJson(Map<String, dynamic> j) => GameState(
        realm: (j['realm'] as num?)?.toInt() ?? 1,
        xiuwei: (j['xiuwei'] as num?)?.toDouble() ?? 0,
        xianli: (j['xianli'] as num?)?.toDouble() ?? 100,
        fali: (j['fali'] as num?)?.toDouble() ?? 100,
        jingli: (j['jingli'] as num?)?.toDouble() ?? 40,
        stones: (j['stones'] as num?)?.toDouble() ?? 0,
        mind: (j['mind'] as num?)?.toDouble() ?? 50,
        demon: (j['demon'] as num?)?.toDouble() ?? 0,
        day: (j['day'] as num?)?.toInt() ?? 0,
        speed: (j['speed'] as num?)?.toInt() ?? 1,
        pathId: j['pathId'] as String? ?? 'lianqi',
        pathCoef: (j['pathCoef'] as num?)?.toDouble() ?? 1.0,
        bag: (j['bag'] as Map<String, dynamic>? ?? <String, dynamic>{})
            .map((String k, dynamic v) => MapEntry<String, int>(k, (v as num).toInt())),
        marks: (j['marks'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
        legacy: Legacy.fromJson(j['legacy'] as Map<String, dynamic>? ?? <String, dynamic>{}),
        flags: (j['flags'] as Map<String, dynamic>? ?? <String, dynamic>{})
            .map((String k, dynamic v) => MapEntry<String, int>(k, (v as num).toInt())),
      );
}
