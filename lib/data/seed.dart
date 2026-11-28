import '../models/board.dart';

/// İlk açılışta kurulan örnek pano. Tamamen genel demo içeriği; aynı zamanda
/// kısa bir kullanım kılavuzu gibi davranır. İstediğin gibi silip kendi
/// notlarını asabilirsin.
Board buildSeedBoard() {
  final bugun = RopeLine(title: 'Bugün');
  final yapilacaklar = RopeLine(title: 'Yapılacaklar');
  final fikirler = RopeLine(title: 'Fikirler');

  final board = Board(ropes: [bugun, yapilacaklar, fikirler]);

  // --- Bugün: kısa kullanım kılavuzu ---
  board.notes.add(Note(
    ropeId: bugun.id,
    title: 'Hoş geldin 👋',
    colorIndex: 0,
    order: 0,
    items: [
      ChecklistItem(text: 'Bir maddeye tıkla → üstü çizilir'),
      ChecklistItem(text: 'Boş alana çift tıkla → yeni not'),
      ChecklistItem(text: 'Nota sağ tık → başlık, madde, düşür, sil'),
      ChecklistItem(text: 'F8 → uygulamayı gizle / göster'),
    ],
  ));
  board.notes.add(Note(
    ropeId: bugun.id,
    title: 'İpucu',
    colorIndex: 3,
    order: 1,
    items: [
      ChecklistItem(text: 'Kartı aşağı sürükle → buruşur, yere düşer'),
      ChecklistItem(text: 'Çöpe sürükle → silinir'),
      ChecklistItem(text: 'Sol menü → kategori ekle / adlandır / sil'),
    ],
  ));

  // --- Yapılacaklar: genel örnek liste ---
  board.notes.add(Note(
    ropeId: yapilacaklar.id,
    title: 'Alışveriş',
    colorIndex: 1,
    order: 0,
    items: [
      ChecklistItem(text: 'Süt'),
      ChecklistItem(text: 'Ekmek'),
      ChecklistItem(text: 'Kahve'),
    ],
  ));
  board.notes.add(Note(
    ropeId: yapilacaklar.id,
    title: 'Ev',
    colorIndex: 4,
    order: 1,
    items: [
      ChecklistItem(text: 'Faturayı öde'),
      ChecklistItem(text: 'Çamaşır'),
    ],
  ));

  // --- Fikirler ---
  board.notes.add(Note(
    ropeId: fikirler.id,
    title: 'Notlar',
    colorIndex: 5,
    order: 0,
    items: [
      ChecklistItem(text: 'Aklına geleni buraya as'),
    ],
  ));

  return board;
}
