import 'package:flutter_test/flutter_test.dart';

import 'package:mandal/models/board.dart';
import 'package:mandal/data/seed.dart';

void main() {
  test('tohum pano ipleri ve notları içerir', () {
    final board = buildSeedBoard();
    expect(board.ropes.length, 3);
    expect(board.notesOnRope(board.ropes.first.id).isNotEmpty, true);
  });

  test('madde üstü çizme JSON gidiş-dönüşte korunur', () {
    final item = ChecklistItem(text: 'dene', struck: true);
    final round = ChecklistItem.fromJson(item.toJson());
    expect(round.struck, true);
    expect(round.text, 'dene');
  });

  test('not serbest kalınca pegged false olur', () {
    final n = Note(ropeId: 'r1');
    expect(n.pegged, true);
    n.ropeId = null;
    n.crumpled = true;
    expect(n.pegged, false);
  });
}
