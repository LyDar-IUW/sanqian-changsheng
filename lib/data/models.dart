import '../core/model.dart';

/// 判定条件。全部数据驱动（JSON），策划可直接改，不必碰代码。
class Cond {
  Cond({
    this.realmMin = 1,
    this.realmMax = 40,
    this.mindMin = 0,
    this.mindMax = 100,
    this.paths = const <String>[],
    this.flagMin = const <String, int>{},
    this.flagMax = const <String, int>{},
  });

  final int realmMin;
  final int realmMax;
  final double mindMin;
  final double mindMax;
  final List<String> paths;
  final Map<String, int> flagMin;
  final Map<String, int> flagMax;

  bool accepts(GameState s) {
    if (s.realm < realmMin || s.realm > realmMax) return false;
    if (s.mind < mindMin || s.mind > mindMax) return false;
    if (paths.isNotEmpty && !paths.contains(s.pathId)) return false;
    for (final entry in flagMin.entries) {
      if ((s.flags[entry.key] ?? 0) < entry.value) return false;
    }
    for (final entry in flagMax.entries) {
      if ((s.flags[entry.key] ?? 0) > entry.value) return false;
    }
    return true;
  }

  static Cond fromJson(Map<String, dynamic>? j) {
    if (j == null) return Cond();
    return Cond(
      realmMin: (j['realmMin'] as num?)?.toInt() ?? 1,
      realmMax: (j['realmMax'] as num?)?.toInt() ?? 40,
      mindMin: (j['mindMin'] as num?)?.toDouble() ?? 0,
      mindMax: (j['mindMax'] as num?)?.toDouble() ?? 100,
      paths: (j['paths'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      flagMin: _intMap(j['flagMin']),
      flagMax: _intMap(j['flagMax']),
    );
  }

  static Map<String, int> _intMap(dynamic raw) {
    if (raw is! Map) return <String, int>{};
    return raw.map((dynamic k, dynamic v) =>
        MapEntry<String, int>(k.toString(), (v as num).toInt()));
  }
}

class CheckDef {
  const CheckDef({required this.attr, required this.dc});

  final String attr; // mind / jingli / xianli / fali
  final int dc;

  static CheckDef? fromJson(Map<String, dynamic>? j) {
    if (j == null) return null;
    return CheckDef(
      attr: j['attr'] as String? ?? 'mind',
      dc: (j['dc'] as num?)?.toInt() ?? 50,
    );
  }
}

class Effect {
  const Effect({required this.kind, this.value = 0, this.id = '', this.count = 1});

  final String kind; // xianli/fali/jingli/stones/mind/demon/item/mark/flag
  final double value;
  final String id;
  final int count;

  void apply(GameState s) {
    switch (kind) {
      case 'xianli':
        s.xianli += value;
        break;
      case 'fali':
        s.fali += value;
        break;
      case 'jingli':
        s.jingli += value;
        break;
      case 'stones':
        s.stones += value;
        break;
      case 'mind':
        s.mind += value;
        break;
      case 'demon':
        s.demon += value;
        break;
      case 'item':
        s.addItem(id, count);
        break;
      case 'mark':
        if (!s.marks.contains(id)) s.marks.add(id);
        break;
      case 'flag':
        s.flags[id] = (s.flags[id] ?? 0) + count;
        break;
    }
    s.clampAll();
  }

  String get label {
    switch (kind) {
      case 'xianli':
        return '仙力 ${_signed(value)}';
      case 'fali':
        return '法力 ${_signed(value)}';
      case 'jingli':
        return '精力 ${_signed(value)}';
      case 'stones':
        return '灵石 ${_signed(value)}';
      case 'mind':
        return '心境 ${_signed(value)}';
      case 'demon':
        return '心魔 ${_signed(value)}';
      case 'item':
        return '获得 $id×$count';
      case 'mark':
        return '印记 $id';
      default:
        return kind;
    }
  }

  static String _signed(double v) => v >= 0 ? '+${v.toStringAsFixed(0)}' : v.toStringAsFixed(0);

  static Effect fromJson(Map<String, dynamic> j) => Effect(
        kind: j['k'] as String? ?? 'flag',
        value: (j['v'] as num?)?.toDouble() ?? 0,
        id: j['id'] as String? ?? '',
        count: (j['n'] as num?)?.toInt() ?? 1,
      );
}

class Outcome {
  Outcome({required this.text, required this.effects});

  final String text;
  final List<Effect> effects;

  static Outcome fromJson(Map<String, dynamic>? j) {
    if (j == null) return Outcome(text: '', effects: const <Effect>[]);
    return Outcome(
      text: j['text'] as String? ?? '',
      effects: (j['effects'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic e) => Effect.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ChoiceDef {
  ChoiceDef({
    required this.text,
    this.check,
    this.costStones = 0,
    required this.ok,
    this.fail,
  });

  final String text;
  final CheckDef? check;
  /// 购买门槛：仅用于「是否买得起」的判断，实际扣除写在 effects 里
  final int costStones;
  final Outcome ok;
  final Outcome? fail;

  static ChoiceDef fromJson(Map<String, dynamic> j) => ChoiceDef(
        text: j['text'] as String? ?? '',
        check: CheckDef.fromJson(j['check'] as Map<String, dynamic>?),
        costStones: (j['cost'] as num?)?.toInt() ?? 0,
        ok: Outcome.fromJson(j['ok'] as Map<String, dynamic>?),
        fail: j['fail'] == null ? null : Outcome.fromJson(j['fail'] as Map<String, dynamic>),
      );
}

class EventDef {
  EventDef({
    required this.id,
    required this.type,
    required this.weight,
    required this.cond,
    required this.title,
    required this.body,
    required this.choices,
    this.region = '',
  });

  final String id;
  final String type; // 机缘 / 灾劫 / 红尘 / 秘闻 / 交易
  final double weight;
  final Cond cond;
  final String title;
  final String body;
  final List<ChoiceDef> choices;
  final String region;

  static EventDef fromJson(Map<String, dynamic> j) => EventDef(
        id: j['id'] as String? ?? '',
        type: j['type'] as String? ?? '机缘',
        weight: (j['weight'] as num?)?.toDouble() ?? 10,
        cond: Cond.fromJson(j['cond'] as Map<String, dynamic>?),
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        region: j['region'] as String? ?? '',
        choices: (j['choices'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic c) => ChoiceDef.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
}

/// 词库：让 60 个模板呈现出上千种面貌。
class Lexicon {
  Lexicon(this.buckets);

  final Map<String, List<String>> buckets;

  List<String> of(String key) => buckets[key] ?? const <String>[];

  static Lexicon fromJson(Map<String, dynamic> j) {
    final map = <String, List<String>>{};
    j.forEach((String k, dynamic v) {
      if (v is List) map[k] = v.map((dynamic e) => e.toString()).toList();
    });
    return Lexicon(map);
  }
}

class ArtDef {
  const ArtDef({required this.id, required this.name, required this.desc, required this.glyph});

  final String id;
  final String name;
  final String desc;
  final String glyph;

  static ArtDef fromJson(Map<String, dynamic> j) => ArtDef(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        desc: j['desc'] as String? ?? '',
        glyph: j['glyph'] as String? ?? 'dadao',
      );
}

class ItemDef {
  const ItemDef({
    required this.id,
    required this.name,
    required this.glyph,
    required this.category,
    required this.quality,
    required this.desc,
  });

  final String id;
  final String name;
  final String glyph;
  final String category;
  final int quality; // 0..4
  final String desc;

  static ItemDef fromJson(Map<String, dynamic> j) => ItemDef(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        glyph: j['glyph'] as String? ?? 'danyao',
        category: j['category'] as String? ?? '杂项',
        quality: (j['quality'] as num?)?.toInt() ?? 0,
        desc: j['desc'] as String? ?? '',
      );
}
