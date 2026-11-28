import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Yatay sarkık çamaşır ipi. [sag] ortadaki aşağı sarkma miktarı.
class RopePainter extends CustomPainter {
  RopePainter({this.sag = 14, this.wobble = 0});

  final double sag;

  /// İp sağa-sola çekildiğinde uygulanan yatay kayma (hafif dalga hissi).
  final double wobble;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final path = Path()
      ..moveTo(0, midY)
      ..quadraticBezierTo(
        size.width / 2 + wobble,
        midY + sag,
        size.width,
        midY,
      );

    // gölge
    canvas.drawPath(
      path.shift(const Offset(0, 2)),
      Paint()
        ..color = Paper.ropeShadow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // ip
    canvas.drawPath(
      path,
      Paint()
        ..color = Paper.rope
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant RopePainter old) =>
      old.sag != sag || old.wobble != wobble;
}

/// Notun tepesindeki ahşap mandal.
/// [light] = koyu zemin üstünde (başlık hapı) açık renk çizer.
class PegPainter extends CustomPainter {
  const PegPainter({this.light = false});

  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Paint()
      ..color = light ? const Color(0xFFF2DEBF) : Paper.pegWood;
    final dark = Paint()
      ..color = light ? const Color(0xFFB98B50) : Paper.pegWoodDark;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, 0, w * 0.6, h),
      const Radius.circular(3),
    );
    canvas.drawRRect(rrect, body);
    // orta yarık
    canvas.drawRect(
      Rect.fromLTWH(w * 0.47, h * 0.15, w * 0.06, h * 0.7),
      dark,
    );
    // yay noktası
    canvas.drawCircle(Offset(w / 2, h * 0.55), w * 0.09, dark);
  }

  @override
  bool shouldRepaint(covariant PegPainter old) => old.light != light;
}

/// Buruşuk kâğıt dokusu (düşmüş not için rastgele kırışıklar).
class CrumplePainter extends CustomPainter {
  const CrumplePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas.drawRRect(rrect, Paint()..color = color);

    final crease = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // birkaç sabit kırışık çizgisi (deterministik, titremesin)
    final pts = <List<Offset>>[
      [Offset(size.width * .15, size.height * .2), Offset(size.width * .5, size.height * .45)],
      [Offset(size.width * .5, size.height * .45), Offset(size.width * .85, size.height * .25)],
      [Offset(size.width * .5, size.height * .45), Offset(size.width * .35, size.height * .85)],
      [Offset(size.width * .5, size.height * .45), Offset(size.width * .8, size.height * .8)],
      [Offset(size.width * .2, size.height * .6), Offset(size.width * .5, size.height * .45)],
    ];
    for (final seg in pts) {
      canvas.drawLine(seg[0], seg[1], crease);
    }

    // hafif gölgeleme
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CrumplePainter old) => old.color != color;
}
