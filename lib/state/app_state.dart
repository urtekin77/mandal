import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/json_store.dart';
import '../models/board.dart';

/// Panonun tek kaynağı. Yapısal değişikliklerde diske (debounce) yazar.
/// Fizik (sallanma) animasyonu bunu TETİKLEMEZ; o geçici durumdur.
class AppState extends ChangeNotifier {
  AppState(this._store, this.board);

  final JsonStore _store;
  Board board;

  Timer? _saveTimer;

  static Future<AppState> create() async {
    final store = await JsonStore.open();
    final board = await store.loadBoard();
    return AppState(store, board);
  }

  String get boardPath => _store.boardPath;

  /// Diske yazmayı 600ms geciktirir (üst üste değişikliklerde tek yazma).
  void _persist() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), () {
      _store.saveBoard(board);
    });
  }

  void flush() {
    _saveTimer?.cancel();
    _store.saveBoard(board);
  }

  void changed() {
    _persist();
    notifyListeners();
  }

  // --- Madde işlemleri ---
  void toggleStrike(Note note, ChecklistItem item) {
    item.struck = !item.struck;
    changed();
  }

  void setStrike(Note note, ChecklistItem item, bool value) {
    item.struck = value;
    changed();
  }

  void addItem(Note note, String text) {
    note.items = [...note.items, ChecklistItem(text: text)];
    changed();
  }

  void editItem(ChecklistItem item, String text) {
    item.text = text;
    changed();
  }

  void deleteItem(Note note, ChecklistItem item) {
    note.items = note.items.where((e) => e.id != item.id).toList();
    changed();
  }

  // --- Kategori (ip) işlemleri ---
  /// Yeni bir kategori ekler ve kimliğini döndürür.
  RopeLine addRope(String title) {
    final rope = RopeLine(title: title.trim().isEmpty ? 'Yeni kategori' : title.trim());
    board.ropes.add(rope);
    changed();
    return rope;
  }

  void renameRope(RopeLine rope, String title) {
    if (title.trim().isEmpty) return;
    rope.title = title.trim();
    changed();
  }

  /// Kategoriyi ve üzerindeki tüm notları siler. Son kategori silinemez.
  void deleteRope(RopeLine rope) {
    if (board.ropes.length <= 1) return;
    board.ropes = board.ropes.where((r) => r.id != rope.id).toList();
    board.notes = board.notes.where((n) => n.ropeId != rope.id).toList();
    changed();
  }

  // --- Not işlemleri ---
  void addNoteToRope(String ropeId, {String title = 'Yeni not'}) {
    final maxOrder = board
        .notesOnRope(ropeId)
        .fold<double>(-1, (p, n) => n.order > p ? n.order : p);
    board.notes.add(Note(
      ropeId: ropeId,
      title: title,
      order: maxOrder + 1,
      items: [ChecklistItem(text: '...')],
    ));
    changed();
  }

  void setTitle(Note note, String title) {
    note.title = title;
    changed();
  }

  void deleteNote(Note note) {
    board.notes = board.notes.where((n) => n.id != note.id).toList();
    changed();
  }

  /// Notu bir ipe (yeniden) mandalla. [order] bırakma X'ine göre verilir.
  void pegToRope(Note note, String ropeId, double order) {
    note.ropeId = ropeId;
    note.order = order;
    note.crumpled = false;
    note.freeX = null;
    note.freeY = null;
    note.angle = 0;
    note.angVel = 0;
    changed();
  }

  /// Notu yere düşür: ipten kopar, buruş, ekran konumunu sabitle.
  void fallToFloor(Note note, double x, double y) {
    note.ropeId = null;
    note.crumpled = true;
    note.freeX = x;
    note.freeY = y;
    note.angle = 0;
    note.angVel = 0;
    changed();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _store.saveBoard(board);
    super.dispose();
  }
}
