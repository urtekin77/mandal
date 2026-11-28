import 'package:flutter/material.dart';

import '../models/board.dart';
import '../theme/app_theme.dart';
import 'painters.dart';

const double kCrumpleW = 104;
const double kCrumpleH = 78;

/// Yere düşüp buruşmuş not. Küçük, hafif eğik; başlığı okunur kalır.
class CrumpledNote extends StatelessWidget {
  const CrumpledNote({super.key, required this.note, this.dim = false});

  final Note note;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final struckCount = note.items.where((e) => e.struck).length;
    return Opacity(
      opacity: dim ? 0.55 : 1,
      child: Transform.rotate(
        angle: -0.14,
        child: SizedBox(
          width: kCrumpleW,
          height: kCrumpleH,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: CrumplePainter(Paper.paper(note.colorIndex)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Paper.ink,
                      ),
                    ),
                    const Spacer(),
                    if (note.items.isNotEmpty)
                      Text(
                        '$struckCount/${note.items.length} bitti',
                        style: const TextStyle(
                            fontSize: 10.5, color: Paper.inkFaint),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
