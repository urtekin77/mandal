import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:window_manager/window_manager.dart';

import '../models/board.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'crumpled_note.dart';
import 'note_card.dart';
import 'painters.dart';

const double kMenuW = 150;

/// Bir notun ipte kapladığı yatay yuva (kart + boşluk). Taşınca yatay kaydırma.
const double kCardSlot = kNoteWidth + 16;

class ClotheslinePage extends StatefulWidget {
  const ClotheslinePage({super.key, required this.state, required this.onHide});

  final AppState state;
  final VoidCallback onHide;

  @override
  State<ClotheslinePage> createState() => _ClotheslinePageState();
}

class _ClotheslinePageState extends State<ClotheslinePage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final GlobalKey _pageKey = GlobalKey();

  // Fizik (sarkaç)
  static const double _gOverL = 16;
  static const double _damping = 1.9;
  static const double _maxAngle = 0.55;

  int _selected = 0;
  double _ropeY = 70;
  double _floorY = 0;
  double _pageW = 0;
  Rect _trashRect = Rect.zero;
  bool _overTrash = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onState);
    _ticker = createTicker(_tick)..start();
    _breezeSelected();
  }

  void _onState() => setState(() {});

  @override
  void dispose() {
    widget.state.removeListener(_onState);
    _ticker.dispose();
    super.dispose();
  }

  RopeLine? get _rope {
    final ropes = widget.state.board.ropes;
    if (ropes.isEmpty) return null;
    return ropes[_selected.clamp(0, ropes.length - 1)];
  }

  /// Seçili kategorinin notlarına hafif bir esinti ver (canlılık).
  void _breezeSelected() {
    final rope = _rope;
    if (rope == null) return;
    final rnd = math.Random();
    for (final n in widget.state.board.notesOnRope(rope.id)) {
      n.angVel = (rnd.nextDouble() - 0.5) * 1.3;
    }
  }

  void _select(int i) {
    setState(() => _selected = i);
    _breezeSelected();
  }

  void _tick(Duration now) {
    final dtRaw = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dtRaw <= 0) return;
    final dt = dtRaw > 0.05 ? 0.05 : dtRaw;

    final rope = _rope;
    if (rope == null) return;
    bool moving = false;
    for (final n in widget.state.board.notesOnRope(rope.id)) {
      final angAcc = -_gOverL * math.sin(n.angle) - _damping * n.angVel;
      n.angVel += angAcc * dt;
      n.angle += n.angVel * dt;
      if (n.angle > _maxAngle) {
        n.angle = _maxAngle;
        n.angVel = -n.angVel * 0.4;
      } else if (n.angle < -_maxAngle) {
        n.angle = -_maxAngle;
        n.angVel = -n.angVel * 0.4;
      }
      if (n.angVel.abs() > 0.002 || n.angle.abs() > 0.002) moving = true;
    }
    if (moving) setState(() {});
  }

  void _swingAll(double dx) {
    final rope = _rope;
    if (rope == null) return;
    final impulse = (dx * 0.012).clamp(-0.5, 0.5);
    for (final n in widget.state.board.notesOnRope(rope.id)) {
      n.angVel += impulse;
    }
  }

  Offset _toLocal(Offset global) {
    final box = _pageKey.currentContext!.findRenderObject() as RenderBox;
    return box.globalToLocal(global);
  }

  void _handleNoteDrop(Note note, Offset globalTopLeft) {
    final local = _toLocal(globalTopLeft);
    final center = Offset(local.dx + kNoteWidth / 2, local.dy + 60);
    if (_trashRect.contains(center)) {
      widget.state.deleteNote(note);
      return;
    }
    final pegY = local.dy + kPegHeight;
    final rope = _rope;
    if (rope != null && (pegY - _ropeY).abs() < 80) {
      widget.state.pegToRope(note, rope.id, local.dx + kNoteWidth / 2);
    } else {
      final x = local.dx.clamp(kMenuW + 8, _pageW - kCrumpleW - 8);
      widget.state.fallToFloor(note, x, _floorY);
    }
  }

  void _handleCrumpledDrop(Note note, Offset globalTopLeft) {
    final local = _toLocal(globalTopLeft);
    final center = Offset(local.dx + kCrumpleW / 2, local.dy + kCrumpleH / 2);
    if (_trashRect.contains(center)) {
      widget.state.deleteNote(note);
      return;
    }
    final rope = _rope;
    if (rope != null && (local.dy - _ropeY).abs() < 100) {
      widget.state.pegToRope(note, rope.id, local.dx);
    } else {
      final x = local.dx.clamp(kMenuW + 8, _pageW - kCrumpleW - 8);
      widget.state.fallToFloor(note, x, _floorY);
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = widget.state.board;
    final rope = _rope;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          _pageW = w;
          _ropeY = 46;
          _floorY = h - kCrumpleH - 10;
          _trashRect = Rect.fromLTWH(w - 104, h - 92, 90, 80);

          final children = <Widget>[];

          // 0) Seçili ipin notlarını taşıyan şerit (gerekince yatay kaydırılır)
          if (rope != null) {
            children.add(Positioned(
              left: kMenuW,
              top: 0,
              right: 0,
              bottom: 0,
              child: _ropeBand(board, rope, w - kMenuW, h),
            ));
          }

          // 1) Yere düşmüş buruşuk notlar (sabit; kaydırmadan bağımsız)
          for (final note in board.fallenNotes) {
            final x = note.freeX ?? (kMenuW + 20);
            final y = note.freeY ?? _floorY;
            children.add(AnimatedPositioned(
              duration: const Duration(milliseconds: 420),
              curve: Curves.bounceOut,
              left: x,
              top: y,
              child: Draggable<Note>(
                data: note,
                feedback: Material(
                  color: Colors.transparent,
                  child: CrumpledNote(note: note, dim: true),
                ),
                childWhenDragging:
                    const SizedBox(width: kCrumpleW, height: kCrumpleH),
                onDragEnd: (d) => _handleCrumpledDrop(note, d.offset),
                child: CrumpledNote(note: note),
              ),
            ));
          }

          // 2) Çöp kutusu
          children.add(Positioned.fromRect(
            rect: _trashRect,
            child: DragTarget<Note>(
              onWillAcceptWithDetails: (_) {
                setState(() => _overTrash = true);
                return true;
              },
              onLeave: (_) => setState(() => _overTrash = false),
              onAcceptWithDetails: (d) {
                setState(() => _overTrash = false);
                widget.state.deleteNote(d.data);
              },
              builder: (context, cand, rej) => _trashBin(_overTrash),
            ),
          ));

          // 3) Sol menü (kategoriler)
          children.add(Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: kMenuW,
            child: _sideMenu(board),
          ));

          // Tamamen şeffaf: hiçbir arka plan dolgusu yok, sadece içerik görünür.
          return Container(
            key: _pageKey,
            color: Colors.transparent,
            child: Stack(children: children),
          );
        },
      ),
    );
  }

  /// Seçili ipin çizgisi + notları. İçerik genişliği pencereyi aşarsa yatay
  /// kaydırma açılır; sığıyorsa boş alana sürükleyince notlar sallanır.
  Widget _ropeBand(Board board, RopeLine rope, double availW, double h) {
    final notes = board.notesOnRope(rope.id);
    final count = notes.length;
    const leftPad = 20.0;
    const rightPad = 40.0;
    final neededW = leftPad + count * kCardSlot + rightPad;
    final overflow = neededW > availW;
    final contentW = math.max(availW, neededW);

    final bandChildren = <Widget>[];

    // Boş alan: taşma yoksa sürükleyince salla; her halükârda çift tık = yeni not
    bandChildren.add(Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanUpdate: overflow ? null : (d) => _swingAll(d.delta.dx),
        onDoubleTap: () => widget.state.addNoteToRope(rope.id),
      ),
    ));

    // İp çizgisi (tüm içerik genişliği boyunca)
    bandChildren.add(Positioned(
      left: 0,
      width: contentW,
      top: _ropeY - 10,
      height: 20,
      child: IgnorePointer(
        child: CustomPaint(painter: RopePainter(sag: 8)),
      ),
    ));

    // Notlar — soldan sağa, taşmasız yuvalara
    for (var k = 0; k < count; k++) {
      final note = notes[k];
      final left = leftPad + kCardSlot * k;
      final cx = left + kNoteWidth / 2;
      bandChildren.add(Positioned(
        left: left,
        top: _ropeY,
        child: Draggable<Note>(
          data: note,
          feedback: Material(
            color: Colors.transparent,
            child: NoteCard(note: note, state: widget.state, dim: true),
          ),
          childWhenDragging: const SizedBox(width: kNoteWidth),
          onDragEnd: (d) => _handleNoteDrop(note, d.offset),
          child: Transform.rotate(
            alignment: Alignment.topCenter,
            angle: note.angle,
            child: NoteCard(
              note: note,
              state: widget.state,
              onDropToFloor: () {
                final x = (kMenuW + cx - kCrumpleW / 2)
                    .clamp(kMenuW + 8, _pageW - kCrumpleW - 8);
                widget.state.fallToFloor(note, x, _floorY);
              },
            ),
          ),
        ),
      ));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: overflow
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: SizedBox(
        width: contentW,
        height: h,
        child: Stack(children: bandChildren),
      ),
    );
  }

  Widget _sideMenu(Board board) {
    final rope = _rope;
    // Şeffaf menü: panel dolgusu yok, her öğe kendi okunur hapında.
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Başlık + taşıma tutamağı (okunur hap)
          DragToMoveArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Paper.rope,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 15,
                    height: 17,
                    child: CustomPaint(painter: PegPainter(light: true)),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text('Mandal',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                  InkWell(
                    onTap: widget.onHide,
                    child: const Icon(Icons.close,
                        color: Colors.white, size: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < board.ropes.length; i++)
                    _menuTab(board.ropes[i], i),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (rope != null)
            _menuButton(
              icon: Icons.note_add,
              label: 'Not ekle',
              onTap: () => widget.state.addNoteToRope(rope.id),
            ),
          const SizedBox(height: 5),
          _menuButton(
            icon: Icons.create_new_folder,
            label: 'Kategori ekle',
            onTap: _addCategory,
          ),
        ],
      ),
    );
  }

  Widget _menuButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14),
      label: Text(label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11)),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: .85),
        foregroundColor: Paper.rope,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        minimumSize: const Size(0, 32),
      ),
    );
  }

  Widget _menuTab(RopeLine rope, int i) {
    final active = i == _selected;
    final count = widget.state.board.notesOnRope(rope.id).length;
    final icon = switch (i) {
      0 => Icons.today,
      1 => Icons.rocket_launch,
      2 => Icons.event,
      _ => Icons.label_outline,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        // Şeffaf zeminde okunur kalsın: pasif sekme de hafif opak hap.
        color: active ? Paper.rope : Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(10),
        elevation: 1,
        shadowColor: Colors.black26,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _select(i),
          onSecondaryTapDown: (d) => _categoryMenu(rope, i, d.globalPosition),
          onLongPress: () => _categoryMenu(rope, i, null),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Icon(icon,
                    size: 17,
                    color: active ? Colors.white : Paper.ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rope.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? Colors.white : Paper.ink,
                    ),
                  ),
                ),
                if (count > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white.withValues(alpha: .25)
                          : Paper.rope.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$count',
                        style: TextStyle(
                            fontSize: 11,
                            color: active ? Colors.white : Paper.rope)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trashBin(bool hot) {
    // Şeffaf masaüstünde net görünsün: okunur opak hap + belirgin çöp ikonu.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: hot ? const Color(0xF2D7443E) : Colors.white.withValues(alpha: .88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD7443E),
          width: hot ? 2.5 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(hot ? Icons.delete_forever : Icons.delete,
              size: 32,
              color: hot ? Colors.white : const Color(0xFFD7443E)),
          Text('Çöp',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: hot ? Colors.white : const Color(0xFFD7443E))),
        ],
      ),
    );
  }

  // --- Kategori işlemleri ---
  Future<void> _addCategory() async {
    final name = await _prompt('Yeni kategori', '');
    if (name == null || name.trim().isEmpty) return;
    widget.state.addRope(name.trim());
    // Yeni eklenen kategoriye geç.
    setState(() => _selected = widget.state.board.ropes.length - 1);
  }

  Future<void> _categoryMenu(RopeLine rope, int i, Offset? pos) async {
    final canDelete = widget.state.board.ropes.length > 1;
    final at = pos ?? Offset(kMenuW, 120 + i * 40);
    final selected = await _showMenuAt(at, [
      _menuEntry('rename', Icons.edit, 'Yeniden adlandır'),
      if (canDelete) _menuEntry('del', Icons.delete_outline, 'Kategoriyi sil'),
    ]);
    if (selected == 'rename') {
      final name = await _prompt('Kategori adı', rope.title);
      if (name != null && name.trim().isNotEmpty) {
        widget.state.renameRope(rope, name.trim());
      }
    } else if (selected == 'del') {
      final cnt = widget.state.board.notesOnRope(rope.id).length;
      final ok = await _confirm(
        'Kategoriyi sil',
        cnt > 0
            ? '"${rope.title}" ve üzerindeki $cnt not silinecek. Emin misin?'
            : '"${rope.title}" silinecek. Emin misin?',
      );
      if (ok) {
        widget.state.deleteRope(rope);
        setState(() => _selected =
            _selected.clamp(0, widget.state.board.ropes.length - 1));
      }
    }
  }

  PopupMenuItem<String> _menuEntry(String v, IconData ic, String label) {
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
      Offset pos, List<PopupMenuEntry<String>> items) {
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

  Future<String?> _prompt(String title, String initial) {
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

  Future<bool> _confirm(String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD7443E)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }
}
