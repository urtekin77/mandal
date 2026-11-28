import 'dart:convert';
import 'dart:io';

import '../models/board.dart';
import 'seed.dart';

/// Mandal'ın kalıcı yerel deposu.
///
/// Veri evi:  %USERPROFILE%\Mandal\
///   - mandal.json : panonun tamamı (ipler + notlar). Uygulama okur/yazar.
///
/// Tüm veri %100 yereldir: hesap, internet, analitik yoktur; hiçbir veri
/// dışarı gönderilmez.
class JsonStore {
  JsonStore._(this.homeDir);

  final Directory homeDir;

  File get _boardFile =>
      File('${homeDir.path}${Platform.pathSeparator}mandal.json');

  static Future<JsonStore> open() async {
    final profile = Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'] ??
        Directory.current.path;
    final dir = Directory('$profile${Platform.pathSeparator}Mandal');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return JsonStore._(dir);
  }

  String get boardPath => _boardFile.path;

  /// Panoyu yükler; dosya yoksa/bozuksa tohum panoyu kurar ve kaydeder.
  Future<Board> loadBoard() async {
    try {
      if (await _boardFile.exists()) {
        final raw = await _boardFile.readAsString();
        if (raw.trim().isNotEmpty) {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          final board = Board.fromJson(map);
          if (board.ropes.isNotEmpty) return board;
        }
      }
    } catch (_) {
      // bozuk dosya: tohuma dön
    }
    final seeded = buildSeedBoard();
    await saveBoard(seeded);
    return seeded;
  }

  Future<void> saveBoard(Board board) async {
    const encoder = JsonEncoder.withIndent('  ');
    await _boardFile.writeAsString(encoder.convert(board.toJson()));
  }
}
