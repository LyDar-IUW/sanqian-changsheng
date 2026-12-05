import 'dart:convert';
import 'dart:io';

import 'model.dart';

/// 存档格式版本。结构变更时 +1，并在 [decodeSave] 里补迁移分支。
const int kSaveVersion = 1;

/// 存档信封：状态 + 存档时刻 + 校验。
class SaveEnvelope {
  const SaveEnvelope({
    required this.version,
    required this.savedAtMs,
    required this.state,
    required this.checksum,
  });

  final int version;
  final int savedAtMs;
  final GameState state;
  final int checksum;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': version,
        'savedAtMs': savedAtMs,
        'checksum': checksum,
        'state': state.toJson(),
      };
}

/// djb2 字符串哈希。单机游戏不需要防篡改，只需要「别读坏档」。
int checksumOf(String s) {
  var h = 5381;
  for (var i = 0; i < s.length; i++) {
    h = ((h << 5) + h + s.codeUnitAt(i)) & 0x7FFFFFFF;
  }
  return h;
}

String encodeSave(GameState state, int nowMs) {
  final String body = jsonEncode(state.toJson());
  return jsonEncode(<String, dynamic>{
    'version': kSaveVersion,
    'savedAtMs': nowMs,
    'checksum': checksumOf(body),
    'state': jsonDecode(body),
  });
}

/// 解析存档。失败一律返回 null —— 读坏档不如开新档，绝不能让游戏卡死。
SaveEnvelope? decodeSave(String raw) {
  try {
    final dynamic root = jsonDecode(raw);
    if (root is! Map<String, dynamic>) return null;
    final int version = (root['version'] as num?)?.toInt() ?? 0;
    if (version < 1 || version > kSaveVersion) return null;

    final dynamic stateJson = root['state'];
    if (stateJson is! Map<String, dynamic>) return null;

    final int expect = (root['checksum'] as num?)?.toInt() ?? -1;
    if (checksumOf(jsonEncode(stateJson)) != expect) return null;

    return SaveEnvelope(
      version: version,
      savedAtMs: (root['savedAtMs'] as num?)?.toInt() ?? 0,
      state: GameState.fromJson(stateJson),
      checksum: expect,
    );
  } catch (_) {
    return null;
  }
}

/// 存档后端。抽象出来是为了让测试用内存实现。
abstract class SaveStore {
  Future<String?> read();
  Future<void> write(String data);
  Future<void> clear();
}

class MemorySaveStore implements SaveStore {
  MemorySaveStore([this._data]);

  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String data) async => _data = data;

  @override
  Future<void> clear() async => _data = null;
}

class FileSaveStore implements SaveStore {
  FileSaveStore(this.dir);

  final Directory dir;

  File get _file => File('${dir.path}/sanqian_save.json');

  @override
  Future<String?> read() async {
    try {
      if (!await _file.exists()) return null;
      return await _file.readAsString();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String data) async {
    try {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      // 先写临时文件再改名，避免写到一半被杀进程导致坏档
      final File tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(_file.path);
    } catch (_) {
      // 存档失败不应影响游玩
    }
  }

  @override
  Future<void> clear() async {
    try {
      if (await _file.exists()) await _file.delete();
    } catch (_) {}
  }
}
