import 'package:flutter/material.dart';

import '../models/board.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'painters.dart';

/// Genişlik sabit; yükseklik içeriğe göre büyür (taşma yok).
const double kNoteWidth = 166;
const double kPegHeight = 20;

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.state,
    this.onDropToFloor,
    this.dim = false,
  });

  final Note note;
  final AppState state;

  /// "Düşür" menüsü seçilince üst katmana haber ver (fizikli düşüş için).
  final VoidCallback? onDropToFloor;

  /// Sürüklenirken soluk göster.
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kNoteWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mandal
          SizedBox(
            height: kPegHeight,
            width: 26,
            child: CustomPaint(painter: const PegPainter()),
          ),
          Opacity(
            opacity: dim ? 0.55 : 1,
            child: _body(context),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Paper.paper(note.colorIndex),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık (sağ tık → not menüsü)
          GestureDetector(
            onSecondaryTapDown: (d) =>
                _noteMenu(context, d.globalPosition),
            onDoubleTap: () => _rename(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: Paper.ink,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.remindDate != null)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(Icons.alarm,
                          size: 14, color: Paper.inkFaint),
                    ),
                ],
              ),
            ),
          ),
          // Maddeler
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 118),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 6, 8, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in note.items) _itemRow(context, item),
                  _addItemButton(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(BuildContext context, ChecklistItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.toggleStrike(note, item),
      onSecondaryTapDown: (d) =>
          _itemMenu(context, item, d.globalPosition),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 6),
              child: Icon(
                item.struck
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 15,
                color: item.struck ? Paper.inkFaint : Paper.ink,
              ),
            ),
            Expanded(
              child: Text(
                item.text,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  color: item.struck ? Paper.inkFaint : Paper.ink,
                  decoration: item.struck
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: Paper.ink,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addItemButton(BuildContext context) {
    return InkWell(
      onTap: () => _addItem(context),
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(Icons.add, size: 14, color: Paper.inkFaint),
            SizedBox(width: 4),
            Text('madde ekle',
                style: TextStyle(fontSize: 12, color: Paper.inkFaint)),
          ],
        ),
      ),
    );
  }

  // --- Menüler ---
  Future<void> _itemMenu(
      BuildContext context, ChecklistItem item, Offset pos) async {
    final selected = await _showMenuAt(context, pos, [
      _menuItem('strike', item.struck ? Icons.undo : Icons.strikethrough_s,
          item.struck ? 'Çizgiyi kaldır' : 'Üstünü çiz'),
      _menuItem('edit', Icons.edit, 'Düzenle'),
      _menuItem('del', Icons.delete_outline, 'Maddeyi sil'),
    ]);
    if (selected == 'strike') {
      state.toggleStrike(note, item);
    } else if (selected == 'edit') {
      if (context.mounted) _editItem(context, item);
    } else if (selected == 'del') {
      state.deleteItem(note, item);
    }
  }

  Future<void> _noteMenu(BuildContext context, Offset pos) async {
    final selected = await _showMenuAt(context, pos, [
      _menuItem('add', Icons.add, 'Madde ekle'),
      _menuItem('rename', Icons.title, 'Başlığı değiştir'),
      _menuItem('drop', Icons.south, 'Yere düşür'),
      _menuItem('delnote', Icons.delete_outline, 'Notu sil'),
    ]);
    if (selected == 'add') {
      if (context.mounted) _addItem(context);
    } else if (selected == 'rename') {
      if (context.mounted) _rename(context);
    } else if (selected == 'drop') {
      onDropToFloor?.call();
    } else if (selected == 'delnote') {
      state.deleteNote(note);
    }
  }

  PopupMenuItem<String> _menuItem(String v, IconData ic, String label) {
    return PopupMenuItem<String>(
      value: v,
      height: 38,
      child: Row(
        children: [
          Icon(ic, size: 17, color: Paper.ink),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Future<String?> _showMenuAt(
      BuildContext context, Offset pos, List<PopupMenuEntry<String>> items) {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    return showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(pos.dx, pos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: items,
    );
  }

  // --- Diyaloglar ---
  Future<void> _addItem(BuildContext context) async {
    final text = await _prompt(context, 'Yeni madde', '');
    if (text != null && text.trim().isNotEmpty) {
      state.addItem(note, text.trim());
    }
  }

  Future<void> _editItem(BuildContext context, ChecklistItem item) async {
    final text = await _prompt(context, 'Maddeyi düzenle', item.text);
    if (text != null && text.trim().isNotEmpty) {
      state.editItem(item, text.trim());
    }
  }

  Future<void> _rename(BuildContext context) async {
    final text = await _prompt(context, 'Başlık', note.title);
    if (text != null && text.trim().isNotEmpty) {
      state.setTitle(note, text.trim());
    }
  }

  Future<String?> _prompt(
      BuildContext context, String title, String initial) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          onSubmitted: (v) => Navigator.pop(ctx, v),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}
