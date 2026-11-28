import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Bir notun içindeki tek satır / yapılacak madde.
/// [struck] = üstü çizili (yapıldı) durumu.
class ChecklistItem {
  ChecklistItem({String? id, required this.text, this.struck = false})
      : id = id ?? _uuid.v4();

  final String id;
  String text;
  bool struck;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'struck': struck,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String?,
        text: (j['text'] ?? '') as String,
        struck: (j['struck'] ?? false) as bool,
      );
}

/// Çamaşır ipine asılan bir kâğıt not.
///
/// [ropeId] null değilse not o ipe mandallıdır (pegged).
/// null ise not "serbest"tir: ya sürükleniyor ya da yere düşüp buruşmuştur
/// ([crumpled] = true) ve [freeX]/[freeY] ekran konumunu tutar.
class Note {
  Note({
    String? id,
    this.ropeId,
    this.title = '',
    this.items = const [],
    this.colorIndex = 0,
    this.order = 0,
    this.crumpled = false,
    this.freeX,
    this.freeY,
    this.remindDate,
  }) : id = id ?? _uuid.v4();

  final String id;

  /// Asılı olduğu ipin kimliği; null ise serbest (sürükleniyor/düşmüş).
  String? ropeId;

  String title;
  List<ChecklistItem> items;

  /// Kâğıt rengi paletteki indeks.
  int colorIndex;

  /// İp üzerinde soldan sağa sıralama anahtarı.
  double order;

  /// Mandallanmadığı için yere düşüp buruştu mu?
  bool crumpled;

  /// Serbestken ekran konumu (sol-üst köşe).
  double? freeX;
  double? freeY;

  /// Hatırlatma tarihi (ISO); doluysa kartta alarm rozeti gösterilir.
  String? remindDate;

  bool get pegged => ropeId != null && !crumpled;

  // --- Kalıcı OLMAYAN fizik durumu (sarkaç) ---
  double angle = 0; // radyan, düşeyden sapma
  double angVel = 0; // açısal hız

  Map<String, dynamic> toJson() => {
        'id': id,
        'ropeId': ropeId,
        'title': title,
        'items': items.map((e) => e.toJson()).toList(),
        'colorIndex': colorIndex,
        'order': order,
        'crumpled': crumpled,
        'freeX': freeX,
        'freeY': freeY,
        'remindDate': remindDate,
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] as String?,
        ropeId: j['ropeId'] as String?,
        title: (j['title'] ?? '') as String,
        items: ((j['items'] ?? const []) as List)
            .map((e) => ChecklistItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        colorIndex: (j['colorIndex'] ?? 0) as int,
        order: ((j['order'] ?? 0) as num).toDouble(),
        crumpled: (j['crumpled'] ?? false) as bool,
        freeX: (j['freeX'] as num?)?.toDouble(),
        freeY: (j['freeY'] as num?)?.toDouble(),
        remindDate: j['remindDate'] as String?,
      );
}

/// Bir çamaşır ipi (kategori): başlık + üzerine asılı notlar.
class RopeLine {
  RopeLine({String? id, required this.title}) : id = id ?? _uuid.v4();

  final String id;
  String title;

  Map<String, dynamic> toJson() => {'id': id, 'title': title};

  factory RopeLine.fromJson(Map<String, dynamic> j) => RopeLine(
        id: j['id'] as String?,
        title: (j['title'] ?? '') as String,
      );
}

/// Tüm pano: ipler + notlar. Notlar ropeId ile iplere bağlanır.
class Board {
  Board({List<RopeLine>? ropes, List<Note>? notes})
      : ropes = ropes ?? [],
        notes = notes ?? [];

  List<RopeLine> ropes;
  List<Note> notes;

  List<Note> notesOnRope(String ropeId) {
    final list = notes.where((n) => n.ropeId == ropeId && !n.crumpled).toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  List<Note> get fallenNotes =>
      notes.where((n) => n.crumpled).toList();

  Map<String, dynamic> toJson() => {
        'ropes': ropes.map((e) => e.toJson()).toList(),
        'notes': notes.map((e) => e.toJson()).toList(),
      };

  factory Board.fromJson(Map<String, dynamic> j) => Board(
        ropes: ((j['ropes'] ?? const []) as List)
            .map((e) => RopeLine.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        notes: ((j['notes'] ?? const []) as List)
            .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
